# Design

- **Days, not instants, in the query.** `AuditQuery.since` and `until` hold calendar days. `sinceAt` and `untilAt`
  turn them into UTC instants for the request: local midnight of `since`, and one millisecond before the local
  midnight after `until`, since tix's `until` includes the instant it names. The form never adds a day itself, so
  reopening it and applying again sends the same window.
- **One kind.** `subject_type` is a single string in the pinned OpenAPI document, so the kind chips are
  single-select. Several kinds, exclusions and a facets endpoint wait for the server.
- **Words with a fallback.** Action words come from a small table of `kind.verb` pairs; anything else (three-part
  actions, kinds the app does not know) shows the raw action, so a newer server never reads wrong.
- **Actors from the people list.** The tenant's actors are read once through `PeopleRepository.actors()`, as Watch
  does, and name both the rows and the picker. The id field is the fallback when the list cannot be read.
