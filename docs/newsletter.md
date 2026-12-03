# Newsletter operations

The newsletter uses Brevo Free. Mailchimp was closed on November 14, 2026.

## Account and signup

- Account: the separate Mrgameandsweat Brevo account, not Reachoutt.
- Audience/list: `Mr. Game and Sweat` (created empty; no subscriber imports).
- Form: `Mr. Game and Sweat newsletter`.
- Double confirmation email is selected using Brevo's double opt-in template. Only confirmed contacts may join the list.
- Sender: `Mr. Game and Sweat`, `mrgameandsweat@gmail.com` (verified).
- Gmail cannot be authenticated as a domain you own. Brevo warns about freemail deliverability. A future custom-domain sender requires DNS authentication and sender verification.
- The fake postal footer was removed. A valid postal address is still needed in Brevo before subscriber sending can be enabled. Do not put that address in this public repository.
- `_includes/newsletter.html` contains only the public form endpoint, Brevo validation hooks, locale, and the `email_address_check` honeypot. No API key is needed.
- `_layouts/default.html` displays one signup form per page; styling is in `assets/css/custom.css`. The signup starts collapsed as an Email updates tab. `assets/js/newsletter.js` handles opening, closing, Escape, and focus. On phones it sits at the lower left, away from the chat button. With JavaScript off, the inline form and hosted signup link remain available.
- Keep the entire public embed configuration together when regenerating a form. Do not reuse Mailchimp identifiers or spam fields.

## Sending and limits

Automatic sending is OFF. The draft RSS integration is named `Mr. Game and Sweat weekly digest`.
Approved cadence: Sunday 9 a.m. America/Denver. Manual campaign sending is selected and the integration is saved inactive.
Free costs $0, includes Brevo branding and 300 total sends/day (including confirmations/tests). A campaign over 300 recipients does not automatically reach everyone; monitor list size and remaining quota before activation. Do not start a paid trial or upgrade without approval.

## Feed and backfill

Use `/newsletter.xml` for the digest after this change is deployed and checked in Brevo. The regular `/feed.xml` stays available for feed readers. It is an Atom feed with full articles, published dates and edit dates.

The newsletter feed is RSS 2.0. It includes reviews and guides with an original `date` at or after `newsletter.launch_cutoff` in `_config.yml`. The cutoff is December 3, 2026 at 00:00 UTC. This is an eligibility boundary, not an activation date. Keep it fixed. Moving it backward can expose old posts.

Every post with `added` is excluded, even when its date is after the cutoff. The backfill generator writes `added` and `last_modified_at`. A rewrite can also set `last_modified_at`, so that field alone is not a backfill marker. For any other post that should stay out of email, set:

```yaml
newsletter_exclude: true
```

The feed uses `date` for `pubDate`, never `added`, `last_modified_at`, or build time. Keep that original date when editing. It excludes future posts and emits no items if the cutoff is missing. It contains titles, article links and excerpts capped at 320 characters, without full article bodies or a changing channel timestamp.

The GUID defaults to the article's absolute URL. Keep URLs stable. Before changing a URL, set `newsletter_id` to its previous GUID and keep it forever. A redirect alone does not preserve feed identity. Do not reuse an ID for another article.

The feed keeps eligible articles so a late check does not silently lose them. It is not a record of sent articles. Stable IDs and publication dates do not prove that Brevo sends an article only once. Keep manual sending and the integration inactive until the provider checks below pass.

## Required launch checks

- Inspect the actual built site at desktop and phone widths. CI captures `newsletter-screenshots` artifacts.
- Approve the test recipient before sending any email.
- Submit the website form; verify pending status, receipt of the confirmation email, confirmation link, and membership in the correct list.
- Review the confirmation email's sender/branding before launch.
- Customize the RSS template: brand name, logo/colors, concise review excerpts and links, approved postal address, reply-to address, and working unsubscribe link.
- Send a sample only to the owner-approved test address and check the actual received message.
- Follow the unsubscribe link; verify the contact is excluded from future sends.
- Obtain cadence and preview approval, then enable the integration and record the activation date/time here.

## Maintenance

Review bounces, complaints, quota, and subscriber count regularly. Keep suppression/unsubscribe state in Brevo; do not re-import unsubscribed people. Pause the integration before feed changes or content migrations. Use the same stable article URLs and original publication timestamps. Keep passwords, verification codes, API keys, subscriber exports, and account screenshots out of this repository.

## Validation status

Local helper, security-log, and 599-post validation passed. The PR CI Jekyll build, site checks, and desktop/phone browser checks also passed on the first commit. Screenshot inspection caught a contrast issue that was corrected to use the site’s dark-theme tokens; the corrected desktop/phone screenshots were reviewed and attached to PR #129. All CI checks passed on the screenshot commit. The hosted form successfully sent a confirmation email to the owner-approved inbox, kept the newsletter list empty before confirmation, and added the contact after the confirmation link succeeded. The website PR is not deployed. Gmail accepted an unsubscribe request from the confirmation email, but Brevo still showed the contact subscribed: suppression has NOT passed. Sample campaign delivery, campaign unsubscribe, automatic RSS mapping, and backfill tests remain pending. Brevo campaign creation stopped responding to browser clicks and screenshots; the RSS integration remains disabled with manual sending selected. This document intentionally records incomplete checks rather than claiming production readiness.

