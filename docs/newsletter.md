# Newsletter operations

The newsletter uses Brevo Free. Mailchimp was closed on November 14, 2026.

## Account and signup

- Account: the separate Mrgameandsweat Brevo account, not Reachoutt.
- Audience/list: `Mr. Game and Sweat` (created empty; no subscriber imports).
- Form: `Mr. Game and Sweat newsletter`.
- Double confirmation email is selected using Brevo's double opt-in template. Only confirmed contacts may join the list.
- Sender: `Mr. Game and Sweat`, `newsletter@mrgameandsweat.com` (verified).
- The domain is authenticated in Brevo with two DKIM CNAME records and DMARC monitoring. The template and weekly integration both use this sender. Replies go to `mrgameandsweat@gmail.com`.
- Name.com forwards `newsletter@mrgameandsweat.com` to the owner Gmail mailbox for free. The forwarding rule is saved, but receipt through that rule has not been independently tested.
- `_includes/newsletter.html` contains only the public form endpoint, Brevo validation hooks, locale, and the `email_address_check` honeypot. No API key is needed.
- `_layouts/default.html` displays one signup form per page; styling is in `assets/css/custom.css`. The signup starts collapsed as an Email updates tab. `assets/js/newsletter.js` handles opening, closing, Escape, and focus. On phones it sits at the lower left, away from the chat button. With JavaScript off, the inline form and hosted signup link remain available.
- Keep the entire public embed configuration together when regenerating a form. Do not reuse Mailchimp identifiers or spam fields.

The postal footer is managed in Brevo. The owner requested that it stay unchanged during the December 3 activation. Do not put a postal address in this public repository.

## Sending and limits

