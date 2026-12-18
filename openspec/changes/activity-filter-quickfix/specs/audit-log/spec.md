## MODIFIED Requirements

### Requirement: The audit log is filtered and paged

The audit log screen SHALL list entries newest first, a keyset page at a time, and SHALL narrow them by text, access channel, surface, kind of record, actor, action, API token and calendar days. A change of filter SHALL start a new listing.

#### Scenario: SSH only

- **WHEN** a person picks the ssh channel
- **THEN** the list asks for `via=ssh` and shows only those entries

#### Scenario: Token

- **WHEN** a person filters by the token name `ci-bot`
- **THEN** the request carries `token=ci-bot`

#### Scenario: Kind of record

- **WHEN** a person picks the Project kind
- **THEN** the request carries `subject_type=project`

## ADDED Requirements

### Requirement: Days are whole local days

The audit log SHALL keep the days a person picks as calendar days and SHALL ask tix for the window from local midnight of the first day to the last instant of the last day. Applying the filters again SHALL send the same window.

#### Scenario: Applying twice

- **WHEN** a person picks today as the last day, applies, then changes only the token and applies again
- **THEN** both requests carry the same `until`, the last instant of today in local time

### Requirement: Active filters show as chips

Every active filter SHALL show as a chip under the search field naming the filter and its value in words, and removing a chip SHALL drop only that filter. Clear filters SHALL drop them all.

#### Scenario: Dropping one filter

- **WHEN** the log is narrowed to the Project kind and the person removes its chip
- **THEN** the request no longer carries `subject_type` and the other filters stay

### Requirement: Rows read as words

Each row SHALL say what happened in words where the app knows the action ("Task updated"), falling back to the action as recorded, and SHALL name the actor by name, the record by its task reference or a shortened id, and the time relative to now. Channels, surfaces and kinds SHALL read as words in every locale.

#### Scenario: A task update

- **WHEN** an entry records `task.update` by `@ana` on a task whose snapshot carries the reference `infra-7`
- **THEN** its row reads "Task updated" and names ana and Task infra-7, without the full id

#### Scenario: An unknown action

- **WHEN** an entry records `retention.update`
- **THEN** its row shows `retention.update`

### Requirement: The actor is picked by name

The filter sheet SHALL offer the tenant's people and agents by name to narrow the log to one actor, and SHALL fall back to an id field when that list cannot be read.

#### Scenario: Picking an actor

- **WHEN** a person picks Raj in the filter sheet
- **THEN** the request carries Raj's actor id
