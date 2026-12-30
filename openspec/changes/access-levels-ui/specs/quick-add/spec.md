# quick-add

## ADDED Requirements

### Requirement: Add with details offers an access level

While `task-access-levels` is on, Add with details SHALL offer the project's default and every level at or below
the reader's ceiling in the chosen project, and SHALL send `level` only when one is picked. With the flag off it
SHALL offer no level.

#### Scenario: Capped per project

- **GIVEN** a default ceiling of internal and restricted in project web
- **WHEN** the form is in project infra
- **THEN** confidential and restricted are not offered, and in web they are

#### Scenario: Default

- **WHEN** the project default is kept
- **THEN** the request carries no `level`
