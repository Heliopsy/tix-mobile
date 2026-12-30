# people-admin

## ADDED Requirements

### Requirement: An agent's visibility mode

While `agent-visibility` is on, an agent's page SHALL show its visibility mode. Its owner or a tenant admin SHALL
change it there with `PUT /actors/{id}/visibility`; anybody else SHALL see it read only.

#### Scenario: The owner changes it

- **WHEN** the agent's owner picks assigned
- **THEN** the app sends `{"visibility": "assigned"}` and says it was saved

### Requirement: A token's visibility mode

While `agent-visibility` is on, the token form SHALL offer a visibility mode, sent only when narrower than grant,
and the token list SHALL name a token's mode when it is narrower than grant.

#### Scenario: Issued held to claimable

- **WHEN** a token is issued with claimable picked
- **THEN** the create request carries `visibility: claimable`
