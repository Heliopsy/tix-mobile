# workflow-admin

## MODIFIED Requirements

### Requirement: Transitions are chosen per state

Each state SHALL show the other states as "can move to" chips; a chip toggles the transition. A chosen chip SHALL
open its rules: comment required, dependencies done first, and a required scope. The editor SHALL show how many
steps each state is from the initial one, and name states no route reaches.

#### Scenario: Comment required

- **WHEN** a person marks doing to blocked as needing a comment and saves
- **THEN** that transition is sent with `requires_comment: true`

#### Scenario: Dependencies done first

- **WHEN** a person marks todo to doing as needing dependencies done and saves
- **THEN** that transition is sent with `requires_dependencies_done: true`, and a transition that already had it
  keeps it

#### Scenario: Unreachable

- **WHEN** no transition leads to a state
- **THEN** the editor says no route reaches it
