## MODIFIED Requirements

### Requirement: The audit log is filtered and paged

The Activity screen SHALL list entries newest first, a keyset page at a time, narrowed by one filter expression in tix's activity filter language sent whole as `filter`, with `display=true`. A change of the expression SHALL start a new listing.

#### Scenario: A project and a person

- **WHEN** the reader narrows Activity to the project INFRA and to themselves
- **THEN** the request carries `filter=project:INFRA actor:me` and `display=true`

#### Scenario: SSH only

- **WHEN** a person picks the SSH channel
- **THEN** the request carries `filter=via:ssh` and shows only those entries

#### Scenario: Token

- **WHEN** a person filters by the token name `ci-bot`
- **THEN** the request carries `filter=token:ci-bot`

#### Scenario: An older server

- **WHEN** the server reports a version before v0.78.0
- **THEN** the previous Activity screen with its own fields is shown and no `filter` is sent

## ADDED Requirements

### Requirement: Terms show as pills

Each term of the expression SHALL show as a pill naming what it selects in words, with the person's picture for an actor and the project's colour for a project, and "not" for an exclusion. Tapping a pill SHALL flip it between include and exclude; its remove button SHALL drop only that term.

#### Scenario: Excluding a channel

- **WHEN** the filter holds `via:sync` and the reader taps its pill
- **THEN** the expression holds `-via:sync` and the pill reads not Sync

### Requirement: Quick filters

Activity SHALL offer Mine, People only, Today and This week, and the project the reader came from. A quick filter SHALL be on only when its exact terms are in the expression, and a time quick filter SHALL replace any time window in force.

#### Scenario: People only

- **WHEN** the reader turns on People only
- **THEN** the expression holds `-via:system -via:sync -via:import`

### Requirement: Add filter lists the vocabulary

Add filter SHALL list people, projects, kinds grouped as Work, People and access, and Settings and integrations, actions grouped by kind, channels and tokens, from tix's audit facets and the reader's projects, with a search over all of them. Each option SHALL add its term, and an exclude button SHALL add it negated.

#### Scenario: Excluding a kind

- **WHEN** the reader opens Add filter and excludes Sign-in sessions
- **THEN** the expression holds `-kind:session`

### Requirement: A time window

Activity SHALL offer the last hour, 24 hours, 7 days and 30 days, any time, and a custom range of days read in the reader's time zone.

#### Scenario: Last 7 days

- **WHEN** the reader picks Last 7 days
- **THEN** the expression holds `since:7d` and no other time term

### Requirement: Runs fold into one row

Entries by the same actor back to back, about the same task or with no task the same action on the same kind, SHALL fold into one row that counts them and expands to show each. A run SHALL never cross a day heading.

#### Scenario: Tokens made in a row

- **WHEN** nadia created 25 API tokens one after another
- **THEN** one row reads that nadia created 25 of them and expands to the 25 entries

### Requirement: Rows add filters

On a row, tapping the actor, the project, the kind or the channel SHALL add that term to the filter, and a long press SHALL add it excluded.

#### Scenario: Narrowing to a project from a row

- **WHEN** the reader taps the project chip INFRA on a row
- **THEN** the expression gains `project:INFRA`

### Requirement: A refused filter names its term

When tix refuses the expression, Activity SHALL show tix's reason under the field and mark the pill of the term at fault.

#### Scenario: An unknown project

- **WHEN** the expression holds `project:NOPE` and tix answers 404
- **THEN** the reason shows under the field and the NOPE pill is marked

### Requirement: Activity is reachable from what it is about

The task's History SHALL link to Activity narrowed to `task:REF`, a project's task list to `project:KEY`, and a person's screen to `actor:@handle`, for a reader who may read the audit log on a server with the activity filter.

#### Scenario: From a task

- **WHEN** the reader opens All activity on INFRA-5's History
- **THEN** Activity opens with the expression `task:INFRA-5`
