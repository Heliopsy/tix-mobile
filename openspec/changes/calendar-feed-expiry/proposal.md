# Proposal

## Why

tix 0.71.5 bounds a calendar feed created with an API token that expires: the feed ends when the token does,
and `calendar.show` reports it as `expires_at`. The app's feed screen said only that a feed was active, so a feed
created from a short-lived token would go quiet one day with nothing on the screen to say why.

## What Changes

- The calendar feed screen shows when the feed ends, with the token that created it, when tix reports an expiry,
  and says it ended once that time has passed.
- Creating or rotating a feed keeps the expiry tix answered with.
- A feed without `expires_at` (any feed from a session or a token that never expires, or an older server) shows
  no expiry, as before.

## Impact

- Capabilities: `calendar-feed`.
- Code: `features/account` (calendar screen and provider), l10n (two strings added).
