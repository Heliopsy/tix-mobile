# Proposal

## Why

tix v0.79.0 marks runs of back-to-back work itself (`GET /audit?fold=true`): every entry of a run of two or more
carries `display.run` with its count, its first and last sequence numbers and one sentence for the whole run, in
the reader's language. It also words the `audit/facets` labels by `Accept-Language`. The app folded runs with a
port of tix's rule and worded them with its own sentences, which could drift from the web and from each other.

## What Changes

- tix.lock moves to the v0.79.0 release; the vendored OpenAPI document, the generated client, the doc anchors and
  the engine's licence notices follow it.
- Against v0.79.0 or later, Activity asks for `fold=true` and draws one row per run, grouped by
  `display.run.first_seq`, with the run's summary and count.
- The client-side run rule (`sameRun`) and run sentences (`activityRunPredicate`) are removed with their strings.
  A v0.78.x server gets no folding: each entry is its own row.
- Against v0.79.0 or later, kinds, channels and surfaces take the facets' labels first, falling back to the app's
  words when the server gives none.

## Impact

- Capabilities: `audit-log`.
- Code: `core/capability/server_features.dart` (`supportsActivityRuns`), `core/session/integrations.dart`
  (`activityRunsSupported`), `data/repositories/audit_repository.dart` (`fold`), `features/audit`, l10n.
