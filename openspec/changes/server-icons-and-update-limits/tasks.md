# Tasks

## Project and tenant icons

- [x] `projectIconImageProvider` in `core/session`, replacing the projects feature's `projectIcon`
- [x] `ProjectMark` and `ProjectChip` read the uploaded image; `ProjectChip` draws the built-in icon; `ProjectGlyph`
  for text-sized icons; `.of(Project)` constructors
- [x] Every project call site passes the key and icon fields: project picker, projects, fields, delete sheet, task
  switcher, lanes, Watch, templates, project settings
- [x] `TaskFacts` carries the built-in icon and image digest; task rows and cards draw them
- [x] `SessionController.refreshIdentity` on app resume, throttled to ten minutes
- [x] Checked the Flatpak runtime ships Noto Color Emoji
- [x] Tests: chip with a built-in icon, chip and mark with an image, fallback while loading, whoami on resume

## Update check

- [x] `UpdateErrorKind.rateLimited` and `http`, with the retry time and status on the error and the state
- [x] ETag with `If-None-Match`, release reused on 304, kept in preferences
- [x] No request until the reset time after a rate limit
- [x] Strings in en, bg, de, fr
- [x] Tests: rate-limit mapping (403 and 429), 304 reuse, backoff, HTTP errors, panel messages
