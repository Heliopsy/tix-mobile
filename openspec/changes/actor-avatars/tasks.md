# Tasks

## 1. Spec

- [x] 1.1 Proposal, design and delta specs; `just spec` passes

## 2. Component

- [ ] 2.1 `TixAvatar.image`: picture over the monogram, fallback on decode failure, semantics label
- [ ] 2.2 Gallery Avatars block and its golden (light, dark)

## 3. Data

- [ ] 3.1 `TixTransport.bytesIfChanged` and `TixApi.actorAvatarImage` with `If-None-Match` and 304
- [ ] 3.2 `AvatarRepository`: per connection memory cache keyed by actor with ETag; set and remove
- [ ] 3.3 `actorAvatarImage` provider keyed by digest; `supportsAvatars` from the server version
- [ ] 3.4 `Attachments.pickImage`: gallery scaled to 1024 on phones, image filter on desktops

## 4. Screens

- [ ] 4.1 `ActorAvatar` widget; pictures on account, user list, actor screen, assignee, picker, comments, reactors, live events
- [ ] 4.2 `AvatarEditor`: choose, take photo, remove with confirmation, refusal shown
- [ ] 4.3 Picture section on the account screen and, for self or `user:admin`, on the actor screen
- [ ] 4.4 Strings in en, bg, de, fr
- [ ] 4.5 Design doc and README feature list

## 5. Contract

- [ ] 5.1 Pin the tix release with `actor-avatars`, sync the spec, generate, bind `actor.avatar`, `actor.avatar.set`, `actor.avatar.remove`
- [ ] 5.2 Fake server serves, takes and removes pictures

## 6. Tests

- [ ] 6.1 Transport and repository: token sent, ETag kept, 304 reuses bytes, error envelope mapped
- [ ] 6.2 Component: picture drawn, monogram on absent, failed and broken picture, semantics label, golden
- [ ] 6.3 Account: upload happy path, refusal shown, remove, cancel, older server, compact and expanded widths
- [ ] 6.4 Actor screen: admin sees controls for an agent, member does not
- [ ] 6.5 Each guard watched failing
