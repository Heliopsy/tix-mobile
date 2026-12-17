## ADDED Requirements

### Requirement: An avatar draws a picture over its monogram

`TixAvatar` SHALL draw an actor's picture, when it is given one, filling the monogram's circle at the same size.
While the picture loads, and when it does not decode, the monogram SHALL show instead.

#### Scenario: A picture is drawn

- **WHEN** an avatar for Ada Lovelace is given a picture that decodes
- **THEN** it draws the picture clipped to its circle, at its size

#### Scenario: A broken picture falls back

- **WHEN** an avatar is given bytes that are not an image
- **THEN** it draws the monogram AL

### Requirement: A drawn picture is labelled with the name

A drawn picture SHALL be an image in the semantics tree labelled with the actor's name. A monogram SHALL stay out of
the semantics tree, as before.

#### Scenario: Screen reader

- **WHEN** a screen reader reaches an avatar drawing Ada Lovelace's picture
- **THEN** it reads an image labelled Ada Lovelace

### Requirement: The gallery shows avatars with pictures

The component gallery SHALL show avatars with a picture, with a picture that fails, and with none, at the sizes the
app uses, and a golden SHALL hold them in light and dark.

#### Scenario: Gallery

- **WHEN** the gallery opens
- **THEN** its Avatars block draws a picture avatar beside the monogram it falls back to