## December 3 update

The owner approved the collapsible sidebar. Desktop and phone layouts were inspected, including a 320 pixel viewport. The dot variant of the owner Gmail address received the website signup confirmation, and its link returned a successful subscription message. Weekly sending remains inactive. The fake postal footer was removed, and a valid address, campaign delivery, unsubscribe suppression, and historical feed checks are still required before sending.

## Digest checks on December 3, 2026

### Current feed and integration

The live Atom feed returned HTTP 200 with ten entries and full article bodies. Its channel updated timestamp changed with the site build. The newest entries were the December 2 headphones guide and Primordia review.

In the Mrgameandsweat account, the existing weekly digest was Disabled. The saved source was `https://mrgameandsweat.com/feed.xml`. Sunday 09:00 America/Denver and **I manually send the campaign** were selected. Brevo displayed a next selection window from November 29 at 08:30 through December 6 at 08:30. That is a UI observation, not evidence of how Atom dates or GUIDs are compared.

The Load RSS feed button stayed disabled after editing and leaving the URL field. No parsed preview appeared. The integration menu exposed Edit settings, Activate and Delete, with no run now or run history control. The original source URL was restored. No new feed URL was saved, no campaign was sent, and the template and postal footer were left alone.

### 1. New review or guide

Verified in Jekyll fixtures: each eligible review and guide appears once, with a unique GUID, original publication date, excerpt and link. Automatic mapping into the Brevo template and a first real campaign remain unverified.

### 2. Old post edited today

Verified in fixtures: a post before the launch cutoff stays absent when edited today. Editing an eligible article keeps its GUID and publication date. Its title or excerpt can change. Whether Brevo treats that edit as a new item is still unverified.

### 3. Newly published backdated post

Verified in fixtures: both historical backfill and backfill dated after launch stay absent because they carry `added`. The test also reads an actual generated backfill post from this repo. Manual backdating must keep the same `added` marker or use `newsletter_exclude: true`. An unmarked backdated post after the cutoff cannot be identified from its date alone.

### 4. Running the integration again

Verified in fixtures: rebuilding without a content change produces identical XML, GUIDs and dates. **Repeat sending is not verified in Brevo.** The tests do not emulate a Brevo send ledger or claim that a preview advances one.

### 5. A week with no new content

Verified in fixtures: a week without publication leaves the feed unchanged. An empty site or a site with only backfill produces valid RSS with zero items. [Brevo documents skipping campaign creation when there are no new feed updates](https://help.brevo.com/hc/en-us/articles/360013130059-RSS-Campaign-integration-Automatically-share-your-blog-posts-with-your-subscribers). That behavior has not been observed in this account.

### Before activation

1. Deploy the feed, verify its live XML, then load it in the existing integration. Keep manual sending selected and save it inactive. Do not point Brevo at a PR URL or test fixtures.
2. Confirm the template maps `items`, `TITLE`, `LINK`, `DESCRIPTION` and `PUBDATE` from the actual feed. The older preview JSON check does not prove this mapping.
3. Use draft creation only to observe a real new article, an unchanged repeat check, an edited existing article and a later quiet week. Record campaign IDs, selected GUIDs, publication times, run times and outcomes privately. Do not publish fake posts or send to subscribers for this test.
4. Confirm whether Brevo remembers an item when it creates a draft or only after sending. Do not treat two previews or two draft builds as proof of send suppression. If a send is needed, use only an explicitly approved test recipient after the existing launch requirements are met.
5. Keep automatic sending off until duplicate and empty campaign suppression are observed. If Brevo cannot provide reliable identity tracking, use a sender with a durable sent ID ledger before enabling automation. A rolling date filter alone is not enough.

Brevo pulls at most ten items per campaign, and the existing template displays up to five. Check the expected weekly article count before launch so eligible content is not silently omitted. Do not shrink the feed to hide this limit.

### Repository validation

Jekyll 3.10 fixture tests passed with 9 cases and 63 assertions. Existing helper, error logging and 796 post checks passed. The local site build passed checks for 860 pages, and all 25 browser checks passed, including the RSS check and desktop, phone and small phone signup checks. The local build supplied the existing live site description because GitHub Pages supplies that repository metadata in CI. No site copy was changed for this.

The generated newsletter feed currently has zero items because all current posts precede the cutoff. It was inspected in Chrome before pushing. The PR includes a screenshot of that real built feed, not a Brevo account screenshot. CI results are recorded in the PR.
