## ADDED Requirements

### Requirement: The account screen draws my picture

The account screen SHALL draw the caller's picture in the profile heading when `whoami` carries `avatar_image`, and
the monogram otherwise or when the picture cannot be read.

#### Scenario: Picture set

- **WHEN** ana has a picture and opens the account screen
- **THEN** the heading draws her picture, labelled Ana

#### Scenario: Picture cannot be read

- **WHEN** ana has a picture and reading it fails
- **THEN** the heading draws her monogram

### Requirement: I set and replace my own picture

The account screen SHALL carry a Picture section with Choose picture, and Take photo on a device with a camera. The
picked image SHALL be sent to `PUT /api/v1/actors/~/avatar` as `name`, `content_type` and base64 `data`. On success
the new picture SHALL be drawn wherever the caller is.

#### Scenario: Upload

- **WHEN** ana chooses a PNG
- **THEN** the app sends it to `/api/v1/actors/~/avatar` and her heading draws the new picture

#### Scenario: Cancelled

- **WHEN** ana opens the picker and cancels it
- **THEN** nothing is sent

### Requirement: A refused picture says why

tix SHALL decide what it accepts. A refused upload SHALL be shown in the Picture section with tix's message, and the
picture SHALL be left as it was.

#### Scenario: Too large

- **WHEN** tix refuses an upload saying a picture may be at most 1 MiB
- **THEN** the Picture section shows that message and the old picture stays

### Requirement: I remove my own picture

While a picture is set, the Picture section SHALL offer Remove picture, which SHALL ask before sending
`DELETE /api/v1/actors/~/avatar`. Afterwards the monogram SHALL be drawn.

#### Scenario: Remove

- **WHEN** ana presses Remove picture and confirms
- **THEN** the app sends the delete and her heading draws her monogram

#### Scenario: No picture, nothing to remove

- **WHEN** ana has no picture
- **THEN** the Picture section offers no Remove picture

### Requirement: The Picture section needs a server with pictures

The Picture section SHALL be offered only when the server's version is at least the tix release that adds pictures,
or cannot be read, and not to a token pinned to a project, which tix refuses.

#### Scenario: Older server

- **WHEN** the server reports a version before pictures
- **THEN** the account screen has no Picture section
