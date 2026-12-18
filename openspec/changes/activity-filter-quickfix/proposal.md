# Proposal

## Why

Activity was hard to filter and hard to read. Every Apply in the filter sheet pushed the "To" day one day later,
even when only the token changed, and the day shown drifted with it. Channels showed wire values (`cli-local`),
there was no way to narrow by kind of record, the actor was a raw id typed by hand, the only sign of an active
filter was a count on a button, and each row printed `task.update` with the record's full id.

## What Changes

- Days are kept as the calendar days picked, in local time, and turned into tix's inclusive instant window only
  when the request is made: from local midnight of the first day to the last instant of the last day.
- A kind-of-record filter (task, comment, project, API token, ...). tix's `subject_type` takes one value, so it is
  single-select for now.
- Channels, surfaces and kinds read as words ("CLI (local)", "Terminal UI", "API token") in every locale.
- Each active filter is a removable chip under the search field, with Clear filters beside them.
- Rows say what happened ("Task updated"), who did it by name, the record by its task reference or a short id, and
  how long ago. Actions the app has no words for show as tix recorded them. The detail is unchanged.
- The actor is picked from the tenant's people and agents; when that list cannot be read the id field stays.
- No server change.

## Impact

- Capabilities: `audit-log`.
- Code: `data/repositories/audit_repository.dart`, `features/audit`, `core/l10n/via_label.dart`, l10n (en, bg,
  de, fr).
