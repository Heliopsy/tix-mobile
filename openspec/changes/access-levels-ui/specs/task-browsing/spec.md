# task-browsing

## ADDED Requirements

### Requirement: Rows mark sensitive tasks

While `task-access-levels` is on, task rows and cards SHALL mark a level above public, restricted most strongly,
and SHALL mark nothing for public. With the flag off they SHALL mark no level.

#### Scenario: Confidential

- **WHEN** a listed task is confidential and levels are on
- **THEN** its row carries the confidential mark

### Requirement: The filter language reads level

A `level:NAME` term SHALL become the `level` parameter and `-level:NAME` the `not_level` one, and a name that is no
level SHALL be refused as invalid. The filter field SHALL complete `level:` only while levels are on.

#### Scenario: Negated

- **WHEN** the filter is `-level:public`
- **THEN** the listing asks with `not_level=public`