Automatic sending is ON in the existing integration `Mr. Game and Sweat weekly digest` (#444023). The saved schedule is Sunday 9 a.m. America/Denver, using `https://mrgameandsweat.com/newsletter.xml`, subscriber list #3 and saved template #5. Activation and saved settings were verified on December 3, 2026 at about 5:32 p.m. America/Denver.

The protected feed currently has zero eligible articles. The main list has zero eligible recipients because its two existing owner records are unsubscribed. Those preferences remain unchanged. Automatic photo import and the provider duplicate checks below are still unverified.

Free costs $0, includes Brevo branding and 300 total sends/day (including confirmations/tests). A campaign over 300 recipients does not automatically reach everyone; monitor list size and remaining quota before activation. Do not start a paid trial or upgrade without approval.

## Feed and backfill

The digest now uses `/newsletter.xml`. It is deployed and selected in Brevo, but its first nonempty automatic campaign is still unverified. The regular `/feed.xml` stays available for feed readers. It is an Atom feed with full articles, published dates and edit dates.

The newsletter feed is RSS 2.0. It includes reviews and guides with an original `date` at or after `newsletter.launch_cutoff` in `_config.yml`. The cutoff is December 3, 2026 at 00:00 UTC. This is an eligibility boundary, not an activation date. Keep it fixed. Moving it backward can expose old posts.

Every post with `added` is excluded, even when its date is after the cutoff. The backfill generator writes `added` and `last_modified_at`. A rewrite can also set `last_modified_at`, so that field alone is not a backfill marker. For any other post that should stay out of email, set:

```yaml
newsletter_exclude: true
```

The feed uses `date` for `pubDate`, never `added`, `last_modified_at`, or build time. Keep that original date when editing. It excludes future posts and emits no items if the cutoff is missing. It contains titles, article links and excerpts capped at 320 characters, without full article bodies or a changing channel timestamp.

The GUID defaults to the article's absolute URL. Keep URLs stable. Before changing a URL, set `newsletter_id` to its previous GUID and keep it forever. A redirect alone does not preserve feed identity. Do not reuse an ID for another article.

The feed keeps eligible articles so a late check does not silently lose them. It is not a record of sent articles. Stable IDs and publication dates do not prove that Brevo sends an article only once. The owner requested automatic sending on December 3. The provider checks below still distinguish completed checks from remaining gaps.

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

## Earlier validation status

Local helper, security-log, and 599-post validation passed. The PR CI Jekyll build, site checks, and desktop/phone browser checks also passed on the first commit. Screenshot inspection caught a contrast issue that was corrected to use the site’s dark-theme tokens; the corrected desktop/phone screenshots were reviewed and attached to PR #129. All CI checks passed on the screenshot commit. The hosted form successfully sent a confirmation email to the owner-approved inbox, kept the newsletter list empty before confirmation, and added the contact after the confirmation link succeeded. At that stage, the website PR was not deployed. Gmail accepted an unsubscribe request from the confirmation email, but Brevo still showed the contact subscribed: suppression had not passed. Sample campaign delivery and campaign unsubscribe were still pending. See the verification below for the later result. Automatic RSS mapping and backfill need their own checks. Brevo campaign creation stopped responding to browser clicks and screenshots; the RSS integration remains disabled with manual sending selected. This document intentionally records incomplete checks rather than claiming production readiness.

## December 3 signup update

The owner approved the collapsible sidebar. Desktop and phone layouts were inspected, including a 320 pixel viewport. The dot variant of the owner Gmail address received the website signup confirmation, and its link returned a successful subscription message. Weekly sending remains inactive. The fake postal footer was removed. At this point, a valid address, campaign delivery, unsubscribe suppression, and historical feed checks were still required before sending.

## December 3 unsubscribe verification

Campaign unsubscribe and suppression passed in the existing Mrgameandsweat account. All times below are America/Denver on December 3, 2026.

### Actual newsletter and suppression

1. Before testing, contact #3, the owner mailbox with a dot after `mr`, was subscribed to email campaigns, belonged to list #3, and had received zero campaigns.
2. Campaign #6 used the saved newsletter template #5 without changing its footer. Its only recipient was that exact contact. Gmail received it at 2:15 p.m., and Brevo recorded delivery. This was a normal campaign sent manually, not a preview test or signup confirmation. The RSS item section was empty because no feed parameters were supplied. This did not test feed mapping.
3. The Unsubscribe link in the received message opened Brevo’s page for that exact address. After submitting it, Brevo recorded “Unsubscribed from Email campaign” for campaign #6 at 2:16 p.m. The contact’s Preferences showed Email campaigns as Blocklisted. The campaign report showed one recipient and one unsubscribe.
4. Campaign #7 duplicated the same single recipient after the unsubscribe. Saving recipients displayed “Some of your selected contacts were excluded as they are currently blocklisted.” The editor still displayed one selected recipient, so that count alone was not accepted as proof.
5. A manual send attempt for #7 finished Suspended at 2:17 p.m. with zero recipients. Gmail had no matching followup message. The remaining email allowance stayed at 298. The exclusion message, retained blocklist state, and zero recipient send result establish suppression. The suspended campaign was left as evidence and was not resumed.

### Received email headers

Gmail’s Show original confirmed `X-Mailin-Campaign: 6`, the exact test recipient, a `List-Unsubscribe` header with both mailto and HTTPS destinations, and `List-Unsubscribe-Post: List-Unsubscribe=One-Click`. Both unsubscribe headers appeared in the DKIM signed header list. Gmail reported SPF, DKIM, and DMARC as PASS for the Brevo sender. Recipient tokens and full raw headers are kept out of this repository.

The body link was exercised. Gmail’s separate header unsubscribe action was inspected but not independently exercised from a subscribed state. Nobody was resubscribed to repeat that path.

### Earlier mismatch and duplicate mailbox cleanup

Contact #1, the owner mailbox without the dot, recorded an unsubscribe from the transactional confirmation on November 14. Its transactional mail was Blocklisted, but email campaigns were still Subscribed and it remained on the newsletter list. That explains the earlier Gmail and Brevo mismatch.

The duplicate owner record was manually blocklisted for email campaigns too, so the other spelling cannot keep receiving this newsletter. No email was sent to that record. Both contact records and their suppression history remain. Contact #3 remains blocklisted for campaigns. Its transactional preference was left unchanged.

### Remaining launch work

No unsubscribe template or header configuration fix was needed. Brevo already supplied the campaign link and headers. The weekly digest integration was checked and still showed Disabled. No automatic sends were enabled, no suppression records were deleted, and the postal footer was not changed.

An approved postal address and the separate feed mapping and historical content checks remain launch requirements. This result verifies campaign suppression only. Preview delivery or a success page alone is not a substitute for this check.

Brevo documents [campaign recipient exclusion](https://help.brevo.com/hc/en-us/articles/4413566705298-Create-and-send-an-email-campaign), [channel specific blocklists](https://help.brevo.com/hc/en-us/articles/5311015528594-View-your-blocklisted-contacts-unsubscriptions-complaints-hard-bounces), and [unsubscribe headers](https://help.brevo.com/hc/en-us/articles/19100260472850-FAQs-About-list-unsubscribe-and-list-help-headers-in-emails).

## Digest checks before the received email tests

### Feed and integration before testing

The live Atom feed returned HTTP 200 with ten entries and full article bodies. Its channel updated timestamp changed with the site build. The newest entries were the December 2 headphones guide and Primordia review.

In the Mrgameandsweat account, the existing weekly digest was Disabled. The saved source was `https://mrgameandsweat.com/feed.xml`. Sunday 09:00 America/Denver and **I manually send the campaign** were selected. Brevo displayed a next selection window from November 29 at 08:30 through December 6 at 08:30. That is a UI observation, not evidence of how Atom dates or GUIDs are compared.

The Load RSS feed button stayed disabled after editing and leaving the URL field. No parsed preview appeared. The integration menu exposed Edit settings, Activate and Delete, with no run now or run history control. The original source URL was restored. No new feed URL was saved, no campaign was sent, and the template and postal footer were left alone.

### 1. New review or guide

Verified in Jekyll fixtures: each eligible review and guide appears once, with a unique GUID, original publication date, excerpt and link. Automatic mapping into the Brevo template and a first campaign created from this feed remain unverified.

### 2. Old post edited today

Verified in fixtures: a post before the launch cutoff stays absent when edited today. Editing an eligible article keeps its GUID and publication date. Its title or excerpt can change. Whether Brevo treats that edit as a new item is still unverified.

### 3. Newly published backdated post

Verified in fixtures: both historical backfill and backfill dated after launch stay absent because they carry `added`. The test also reads an actual generated backfill post from this repo. Manual backdating must keep the same `added` marker or use `newsletter_exclude: true`. An unmarked backdated post after the cutoff cannot be identified from its date alone.

### 4. Running the integration again

Verified in fixtures: rebuilding without a content change produces identical XML, GUIDs and dates. **Repeat sending is not verified in Brevo.** The tests do not emulate a Brevo send ledger or claim that a preview advances one.

### 5. A week with no new content

Verified in fixtures: a week without publication leaves the feed unchanged. An empty site or a site with only backfill produces valid RSS with zero items. [Brevo documents skipping campaign creation when there are no new feed updates](https://help.brevo.com/hc/en-us/articles/360013130059-RSS-Campaign-integration-Automatically-share-your-blog-posts-with-your-subscribers). That behavior has not been observed in this account.

### Original launch verification plan

This was the plan before the owner requested activation. The current settings are recorded above, and the final checks are recorded below.

1. Deploy the feed, verify its live XML, then load it in the existing integration. Keep manual sending selected and save it inactive. Do not point Brevo at a PR URL or test fixtures.
2. Confirm the template maps `items`, `TITLE`, `LINK`, `DESCRIPTION` and `PUBDATE` from the actual feed. The older preview JSON check does not prove this mapping.
3. Use draft creation only to observe a real new article, an unchanged repeat check, an edited existing article and a later quiet week. Record campaign IDs, selected GUIDs, publication times, run times and outcomes privately. Do not publish fake posts or send to subscribers for this test.
4. Confirm whether Brevo remembers an item when it creates a draft or only after sending. Do not treat two previews or two draft builds as proof of send suppression. If a send is needed, use only an explicitly approved test recipient after the existing launch requirements are met.
5. Keep automatic sending off until duplicate and empty campaign suppression are observed. If Brevo cannot provide reliable identity tracking, use a sender with a durable sent ID ledger before enabling automation. A rolling date filter alone is not enough.

Brevo pulls at most ten items per campaign, and the existing template displays up to five. Check the expected weekly article count before launch so eligible content is not silently omitted. Do not shrink the feed to hide this limit.

### Repository validation

Jekyll 3.10 fixture tests passed with 9 cases and 63 assertions. Existing helper, error logging and 796 post checks passed. The local site build passed checks for 860 pages, and all 25 browser checks passed, including the RSS check and desktop, phone and small phone signup checks. The local build supplied the existing live site description because GitHub Pages supplies that repository metadata in CI. No site copy was changed for this.

The generated newsletter feed currently has zero items because all current posts precede the cutoff. It was inspected in Chrome before pushing. The PR includes a screenshot of that real built feed, not a Brevo account screenshot. CI results are recorded in the PR.

## December 3 email photos

The real Atom integration created draft campaign #8 automatically. Its first received sample had the correct article titles and links but no excerpts. The saved template now uses `SUMMARY` when `DESCRIPTION` is absent. It also includes the existing site logo and a linked article image. The footer is unchanged.

Brevo imported the names of the Atom media tags but dropped their URL attributes. Both feeds now expose the image URL as `newsletter:image`, which maps to `item.NEWSLETTER_IMAGE`. The regular Atom feed keeps its existing ten articles, IDs, original publication dates, edit dates, full bodies and summaries. The newsletter RSS feed keeps its cutoff and backfill exclusions. Missing images produce no image block.

The saved template source is `docs/newsletter/weekly-digest.html`. Copy it into Brevo template #5 when changing the design. Local desktop and phone screenshots in `docs/newsletter/screenshots` verify the design using real article content. They are design checks, not proof of Brevo delivery. A new scheduled run is still required to verify the new image field in received mail.

Inbox sender icons are separate from the email body. The current Gmail sender is rewritten to a Brevo domain. BIMI branding needs an authenticated sender domain and the receiving provider's support. Some apps also use contact photos or Gravatar. [Spark documents those avatar sources](https://sparkmailapp.com/help/manage-your-inbox/avatars-in-spark). No sender icon, plan or sender domain was changed.

## December 3 received digest checks

The existing integration #444023 created draft #8 automatically at 4:03 p.m. America/Denver from the live Atom feed. No preview JSON was supplied for that automatic draft. Samples went only to the owner's Gmail mailbox through its newsletter test alias. The temporary test list was separate from the subscriber list.

The 4:31 p.m. sample contained five correct titles and article links. It exposed a missing excerpt mapping. After adding the Atom SUMMARY fallback, the 4:33 p.m. sample contained all five real excerpts. The 4:43 p.m. sample also displayed the site logo. All five tracked article links were opened and landed on the matching live articles. Brevo test links expire after 30 minutes, so later expiry is not a production link failure.

The received sender name was Mr. Game and Sweat. The actual From address was rewritten to a Brevo sending domain. Reply To was mrgameandsweat@gmail.com. The received desktop body is shown in [this cropped screenshot](newsletter/screenshots/received-text-desktop.jpg). It predates the photo field fix and does not prove photo delivery.

The saved template #5 matches the checked in HTML, including the logo, SUMMARY fallback and conditional NEWSLETTER_IMAGE block. The postal footer matches the original. No plan was purchased and no unsubscribe state was changed.

The image feed change passed 11 fixture tests with 79 assertions, helper tests, logging tests, 796 post checks and the 860 page site build. PR #132 passed its build and browser checks before merging. The deployed Atom feed contains ten image URL fields. All five image URLs used by the design returned image/jpeg. Local desktop and phone views were inspected before pushing. Those screenshots verify the design, not automatic image delivery.

### Separate received photo layout check

At 5:24 p.m. the owner mailbox received a separate layout sample with all five article photos and the smaller site logo. The content and image URLs came from the live Atom feed, but were supplied manually for this sample. This verifies image delivery and desktop appearance only. It does not count as automatic feed mapping. Gmail loaded all six images. The phone design screenshot remains a browser viewport check, not a physical phone mail client test.

Draft #8 was temporarily given this rendered content for the layout sample, then restored to its dynamic HTML. The restored editor matched the original exactly. Saved template #5 stayed dynamic throughout. The received layout is shown in [this cropped Gmail screenshot](newsletter/screenshots/received-photos-desktop.jpg).

### Final saved settings and remaining checks

The existing integration #444023 was saved Active with automatic campaign sending on. Reopening its settings confirmed Sunday at 09:00 America/Denver, source https://mrgameandsweat.com/newsletter.xml, subscriber list Mr. Game and Sweat (#3), and RSS Default Template EN (#5). Brevo displayed December 6 at 09:00 as the next scheduled campaign time. The sender name, Gmail sender selection and reply address remained unchanged. The footer was preserved and no plan was purchased.

The temporary Thursday 17:30 check did not produce another draft by 5:32 p.m. No new provider error email appeared. Only draft #8 remained. That absence does not prove duplicate suppression or explain whether Brevo completed another fetch. The new NEWSLETTER_IMAGE field has not been observed in an automatically created campaign. The separate 5:24 p.m. layout sample does not close that gap.

The production RSS feed returned HTTP 200 with zero items. Its first nonempty campaign therefore remains untested. A real eligible article is needed to finish that check. No article dates, IDs, launch cutoff or backfill markers were changed to force a test. Old article edits, repeated sending and a later quiet week still need provider observation.

The main subscriber list contains two unsubscribed owner records and currently has no eligible recipients. Their suppression history was preserved. The owner test alias remains separate from that list. The inbox sender icon is still unresolved. Adding the logo inside the email does not set that icon.

When a real eligible article is published, inspect the new automatically generated campaign and send an approved owner test without editing its content or parameters. Compare its title, excerpt, link and photo with the live RSS item. That is the remaining feed mapping check.

## December 4 domain sender and inbox logo

The owner approved four DNS records for Brevo. Name.com now has the ownership TXT record, both Brevo DKIM CNAME records and a DMARC monitoring record with `p=none`. The existing website records were preserved. Brevo confirmed that the domain is authenticated and the new sender is verified.

Saved template #5 and integration #444023 now send as Mr. Game and Sweat from `newsletter@mrgameandsweat.com`, with replies going to `mrgameandsweat@gmail.com`. The integration remains Active with automatic sending on Sunday at 09:00 America/Denver. Its feed, subscriber list, template and footer were preserved.

At 11:30 a.m. America/Denver, the owner mailbox received a template test from the new address. Gmail Show original reported SPF PASS, DKIM PASS for mrgameandsweat.com and DMARC PASS. The From address was no longer rewritten to a Brevo domain. The screenshot below includes only the authentication results, with recipient details and raw headers excluded.

![Received email authentication results](newsletter/screenshots/sender-authentication.jpg)

The owner supplied a phone screenshot showing the site logo beside this received email in their inbox. This verifies the requested icon in that inbox. It does not establish which avatar source the app used or guarantee the same result in every mail provider. The private phone screenshot was not added to the repository.

No certificate, subscription or plan was purchased. No BIMI record or Apple branding account was configured. The owner declined paid logo certification. The inbox icon worked after the domain sender change without that purchase.

This sample tested sender identity and authentication only. It had no feed item parameters and does not close the earlier automatic photo import or first nonempty production feed checks.
