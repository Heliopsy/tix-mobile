# Design

## Project icons

The image belongs to the design system's marks, not to each screen. `ProjectMark` and `ProjectChip` stay
`StatelessWidget`s that render without Riverpod when a project has no uploaded image (galleries, goldens and
component tests keep working); only when a project key and an image digest are both present do they insert
`ProjectIconImage`, a small `ConsumerWidget` that watches `projectIconImageProvider(key, digest)` in
`core/session/project_icons.dart`. The provider takes the digest as an argument it never reads, so a new upload
(new digest) reads the new bytes and an unchanged one hits Riverpod's cache while the widget is on screen. It is
auto-disposed like `tenantIconImage`: keeping every image alive would need every provider it watches to be
keep-alive too.

While the image loads, or when it cannot be read, the mark shows its built-in icon, text icon or monogram, so a
slow or failing image never leaves an empty square.

The provider moved from `features/projects/application` to `core/session`, because task rows, Watch and templates
draw project marks and a feature cannot import another.

`ProjectMark.of(project)` and `ProjectChip.of(project)` take a `Project` so call sites stop copying fields one by
one, which is how the image and the built-in icon went missing in the first place.

## Tenant icons

`SessionController` already has `_refresh`, the background `whoami` that backfills a connection's identity. The
live events provider already listens to `appResumedProvider`. `refreshIdentity()` runs `_refresh` from that
listener, throttled to once per `identityRefreshInterval` (ten minutes) because on desktop the app resumes every
time the window regains focus. No timer is added.

Tenants other than the active one in the switcher still draw their image only when the active session can read it;
that is a server permission question, unchanged here.

## Emoji on Linux desktops

The app bundles no emoji font and relies on the system's font fallback. The Flatpak runs on
`org.gnome.Platform` 51, which builds on `org.freedesktop.Platform` 25.08; that runtime ships
`share/fonts/noto-emoji/NotoColorEmoji.ttf`, and Flatpak also exposes the host's fonts. The Flatpak manifest needs
no font module. The tarball build uses the host's fonts like every other GTK app: without an emoji font installed,
emoji project icons render as boxes, and the built-in icons (Material glyphs bundled with the app) do not.

## Update check and the GitHub rate limit

Options considered:

1. **Conditional requests.** Store the `ETag` of the last 200 and send it as `If-None-Match`. GitHub documents that
   a 304 does not count against the primary rate limit. One request, one code path, and the release JSON (trimmed
   to the fields `Release.fromJson` reads, so it fits in preferences) is reused on 304.
2. **The `github.com/<repo>/releases/latest` redirect.** Read the tag from the `Location` header and call the API
   only when it differs from the cached tag. This avoids the API quota entirely for unchanged releases but adds a
   second request, depends on an undocumented HTML redirect, and still needs the API for assets.

Option 1 is simpler and uses only documented behaviour, so the feed does that.

A 403 or 429 is a rate limit when `X-RateLimit-Remaining` is `0` or a `Retry-After` is present (a 429 always is).
The retry time is `Retry-After` seconds from now, else `X-RateLimit-Reset`, else one minute, as GitHub's
documentation asks. The feed stores that time with the ETag and, until it passes, throws the rate-limit error
without a request, so neither the foreground timer nor Android's background worker nor Check now spends more of the
quota. The scheduled interval is unchanged; the limit resets within the hour, well inside it.

The ETag, the trimmed release and the retry time live in the `KeyValueStore` that already holds the update settings,
under `update.github.*`. The feed stays in `data/` and imports only the storage interface. `trustedReleaseUrl`
checks are untouched: a cached release goes through the same download checks as a fresh one.
