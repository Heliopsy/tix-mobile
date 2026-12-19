# quick-add

## ADDED Requirements

### Requirement: Add with details offers only the states a task may start in

Add with details SHALL offer a starting state chosen from the states the project's workflow starts new tasks in:
those its `create_in` lists, or every state when it lists none. It SHALL start on the workflow's initial state and
SHALL leave `status` out of the request while that state is chosen.

#### Scenario: Limited by create_in

- **GIVEN** a project whose workflow sets `create_in: [todo, doing]`
- **WHEN** a person opens Add with details for it
- **THEN** the starting state offers To do and Doing only, starts on To do, and picking Doing sends `status: doing`

#### Scenario: No create_in

- **GIVEN** a project whose workflow lists no `create_in`
- **WHEN** a person creates a task without changing the starting state
- **THEN** every state was offered and the request carries no `status`

### Requirement: A refused starting state says why

When the server refuses a create because of its state, the app SHALL show the server's reason: under the starting
state in Add with details, and as the quick-add error for a line.

#### Scenario: Refused in the form

- **WHEN** the server answers `400` naming the field `status`
- **THEN** its message shows under the starting state and the form stays open

### Requirement: Quick add marks a status the project does not start in

Quick add's preview SHALL mark a status chip naming a state the project's workflow does not start new tasks in, and
SHALL name the states it does. The line SHALL still be sent as typed.

#### Scenario: Marked chip

- **GIVEN** a project whose workflow sets `create_in: [todo]`
- **WHEN** the line `Fix login status:doing` is previewed
- **THEN** the status chip is marked and the sheet says new tasks start in To do

### Requirement: Quick add completes a starting state

When the word under the cursor starts with `status:`, quick add SHALL offer the states the line's project starts new tasks in: those its workflow's `create_in` lists, or every state when it lists none. With no project picked it SHALL use the project the line would go to, and with none it SHALL offer nothing.

#### Scenario: Limited by create_in

- **GIVEN** a project whose workflow sets `create_in: [todo, doing]`
- **WHEN** a person types `Fix status:`
- **THEN** To do and Doing are offered, Done is not, and picking Doing makes the line `Fix status:doing` followed by a space
