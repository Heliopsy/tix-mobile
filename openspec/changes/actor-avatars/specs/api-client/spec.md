## ADDED Requirements

### Requirement: Pictures are read with their ETag

The API client SHALL read an actor's picture from `GET /api/v1/actors/{id}/avatar` with the connection's credential.
It SHALL keep the response's ETag with the bytes and send it as `If-None-Match` on the next read, taking a 304 as
unchanged and answering with the kept bytes.

#### Scenario: First read

- **WHEN** the app reads ada's picture for the first time
- **THEN** the request carries the connection's credential and no `If-None-Match`

#### Scenario: Unchanged picture

- **WHEN** the app reads ada's picture again and tix answers 304
- **THEN** the request carried the ETag of the first answer and the kept bytes are drawn

### Requirement: No digest means no request

An actor whose `avatar_image` is empty SHALL draw its monogram without a picture request. A new digest SHALL read the
picture again.

#### Scenario: No picture

- **WHEN** a comment's author has no `avatar_image`
- **THEN** no request is made for their picture and the byline draws the monogram
