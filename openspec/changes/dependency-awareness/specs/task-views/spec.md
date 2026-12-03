# task-views

## ADDED Requirements

### Requirement: A move from a list says what still waits

A tick, a swipe, a board drag or a bulk move to a finishing state SHALL say, for each task its answer names,
that it still waits on open dependencies, beside the usual result and with Undo kept.

#### Scenario: Bulk move to done

- **WHEN** a person moves infra-1 and web-1 to done and infra-1 still waits on infra-2
- **THEN** the toast reads "2 tasks changed" and "infra-1 is done but still waits on infra-2 (doing)"

### Requirement: A gated tick says why

A tick whose only routes cross a transition with `requires_dependencies_done` SHALL be dashed while the task waits
on open work, and pressing it SHALL say that finishing it waits on open dependencies.

#### Scenario: Gated finish

- **WHEN** todo to done requires dependencies done and the task waits on open work
- **THEN** the tick is dashed and says "Not from here: finishing it waits on open dependencies."
