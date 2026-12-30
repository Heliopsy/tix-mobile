# account

## ADDED Requirements

### Requirement: The account screen says how far the credential reads

The account screen SHALL show the default ceiling, and how many projects have another, while `task-access-levels`
is on, and the effective visibility mode while `agent-visibility` is on, both from `whoami`.

#### Scenario: Both on

- **GIVEN** ceilings default internal with one project override and effective visibility claimable+assigned
- **THEN** the screen reads "up to internal" with one other ceiling, and both modes
