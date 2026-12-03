# Run with: BUNDLE_GEMFILE=test/fixtures/newsletter/Gemfile bundle exec ruby test/newsletter_test.rb
require 'csv'
require 'logger'
require 'base64'
require 'bigdecimal'
require 'jekyll'
require 'minitest/autorun'
require 'rexml/document'
require 'tmpdir'
require 'fileutils'
require 'time'
require 'date'
require 'cgi'

class NewsletterTest < Minitest::Test
  ROOT = File.expand_path('..', __dir__)
  FIXTURES = File.join(__dir__, 'fixtures/newsletter')
  NOW = '2026-12-04T15:00:00Z'
  CUTOFF = '2026-12-03T00:00:00Z'
  EXPECTED = %w[long-excerpt new-guide new-review cutoff-boundary].freeze

  def posts
    YAML.safe_load(File.read(File.join(FIXTURES, 'posts.yml')))
  end

  # Render the actual production template through Jekyll, not a second filter.
  def build(records = posts, time: NOW, cutoff: CUTOFF, feed_name: 'newsletter.xml')
    Dir.mktmpdir('newsletter-test') do |dir|
      source = File.join(dir, 'source')
      destination = File.join(dir, 'built')
      FileUtils.mkdir_p(File.join(source, '_posts'))
      FileUtils.cp(File.join(ROOT, 'newsletter.xml'), source)
      FileUtils.cp(File.join(ROOT, 'feed.xml'), source)
      FileUtils.mkdir_p(File.join(source, '_includes'))
      FileUtils.cp(File.join(ROOT, '_includes/newsletter-image.xml'), File.join(source, '_includes'))
      records.each do |record|
        data = record.reject { |key, _| %w[slug body].include?(key) }
        filename = "#{record.fetch('date')[0, 10]}-#{record.fetch('slug')}.md"
        File.write(File.join(source, '_posts', filename),
                   "#{data.to_yaml}---\n\n#{record.fetch('body')}\n")
      end
      config = Jekyll.configuration(
        'source' => source, 'destination' => destination, 'quiet' => true,
        'url' => 'https://mrgameandsweat.com', 'baseurl' => '',
        'title' => 'Mr. Game and Sweat', 'permalink' => '/:title/',
        'timezone' => 'UTC', 'time' => Time.iso8601(time), 'future' => true,
        'newsletter' => { 'launch_cutoff' => cutoff }
      )
      Jekyll::Site.new(config).process
      File.read(File.join(destination, feed_name))
    end
  end

  def items(xml)
    REXML::Document.new(xml).get_elements('rss/channel/item').map do |item|
      item.elements.each_with_object({}) { |element, row| row[element.name] = element.text }
    end
  end

  def slugs(rows)
    rows.map { |row| row.fetch('link').split('/').last }
  end

  def test_new_review_and_guide_appear_once_with_original_dates_and_links
    xml = build
    rows = items(xml)
    assert_equal EXPECTED, slugs(rows)
    assert_equal rows.length, rows.map { |row| row.fetch('guid') }.uniq.length
    rows.each do |row|
      fixture = posts.find { |post| row.fetch('link').end_with?("/#{post.fetch('slug')}/") }
      assert_equal Time.iso8601(fixture.fetch('date')), Time.rfc2822(row.fetch('pubDate'))
      assert_match %r{\Ahttps://mrgameandsweat.com/[^/]+/\z}, row.fetch('link')
    end
    assert_equal '2.0', REXML::Document.new(xml).root.attributes['version']
  end

  def test_old_edit_does_not_enter_feed
    baseline = posts.reject { |post| post.fetch('slug') == 'edited-old-review' }
    assert_equal build(baseline), build(posts)
  end

  def test_backdated_publications_never_enter_even_after_cutoff
    baseline = posts.reject { |post| post.key?('added') }
    assert_equal build(baseline), build(posts)
  end

  def test_repeat_build_keeps_ids_dates_and_feed_bytes_stable
    assert_equal build, build(time: '2026-12-04T16:00:00Z')
    edited = posts
    review = edited.find { |post| post.fetch('slug') == 'new-review' }
    review['title'] = 'A corrected title'
    review['body'] = "A corrected introduction.\n\nStill the same article."
    review['last_modified_at'] = '2026-12-04T16:00:00Z'
    identity = ->(xml) { items(xml).map { |row| row.values_at('guid', 'pubDate') } }
    assert_equal identity.call(build), identity.call(build(edited, time: '2026-12-04T16:00:00Z'))
    # Stable feed identity is necessary, but this does not test Brevo's send ledger.
  end

  def test_week_with_no_publications_has_no_new_feed_signal
    assert_equal build, build(time: '2026-12-11T15:00:00Z')
    assert_empty items(build([]))
    assert_empty items(build(posts.select { |post| post.key?('added') }))
    # Empty campaign suppression still needs a real Brevo run.
  end

  def test_exclusions_cutoff_boundary_future_posts_and_missing_cutoff
    assert_equal EXPECTED, slugs(items(build))
    assert_empty items(build(cutoff: nil))
  end

  def test_descriptions_are_short_plain_text_and_valid_xml
    xml = build
    rows = items(xml)
    rows.each do |row|
      assert_operator row.fetch('description').length, :<=, 320
      refute_match /<[^>]*>/, row.fetch('description')
      refute_includes row.fetch('description'), 'FULL ARTICLE'
    end
    review = rows.find { |row| row.fetch('link').end_with?('/new-review/') }
    assert_equal 'Fresh & fun <review>', review.fetch('title')
    assert_equal 'A short review with a link & a little fun.', CGI.unescapeHTML(review.fetch('description'))
    guide = rows.find { |row| row.fetch('link').end_with?('/long-excerpt/') }
    assert guide.fetch('description').end_with?('...')
    refute_match /<(content:encoded|lastBuildDate|updated)\b/, xml
  end

  def test_explicit_id_survives_a_url_change
    before = posts.select { |post| post.fetch('slug') == 'long-excerpt' }
    after = Marshal.load(Marshal.dump(before))
    after.first['permalink'] = '/renamed-guide/'
    assert_equal items(build(before)).first.fetch('guid'), items(build(after)).first.fetch('guid')
    refute_equal items(build(before)).first.fetch('link'), items(build(after)).first.fetch('link')
  end

  def test_production_cutoff_is_explicit_and_current_backfill_marker_is_used
    config = YAML.safe_load(File.read(File.join(ROOT, '_config.yml')), permitted_classes: [Time, Date, Symbol])
    assert_equal Time.iso8601(CUTOFF), Time.iso8601(config.fetch('newsletter').fetch('launch_cutoff'))
    # A real generated post verifies the fixture's marker has not drifted.
    generated = Dir[File.join(ROOT, '_posts/*.md')].find { |path| File.read(path).match?(/^added: /) }
    refute_nil generated
    data = YAML.safe_load(File.read(generated).split(/^---\s*$/, 3)[1], permitted_classes: [Time, Date, Symbol])
    assert data.key?('added')
    record = data.merge('slug' => 'real-backfill', 'date' => Time.iso8601(NOW).iso8601,
                       'body' => 'Backfill remains excluded even with a recent date.')
    assert_empty items(build([record]))
  end
  def test_article_images_use_absolute_urls_and_skip_missing_images
    records = posts.select { |post| post.fetch('slug') == 'new-review' }
    [
      ['assets/images/example.jpg', 'https://mrgameandsweat.com/assets/images/example.jpg'],
      ['https://images.example.com/game.jpg?a=1&b=2', 'https://images.example.com/game.jpg?a=1&b=2'],
      [{ 'path' => '/assets/images/example.jpg' }, 'https://mrgameandsweat.com/assets/images/example.jpg']
    ].each do |image, expected|
      records.first['image'] = image
      xml = REXML::Document.new(build(records))
      assert_equal expected, xml.get_elements('rss/channel/item/newsletter:image').first.text
    end
    [nil, ''].each do |image|
      records.first['image'] = image
      assert_empty REXML::Document.new(build(records)).get_elements('rss/channel/item/newsletter:image')
    end
  end

  def test_atom_feed_keeps_article_identity_content_and_image
    record = posts.find { |post| post.fetch('slug') == 'new-review' }
    record['image'] = '/assets/images/example.jpg'
    xml = REXML::Document.new(build([record], feed_name: 'feed.xml'))
    entry = xml.get_elements('feed/entry').first
    assert_equal 'https://mrgameandsweat.com/new-review/', entry.elements['link'].attributes['href']
    assert_equal Time.iso8601(record.fetch('date')), Time.iso8601(entry.elements['published'].text)
    assert_equal 'https://mrgameandsweat.com/new-review', entry.elements['id'].text
    assert_includes entry.elements['content'].text, 'FULL ARTICLE'
    assert_includes entry.elements['summary'].text, 'A short review'
    assert_equal 'https://mrgameandsweat.com/assets/images/example.jpg', entry.elements['newsletter:image'].text
    assert_equal entry.elements['newsletter:image'].text, entry.elements['media:content'].attributes['url']
  end

end
