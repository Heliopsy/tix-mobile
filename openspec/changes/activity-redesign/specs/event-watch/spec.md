# event-watch

## ADDED Requirements

### Requirement: Watch filters read as Activity's pills

Live events SHALL show each project, event type, person and replay point in force as a pill, drawn as Activity draws its terms, whose remove button drops only that filter, with Clear all beside them. Add filter SHALL offer people, projects and event types in sections with a search, and the type quick filters SHALL stay.

#### Scenario: Removing a type

- **GIVEN** Watch is filtered on `task.*`
- **WHEN** the person taps the remove button on its pill
- **THEN** the type filter is gone and the subscription follows every type again

#### Scenario: Picking a project

- **WHEN** the person opens Add filter and picks Infrastructure
- **THEN** a pill reads Project Infrastructure and the subscription is sent with that project's id

### Requirement: Watch filters cannot exclude

Watch's pills and Add filter options SHALL offer no exclude, since the server's subscription filter and the device's actor filter only keep. A pattern or handle typed into Add filter's search SHALL be offered as typed.

#### Scenario: A typed handle

- **WHEN** the person types `@bo` into Add filter's search and picks it
- **THEN** only events by `@bo` are shown, and no option carries an exclude button
