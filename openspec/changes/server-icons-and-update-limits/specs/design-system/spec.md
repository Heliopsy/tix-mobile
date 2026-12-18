## ADDED Requirements

### Requirement: Project marks show the icon the server sets

Every project mark and chip SHALL draw the project's uploaded image when it has one, else its built-in icon, else
its text icon, else (marks only) the first two letters of its name. The image SHALL be read from
`GET /api/v1/projects/{key}/icon` once per image digest, so a new upload shows without restarting.

#### Scenario: Built-in icon on a task row

- **WHEN** project `web` has the built-in icon `rocket` and no image
- **THEN** its chip on a task row shows the rocket glyph before `web`

#### Scenario: Uploaded image in the project list

- **WHEN** a project has an uploaded image
- **THEN** its mark in the project list, the project picker and the lane head shows that image

### Requirement: A project mark never shows an empty square

While a project's image loads, or when it cannot be read, its mark SHALL show the built-in icon, text icon or
monogram it would show without an image.

#### Scenario: Image still loading

- **WHEN** a project with an image and the built-in icon `rocket` is drawn before the image arrives
- **THEN** the mark shows the rocket glyph
