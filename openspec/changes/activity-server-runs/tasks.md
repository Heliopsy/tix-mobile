# Tasks

## 1. Pin

- [x] 1.1 tix.lock at v0.79.0, `just openapi-sync gen`, doc anchors and engine notices regenerated

## 2. Behaviour

- [x] 2.1 `supportsActivityRuns` and `activityRunsSupported`
- [x] 2.2 The feed asks for `fold=true` on every page from v0.79.0
- [x] 2.3 Rows group by `display.run.first_seq` and show the run's summary and count
- [x] 2.4 Drop `sameRun`, the run phrases and `activityRunPredicate` with their strings in every language
- [x] 2.5 `ActivityVocab` prefers localised facet labels for kinds, channels and surfaces

## 3. Tests

- [x] 3.1 Grouping by run, count past the page, a run never crossing a day
- [x] 3.2 A v0.78 server is not asked to fold and its rows stand alone
- [x] 3.3 Facet labels win from v0.79.0 and fall back to the app's words
