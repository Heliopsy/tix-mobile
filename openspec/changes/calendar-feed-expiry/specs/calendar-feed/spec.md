## ADDED Requirements

### Requirement: The screen says when a feed ends with its token

When `calendar.show`, create or rotate reports an `expires_at`, the calendar feed screen SHALL show the day the
feed ends with the API token that created it, and SHALL say it ended once that day has passed. A feed without
`expires_at` SHALL show no expiry.

#### Scenario: A feed created with an expiring token

- **WHEN** `calendar.show` answers a feed with `expires_at` in the future
- **THEN** the screen shows the day it ends

#### Scenario: The token has expired

- **WHEN** `calendar.show` answers a feed with `expires_at` in the past
- **THEN** the screen says the feed ended on that day

#### Scenario: A feed that does not expire

- **WHEN** `calendar.show` answers a feed without `expires_at`
- **THEN** the screen shows no expiry
