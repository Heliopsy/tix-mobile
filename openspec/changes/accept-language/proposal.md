# Proposal

## Why

tix now words Activity's sentences (`GET /audit?display=true`) and its facet labels (`GET /audit/facets`) in the
language `Accept-Language` asks for: English, Bulgarian, German or French, falling back to English. The app sent
no `Accept-Language`, so a reader using the app in Bulgarian got English sentences from the server beside
Bulgarian labels from the app.

## What Changes

- Every request asks for the language the app shows: the one picked in Settings, else the first system language
  the app speaks, else English, resolved the way `MaterialApp` resolves it.
- The language is read when each request goes out, so clients built before a switch follow it at once.
- Older servers ignore the header, so `tix.lock` stays where it is.

## Impact

- Capabilities: `api-client`.
- Code: `data/api/transport.dart` (the header on every request), `core/session/api.dart` (every client built gets the app's language).
