# Proposal

## Why

Activity on the app was a search box, a row of channel chips and a sheet of text fields. It could not exclude
anything, could not say "this project" or "this task", named the actor by id, hard-coded the kinds and channels
tix records, and worded actions from a table the app kept itself. tix now answers the whole activity filter on
the server (`filter`, tix #451), lists what a filter can be built from (`GET /audit/facets`) and words each row
(`display=true`), and its web Activity screen was rebuilt on top of that (tix #453). The app should read the
same way and use the same language.

## What Changes

- Activity keeps one filter expression, the language `tix audit ls --filter` and the web take, and shows each
  term as a pill: the person's picture, the project's colour, "not" for an exclusion. Tapping a pill flips it
  between include and exclude, its x removes it.
- Quick filters: Mine, People only, Today, This week, and the project the reader came from.
- Add filter opens a searchable sheet with People, Project, Kind (grouped Work / People and access / Settings and
  integrations), Action (grouped by kind), Channel and Token, each option with an exclude button. The choices
  come from `GET /audit/facets` and the reader's projects.
- A time control: last hour, 24 hours, 7 days, 30 days, any time, or a custom range in the reader's zone.
- The feed is grouped under day headings. A row shows the actor's picture, tix's sentence with the actor and
  the record tappable, the project in its colour, the kind, the channel and when. Back-to-back entries by one
  actor on one task, or the same action on the same kind with no task, fold into one counted row that expands,
  as tix's `Page.SameRun`. The action is a badge only where the sentence cannot say it.
- Tapping an actor, project, kind or channel on a row adds it to the filter; a long press excludes it.
- A filter tix refuses shows its reason under the field, with the term at fault marked.
- An empty result offers to drop the narrowest term.
- The task's History, a project's task list and a person's screen link to Activity narrowed to them.
- New rows from live events wait behind a "N new" pill while the reader is scrolled down.
- On a server older than tix v0.78.0 the previous screen stays, with its own fixed lists.
- tix.lock moves to the tix main commit carrying the server side, as before for unreleased server work.
- Live events (Watch) shows its project, type, person and replay filters with the same pills and an Add filter
  sheet built from the same options, without exclude, which its subscription cannot express.

## Impact

- Capabilities: `audit-log`, `event-watch`.
- Code: `data/repositories/audit_repository.dart`, `features/audit`, `features/watch`,
  `core/capability/server_features.dart`, `core/router`, `core/widgets/activity_link.dart`, `TixFilterOption`
  without exclude, task History, the project task list, the actor screen, l10n (en, bg, de, fr).
- API: `audit.list` with `filter` and `display`, `audit.facets`.
