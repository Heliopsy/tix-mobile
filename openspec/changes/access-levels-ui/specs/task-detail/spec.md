# task-detail

## ADDED Requirements

### Requirement: The task screen shows and changes the access level

While `whoami` lists `task-access-levels`, the task screen SHALL show the task's level, public included. A reader
who may change the project SHALL change it with a picker offering only the levels at or below their ceiling in the
task's project. With the flag off the screen SHALL show no level.

#### Scenario: Capped by the ceiling

- **GIVEN** levels are on and the reader's ceiling is internal
- **WHEN** they open the level picker
- **THEN** public and internal are offered and confidential and restricted are not

#### Scenario: Flag off

- **GIVEN** `whoami` lists no features
- **WHEN** a task is opened
- **THEN** there is no level row and no access row

### Requirement: The task screen explains access

While `task-access-levels` or `agent-visibility` is on, the task screen SHALL offer "Who can see this?", which asks
`GET /access/explain` about the task for reading or a chosen action and shows the verdict, the refusal with what
would change it, and every factor in order.

#### Scenario: A refusal

- **WHEN** the server answers verdict refused with a refusal and a fix
- **THEN** the sheet shows Refused, the refusal's summary and its fix, and each factor with its outcome

#### Scenario: Allowed

- **WHEN** the server answers verdict allowed
- **THEN** the sheet shows Allowed and the factors, and no refusal

### Requirement: A refused task change can be explained

While an access flag is on, a task change the server answers `403` SHALL roll back with the server's reason and
offer Why?, which opens the access sheet for that action.

#### Scenario: A level above the ceiling

- **WHEN** a level change is answered `403`
- **THEN** the old level shows again and Why? opens the sheet asking about `level`
