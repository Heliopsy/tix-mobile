## ADDED Requirements

### Requirement: The user list and actor screen draw pictures

The user list and the actor screen SHALL draw an actor's picture when it carries `avatar_image`, and the monogram,
or the agent glyph for an agent, otherwise.

#### Scenario: User list

- **WHEN** the user list shows ada, who has a picture, and bob, who has none
- **THEN** ada's row draws her picture and bob's his monogram

### Requirement: An administrator sets an agent's picture

The actor screen SHALL carry the Picture section for the reader's own actor, and for any person or agent of the
tenant when the reader holds `user:admin`, sending to `/api/v1/actors/{id}/avatar`. It SHALL never offer it for the
system actor.

#### Scenario: Admin opens an agent

- **WHEN** a tenant admin opens the actor screen of agent atlas
- **THEN** the screen offers Choose picture, which uploads to atlas's picture

#### Scenario: Member opens somebody else

- **WHEN** a member without `user:admin` opens another person's actor screen
- **THEN** the screen draws the picture or monogram and offers no picture controls
