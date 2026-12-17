# Design

## Contract (tix `actor-avatars`)

- `Actor.avatar_image` and `User.avatar_image`: the picture's digest, absent when none. `User.id` is the user's actor
  id in the tenant.
- `GET /api/v1/actors/{id}/avatar` (`actor.avatar`): the PNG, `Cache-Control: private, no-cache`, a strong ETag of
  the digest, 304 on a matching `If-None-Match`. `{id}` is an actor id, a handle or `~` for the caller. Any signed-in
  member of the tenant may read it; an actor of another tenant is not found.
- `PUT /api/v1/actors/{id}/avatar` (`actor.avatar.set`): `name`, `content_type`, `data` (base64), answered with the
  actor. PNG, JPEG or WebP, at most 1 MiB and 4096 pixels a side; a name or type that disagrees with the bytes, or
  data after the image, is refused as invalid. The stored picture is a 128 by 128 PNG.
- `DELETE /api/v1/actors/{id}/avatar` (`actor.avatar.remove`): 204.
- Changing one's own picture needs `task:read` and a token not pinned to a project; changing another actor's needs
  `user:admin`.

## Reading

Only the API client speaks HTTP. `TixTransport.bytesIfChanged` sends `If-None-Match` when it has an ETag and accepts
a 304 as "unchanged"; `TixApi.actorAvatarImage` is the one call that uses it, since the generated client sends no
conditional headers.

`AvatarRepository` (in `data/`) keeps, per connection, the last bytes and ETag of each actor's picture in memory. A
read with a cached ETag is conditional; a 304 answers with the kept bytes. The provider `actorAvatarImage(actorId,
digest)` is keyed by the digest, so a picture changed elsewhere (a new digest in a fresh `Actor`) is read again and
an unchanged one costs a 304 at most. The cache is memory only: pictures are small (a 128 pixel PNG, near 40 KiB)
and always behind a credential, so nothing is written to disk.

`ActorAvatar` (in `core/widgets/`) watches that provider and hands `TixAvatar` a `MemoryImage` when it has bytes.
With no digest it never reads. Loading, a failed read and an image that does not decode all draw the monogram.

## Drawing

`TixAvatar` gains `image`. The picture fills the circle (`BoxFit.cover`, clipped round) at the monogram's size and
sits over the monogram, so a slow or broken picture leaves the initials. A drawn picture is an image in the
semantics tree labelled with the actor's name, as the web's alt text; the monogram stays out of it, as before,
because a name is always beside it.

## Changing

`AvatarEditor` (in `core/widgets/`, used by the account and actor screens, which are in different features) shows
the current picture at 64 dp, a Choose picture button, a Take photo button where the device has a camera, and a
danger Remove picture button while one is set. Remove asks first. A refusal is a `TixNotice` above the buttons with
tix's message; success is a toast and the actor providers are invalidated so every avatar on screen redraws.

Picking uses `Attachments.pickImage`: `image_picker`'s gallery on Android and iOS, scaled to at most 1024 pixels a
side so a phone photo stays under tix's 1 MiB, and `file_selector` with an image filter on desktops. Both are
already dependencies. The name and type sent are the picked file's; the server checks them against the bytes.

## Who sees the controls

The account screen offers the section when the server has pictures and the credential is not a project-pinned
token. The actor screen offers it for the reader's own actor, and for any person or agent of the tenant when the
reader holds `user:admin`; never for the system actor. The server decides; a refusal is shown.

## Server version

`supportsAvatars(version)` is true from tix v0.75.0, the release that adds pictures, and for a version the app cannot read.
Drawing needs no gate: an older server never sends a digest.
