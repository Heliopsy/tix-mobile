## ADDED Requirements

### Requirement: The role in a project comes from the server

What the app offers in a project SHALL follow the project's `your_role` as the server sends it. When the server
sends no `your_role`, the tenant role and the token's scopes SHALL decide, as before. The app SHALL NOT work out
a role from grants itself, and SHALL still send every write to the server.

#### Scenario: Viewer of one project

- **WHEN** a tenant member opens project infra whose `your_role` is `viewer`
- **THEN** infra's screens offer reading only

#### Scenario: Older server

- **WHEN** the server sends no `your_role` and the reader is a tenant member
- **THEN** the project offers what a member may do

### Requirement: Task actions follow the role

The task detail screen, its menu and its commands SHALL leave out editing, moving, claiming and the checklist
without `member`, commenting and attaching without `member`, deleting without `maintainer`, and force-releasing a
claim without `manager`. Starring, snoozing, copying the reference and sharing SHALL stay, since they are the
reader's own.

#### Scenario: Viewer opens a task

- **WHEN** a viewer of infra opens infra-1
- **THEN** no editor, comment composer, attach, move or delete control is shown, and star and snooze are

#### Scenario: Member cannot delete

- **WHEN** a member of infra opens the menu of infra-1
- **THEN** it offers rename and move and no delete

#### Scenario: Maintainer deletes

- **WHEN** a maintainer of infra opens the menu of infra-1
- **THEN** it offers delete

### Requirement: Project lists follow the role

A project's task list SHALL offer creating tasks only with `member`, and bulk actions only for what the role
allows. Quick add SHALL offer only projects where the reader holds `member`. A read-only project SHALL say once,
under its header, that the reader can view it and who to ask.

#### Scenario: Read-only project

- **WHEN** a viewer opens infra's tasks
- **THEN** there is no New task action and a line says the project is view only

#### Scenario: Quick add

- **WHEN** a person who views infra and is a member of web opens quick add
- **THEN** the project picker offers web and not infra

### Requirement: Refusals name the project

A `forbidden` answer to a write SHALL be shown as the role in this project not allowing it. A `not_found` answer
to reading a project, its tasks or one of its tasks SHALL show an error state saying it is gone or no longer
shared with the reader, with a way back and Retry.

#### Scenario: Refused edit

- **WHEN** the server answers forbidden to a change of infra-1's priority
- **THEN** the toast says the role in this project does not allow it

#### Scenario: Project no longer shared

- **WHEN** opening infra answers not found
- **THEN** the screen says infra is gone or no longer shared with you, with a way back

### Requirement: Access taken away does not linger

A project the full project list stops naming, or that answers not found, SHALL be dropped from the saved copies
with its tasks, from the saved project lists and stars, and from the offline selection. Writes waiting in the
outbox SHALL be kept. A screen SHALL NOT draw a dropped project from a saved copy afterwards.

#### Scenario: Revoked between launches

- **WHEN** infra was saved offline and the next full project list does not name it
- **THEN** infra and its tasks are gone from the lists, the cache and the offline selection

#### Scenario: Revoked while open

- **WHEN** infra-1 is open and reading it again answers not found
- **THEN** the screen shows the no-longer-shared state and reopening infra-1 draws no saved copy

#### Scenario: Unsent work

- **WHEN** a comment on infra-1 waits in the outbox and infra is dropped
- **THEN** the comment stays in the outbox

### Requirement: Access changes reload what they touch

A `project.access_changed` event SHALL reload the project list, the project's settings, its tasks and the open
task, so a change made elsewhere shows without a manual refresh.

#### Scenario: Role lowered elsewhere

- **WHEN** a manager lowers the reader to viewer on infra while infra's tasks are open
- **THEN** the event reloads infra and the New task action goes away

### Requirement: Managers manage who may use a project

A project's settings SHALL carry an Access section only when the reader's role in it is `manager` and the server
reports tix v0.75.0 or later, opening the project access screen, whose help links to tix's
`tenancy.md#project-access`. It SHALL show whether the project is restricted, with a switch, and every grant with its
subject and role, people first and then groups.

#### Scenario: Manager

- **WHEN** a manager of infra opens its settings
- **THEN** an Access section leads to infra's access screen

#### Scenario: Member

- **WHEN** a member of infra opens its settings
- **THEN** there is no Access section

#### Scenario: Server older than v0.75.0

- **WHEN** a manager of infra opens its settings on a server reporting v0.74.0
- **THEN** there is no Access section

#### Scenario: Restrict

- **WHEN** the manager turns Restricted on
- **THEN** the app sends the restriction and the switch shows the server's answer

### Requirement: Grants are given, changed and removed

The access screen's primary action SHALL open a sheet to grant a role to a person picked from the directory or a
group typed by name, sent as `group:NAME`. Each grant's role SHALL be changeable in place. Removing a grant SHALL
be red and confirmed. A refusal SHALL keep the screen with the server's message.

#### Scenario: Grant a group

- **WHEN** the manager grants `member` to the group Ops
- **THEN** the app sends subject `group:Ops` with role `member` and the grant is listed

#### Scenario: Change a role

- **WHEN** the manager changes raj's role from member to viewer
- **THEN** the app sends raj with `viewer` and the row shows viewer

#### Scenario: Remove

- **WHEN** the manager removes raj's grant and confirms
- **THEN** the app removes it and the row goes away

#### Scenario: Access screen states

- **WHEN** the access screen loads, fails, or the project has no grants
- **THEN** it shows a skeleton, an error state with retry, or says nobody has a grant and offers Grant access
