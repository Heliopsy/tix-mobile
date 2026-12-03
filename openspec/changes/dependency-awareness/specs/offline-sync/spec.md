# offline-sync

## ADDED Requirements

### Requirement: Replayed moves report what still waits

A move replayed from the outbox whose answer carries `open_dependencies` SHALL be reported once after the replay,
in the same words as an online move. A replayed move refused by a dependency gate SHALL become a conflict whose
reason is the server's text.

#### Scenario: Replayed done

- **WHEN** a queued move of infra-1 to done is replayed and the answer names infra-2 as open
- **THEN** the app says "infra-1 is done but still waits on infra-2 (todo)" once
