# Proposal

## Why

Every person and agent in the app is a circle of initials. People who share initials, and agents named alike
("Atlas build", "Atlas deploy"), look the same at a glance. tix is adding profile pictures for people and agents
(the `actor-avatars` change in heliopsy/tix), and the web draws them wherever it drew the monogram. The app should
draw them in the same places and let a person set their own.

## What Changes

- `TixAvatar` can draw a picture, in the monogram's circle and size, with the person's name as its semantics label.
  While the picture loads, when it cannot be read, and when it does not decode, the monogram stays.
- A picture is read from `GET /api/v1/actors/{id}/avatar` with the connection's credential, through the API client.
  The app keeps the bytes with the response's ETag and asks again with `If-None-Match`, so an unchanged picture is
  a 304 with no body. The `avatar_image` digest on `Actor` and `User` is the cache key: a new digest reads again,
  no digest draws the monogram without a request.
- Pictures replace the monogram where the web draws them: the account screen, the user list, the actor screen,
  comment bylines and reactors, the task's assignee and the assignee picker, and the live event list. Task rows,
  task cards and inbox rows keep the monogram, as the web's task list does, so the busiest screens send no extra
  requests. Global admin screens list people of other tenants and keep the monogram.
- The account screen gains a Picture section: choose a picture (from the gallery or a file, or take a photo on a
  phone), replace it, or remove it after a confirmation. The app sends the image as tix takes it (`name`,
  `content_type`, base64 `data`) to `PUT /api/v1/actors/~/avatar`; a phone may scale a photo down before sending.
  tix decides what it accepts, and a refusal is shown with tix's message beside the control.
- The actor screen carries the same section for whoever may change that actor's picture: the actor itself, or a
  holder of `user:admin`, which is how an administrator gives an agent a picture.
- Against a tix older than the release that adds pictures, nothing changes: no digest arrives, every actor keeps its
  monogram and the Picture sections are not offered.

## Capabilities

### Modified Capabilities

- `design-system`: the avatar draws a picture.
- `api-client`: a picture is read conditionally with its ETag.
- `account`: the reader sets and removes their own picture.
- `people-admin`: the user list and actor screen draw pictures; an admin sets an agent's picture.
- `task-detail`: assignees, comments and reactions draw pictures.

## Impact

- No new dependency. `image_picker` and `file_selector` are already used for icons and photos and support every
  platform the app ships.
- New `AvatarRepository` in `data/`, an `ActorAvatar` widget in `core/widgets/`, a conditional bytes read in
  `TixTransport`, and the Picture section shared by the account and actor screens from `core/widgets/`.

## Depends on

The tix release carrying `actor-avatars`. `tix.lock` pins it and the client is generated from its spec; until it is
released this change stays a draft.
