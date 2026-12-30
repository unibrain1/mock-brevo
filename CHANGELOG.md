# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). From 1.1.0 on, this
fork (unibrain1/mock-brevo) follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html)
with its own version numbers; each release notes the upstream
(c0boleis/mock-brevo) version it is based on.

## [Unreleased]

- Project facts: `deploy_on` is now `push`, so the Repo Pulse board shows a published release as Live. The host of the board cannot see the development hosts that run this image.

## [1.4.1] — 2026-12-30

Fork release, based on upstream 1.0.0. The image is now published by the shared container workflow. The app does not change.

- CI (#112): `container-image.yml`, a caller of the shared `unibrain1/ci` workflow, replaces `release.yml`. A published GitHub release now publishes the image, and a tag push alone publishes nothing. A push to `main` publishes `edge` and `sha-<commit>`. `scripts/smoke-test.sh` tests the image before it gets a tag. The image no longer gets the `<major>` or `main` tag, the `io.github.unibrain1.upstream-version` label or an SBOM, and it does not go to Docker Hub. It still has the BuildKit default provenance.
- Docker (#112): the build args are `VERSION`, `REVISION` and `CREATED`. `IMAGE_VERSION` and `SOURCE_URL` are removed. Each `FROM` is pinned by digest.
- Dev dependencies: the `re2js` npm override is removed. `markdownlint` 0.42.2 pins `re2js` 2.9.1, which is newer than the patched 2.8.7. The `katex` override stays.
- CI: the shared workflows move from `unibrain1/devkit` to the public repo `unibrain1/ci`, pinned to v1.13.0 (`728683e`). The Dependabot group `devkit` is now `ci` (`unibrain1/ci*`).
- CI: the devkit callers pin the v1.7.1 commit (`7ce2aa0`).
- CI: the `github-actions` entry in `dependabot.yml` gets the devkit baseline groups: `devkit` (`unibrain1/devkit*`) and `actions` (`*`). A devkit pin bump now has its own PR, which a person merges at a milestone boundary. The cooldown skips `unibrain1/*` releases. The schedule, assignee, PR limit and the other ecosystems stay.
- CI: `claude-code-review.yml`, `claude.yml` and `secrets-scan.yml` pin the devkit workflows to the v1.6.0 commit (`0a8f66d`) instead of `@main`, as the devkit baseline does. `secrets-scan.yml` keeps its `permissions: contents: read` block.
- CI: `release.yml` no longer syncs the README to Docker Hub (`peter-evans/dockerhub-description` removed). The Docker Hub image push and login stay, and run only when the Docker Hub secrets exist. The devkit `dependabot-automerge.yml` caller has no `exclude:` input, so the default exclude list must cover each action in `release.yml`.
- CI: the Claude review and `@claude` use the shared devkit workflows (`unibrain1/devkit`, `@main`). The review checks move from the workflow prompt to `.claude/rules/api-review.md`. Local sessions use the devkit `flow` plugin (`.claude/project.md`, the flow block in `CLAUDE.md`).
- CI: the Claude review posts line findings as inline comments. The `claude-review` check fails if this run posted no review. The Blocking check reads only Claude comments from this run, not the last comment on the PR. `claude.yml` sets `--model claude-sonnet-5-5` and gets write permissions, so it can reply.
- Dev dependencies: `markdownlint-cli2` 0.23.3 → 0.24.0. It brings `markdown-it` 15.0.3, which fixes Dependabot alerts #5, #6 and #7.
- Dev dependencies: remove the `smol-toml` override, because `markdownlint-cli2` 0.24.0 brings the patched 1.9.1. The `katex` override stays (without it, `katex` resolves to 0.16.47). `npm audit fix` lifts `fast-uri` to 3.1.9.
- Dev dependencies: an npm override lifts `re2js` 2.8.6 → `^2.8.7` (Dependabot alert #8, quadratic-time denial of service). `markdownlint` 0.42.0 pins 2.8.6 exactly, so Dependabot cannot fix it. The package is not in the image.
- Dev dependencies: npm overrides lift `minimatch` 10.2.6 → `^11.0.4` and `glob` 13.0.6 → `^14.0.3` (moderate advisories GHSA-g3hv-75wg-m249 and GHSA-3g3m-2fjr-6pw4). `eslint` and `htmlhint` pin the old major versions. Neither package is in the image.
- Dev dependencies: the `minimatch` override moves to `^11.0.10` (Dependabot alert #13, quadratic compile time) and the `glob` override to `^14.0.6` (Dependabot alert #11, `ignore` patterns without the brace-expansion limit). Neither package is in the image.
- Docker: the build image moves to `maven:3.10-eclipse-temurin-25`. Dependabot no longer opens PRs for the `maven` image, because it proposed non-LTS JDK versions. Update that tag by hand.

## [1.4.0] — 2026-10-11

Fork release, based on upstream 1.0.0. One account can be deleted on its own, and the email drill-down is easier to read.

- Delete one account (#45). New admin route `DELETE /mock-status/accounts/{apiKey}` deletes the account and all of its data in one transaction, and returns the deleted counts (`404` for an unknown key). Other accounts do not change. In the admin UI, the Actions column is now a "⋯" menu per account with "Delete this key…" (with a confirm step) and "New campaign…".
- Admin UI: the emails drill-down renders a detail row only when it opens, so a poll no longer formats up to 50 hidden payloads. The 2s poll skips a rebuild while text is selected in the table, so a selection (for example a `messageId` to copy) stays. An open "Received request" box keeps its scroll position (#39).
- Admin UI: the "Received request" box in the email detail row wraps long lines, such as `htmlContent`, and keeps the JSON indentation (#43).
- CI: the Docker actions move to their Node 24 releases (`setup-qemu-action@v4`, `setup-buildx-action@v4`, `login-action@v4`, `build-push-action@v7`), with `dockerhub-description@v5` and `checkout@v7` in `release.yml`. This removes the "Node.js 20 is deprecated" warning. Lint tooling: npm `overrides` lift `katex` to `^0.18.2` and `smol-toml` to `^1.9.1` (Dependabot alerts that it could not fix, because `markdownlint-cli2` pins the old versions). Neither package is in the image.

## [1.3.0] — 2026-10-11

Fork release, based on upstream 1.0.0. Sent emails show their tags in the log, the admin route and the admin UI.

- Sent emails are easier to check (#36). Each `POST /v3/smtp/email` writes one INFO log line with `messageId`, sender, `to`/`cc`/`bcc`, subject, `templateId` and `tags`. The line does not hold the body, attachments, `params`, `headers` or the api-key. Set `MOCK_LOG_SENDS=false` to turn it off. `GET /mock-status/accounts/{apiKey}/emails` returns a `tags` array for each email. In the admin UI, the `emailsSent` counter opens a list of sent emails with their tags. A click on a row shows its detail and the received request.

## [1.2.0] — 2026-09-28

Fork release, based on upstream 1.0.0. ElanRegistry compatibility: event report, block list and webhooks that match real Brevo.

- Admin UI: every Brevo doc link in the request log uses Brevo's current kebab-case reference slugs. 23 of them returned 404 (#29). `POST /v3/smtp/templates/{id}/sendTest` replaces the old `sendTemplate` route. New `scripts/check-doc-links.sh` checks every slug.
- New endpoints `GET /v3/smtp/blockedContacts` and `DELETE /v3/smtp/blockedContacts/{email}`, the transactional block list (#18). A fired `hard_bounce`, `spam` or `unsubscribed` blocks the recipient, with Brevo's reason codes and messages. Supports `startDate`/`endDate`, `limit` (max 100), `offset`, `senders` and `sort`. Admin routes `GET|POST /mock-status/accounts/{apiKey}/blocked` and `DELETE …/blocked/{email}` read and seed the list. The admin UI shows a `blocked` counter with a drill-down. Checked with the Brevo PHP SDK v1.0.2 `getTransacBlockedContacts` and `smtpBlockedContactsEmailDelete` calls.
- New endpoint `GET /v3/smtp/statistics/events`, the transactional email event report (#17). It lists one `requests` event per recipient of each send and every simulated webhook event, with Brevo's report event names, filters, paging, `sort` and `400 {code, message}` errors. Checked with the Brevo PHP SDK v1.0.2 `getEmailEventReport` call. The admin UI's request log now links the event report to the Brevo doc, and `GET /v3/smtp/emails` now links to the correct doc page. `POST /v3/smtp/email` now returns `400 {code, message}` for a recipient address longer than 320 characters.
- Webhooks match real Brevo deliveries (#19). They send an optional bearer token (`token` in the fire body, or `MOCK_WEBHOOK_TOKEN`), copy `tags`, `tag`, `subject`, `sender_email`, `template_id` and `X-Mailin-custom` from the sent email, add `id`, `ts_event`, `ts_epoch`, `uuid` and `sending_ip`, and use Brevo's `YYYY-MM-DD HH:MM:SS` `date` and field set per event. They go out as HTTP/1.1 with a `Content-Length`. `POST /mock-webhooks/fire` also accepts `tags`, `apiKey` and `link`, and returns `recorded`. The request log masks the fire body's `token` and `apiKey`. With no known sent email, the webhook leaves out `subject`, `sender_email` and `template_id` instead of sending `null` (the other fields are always present). Every fired event is stored in a new shared email-event table, which `POST /mock/reset` clears.
- Docs: README, CLAUDE.md, config comments and the pom description no longer name the upstream author's app. The README explains the API base URL and web UI base URL for apps in Docker without app-specific variables (#16).

## [1.1.0] — 2026-09-27

Fork release, based on upstream 1.0.0. First release with the fork's own SemVer.

- Admin UI: the header shows the build version (for example `v1.1.0`). Hover it to see the upstream base and the build time. New endpoint `GET /mock-status/version`.
- Admin UI: static files are sent with `Cache-Control: no-cache` and no `Last-Modified`. A browser no longer mixes an old cached `app.js` with a new `index.html` after an image upgrade, which made the FR/EN toggle do nothing. A browser that cached the files from an earlier version can still use them once, so do one hard reload (Ctrl/Cmd+Shift+R) after this upgrade.
- Versioning: the fork now uses its own SemVer, starting with this release. The upstream base is recorded in `pom.xml` `<upstream.version>` and in the image label `io.github.unibrain1.upstream-version`.

## [1.0.0-en.3] — 2026-09-24

Fork release, based on upstream 1.0.0. First release tagged `latest`; README quick start uses the fork's image.

## [1.0.0-en.2] — 2026-09-24

Fork release, based on upstream 1.0.0. Spring Boot 3.3.6 → 4.1.1 and Java 21 → 25 (unibrain1/mock-brevo#8); JSON contract unchanged (snapshot-tested).

## [1.0.0-en.1] — 2026-09-23

Fork release, based on upstream 1.0.0. English admin UI with FR/EN toggle, English sample data and docs; optional Docker Hub publishing; tests, linting and CI.

## [1.0.0] — 2026-05-06

## [0.3.0] — 2026-04-24

add page to watch campagne information
add readme github in docker overview

## [0.2.0] — 2026-04-24

add scripts for:

- change version
- deploy

## [0.1.0] — 2026-04-24

Initial public release. Scope: cover the Brevo REST endpoints actively used by
the Enoria project and any client relying on the `getbrevo/brevo-php` SDK.

### Added

#### Brevo API surface

- `GET /v3/account` with full payload (`organization_id`, `user_id`,
  `enterprise`, `dateTimePreferences`, plan, address, relay,
  marketingAutomation — all SDK-required fields populated).
- `POST /v3/smtp/email` with payload persistence and returning a synthetic
  `messageId`.
- `GET /v3/senders` with generated IPs.
- `GET/POST /v3/contacts/lists`, `POST /v3/contacts/import` (CSV), `GET
  /v3/contacts/lists/{id}/contacts`, `DELETE /v3/contacts/lists/{id}/contacts`,
  `PUT /v3/contacts/{identifier}`.
- `GET/POST /v3/emailCampaigns` + `POST /v3/emailCampaigns/{id}/sendNow` with
  faker-generated statistics (globalStats, campaignStats, statsByDevice…).
- `GET/POST /v3/smtp/templates` with non-null defaults on all required fields.
- `GET/POST /v3/contacts/folders`.

#### Platform

- Auto-provisioning: any non-empty `api-key` header creates a new tenant on the
  fly with a deterministic `organization_id`, a default sender, and 2 seeded
  faker campaigns.
- Strict account scoping for every persisted entity.
- File-based H2 database, survives restarts.
- Optional SMTP forward relaying captured emails to a real SMTP catcher
  (Mailpit, MailHog…). Activated by default in the `dev` Spring profile.
- Outbound webhook fire endpoint (`POST /mock-webhooks/fire`) for simulating
  `delivered`, `opened`, `click`, `hard_bounce`, etc.

#### Admin web UI

- Single-page UI at `/` with two tabs (accounts / REST calls).
- Light / dark theme toggle with persistence; Monaco Editor syncs its theme.
- Monaco Editor for JSON bodies with folding, read-only, view-state preserved
  across auto-refresh cycles.
- Copy-to-clipboard button on every body.
- Inline form to create faker campaigns per account.
- Direct links to the matching Brevo documentation page for each logged route.
- In-memory ring buffer of the last 500 REST calls with full headers and bodies
  (request body / response body, truncation at 16 KiB).

### Disclaimer

Not affiliated with Brevo SAS. "Brevo" is a trademark of Brevo SAS. Every
endpoint is re-implemented from the publicly documented API contract; no Brevo
source code is redistributed.
