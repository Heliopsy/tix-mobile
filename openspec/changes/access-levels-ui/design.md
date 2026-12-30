# Design

## Gating

`Access` (the last `whoami`) answers `levelsOn`, `visibilityOn` and `explainOn` from `features`. Every new control
checks one of them, so a tenant with the flags off gets the same screens as before. Rows also pass `showLevel` in
`TaskFacts` rather than relying on the server leaving `level` out, because a cached answer can outlive the flag.

The explanation route works whatever the flags say, but it only says something the app did not already show when a
flag is on, so the sheet and the Why? action are gated on `explainOn` too.

## Ceilings

`ceilingIn(projectId)` reads `ceilings.projects` by project ID, then `ceilings.default`. A tenant admin's `whoami`
may carry no ceilings at all, which tix reads as every level, and so does the app. The picker and Add with details
offer only levels at or below that ceiling; the server still decides and its refusal is shown.

## Design system

Port of tix web's `840-access-levels.css` and `850-access-explain.css` into `core/design/components/access.dart`:
`LevelMark` (public quiet, internal muted outline, confidential ink outline, restricted filled ink), `VerdictHeading`,
`FactorRow` and `RefusalBlock`. They get a gallery section and goldens of their own, so no existing golden changes.

Factor names are shown as tix sends them, in mono, as the web does. Summaries, sources and fixes are the server's
sentences and are not translated by the app.

## Visibility

An agent's mode is set with `PUT /actors/{id}/visibility` from its page, by its owner or a tenant admin; anyone
else sees it read only. A token's mode is fixed at issue, so the token form offers it and the list only names it.
