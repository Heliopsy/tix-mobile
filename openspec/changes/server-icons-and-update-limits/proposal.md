# Proposal

## Why

Two things the server or GitHub tells the app get lost on the way to the screen.

Projects can wear an uploaded image or one of tix's built-in icons, but only the project settings screen reads the
image. Every list, picker, lane head and task row draws the text icon or the monogram instead, and the chip on a
task row, a Watch event or a template ignores the built-in icon and the image altogether, so a project with either
shows as its bare key. A tenant's icon is read from `whoami` only at sign-in or when the connection lacks its
identity, so an icon changed on the web shows only after signing in again.

The update check asks `api.github.com` without a token, which allows 60 requests an hour per IP address, shared by
everything on the network. When the quota is spent GitHub answers 403, and the app reports that as "Couldn't reach
GitHub to check for updates", which sends people looking for a network problem that is not there.

## What Changes

- One project mark path: `ProjectMark`, `ProjectChip` and a new text-sized `ProjectGlyph` take the project's key and
  icon fields and resolve the uploaded image themselves through `projectIconImageProvider`, keyed by the image's
  digest, falling back to the built-in icon, the text icon and the monogram. Every project call site uses it, and
  task rows and cards carry the built-in icon and image digest in `TaskFacts`.
- The session reads `whoami` again when the app comes back to the foreground, at most every ten minutes, so a
  tenant's new name or icon shows without signing in again.
- The update check tells a GitHub rate limit (403 or 429 with no requests left, or a `Retry-After`) from a network
  failure and says when it will try again, in local time. Other HTTP errors say GitHub answered with an error and
  give the status.
- The check sends the ETag of the last answer with `If-None-Match` and reuses the stored release on 304, which GitHub
  does not count against the limit. After a rate limit it makes no request until the reset time.
