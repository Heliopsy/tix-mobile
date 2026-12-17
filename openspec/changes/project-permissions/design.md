# Design

## Contract

tix adds, on every project a reader lists or shows:

- `restricted`: only tenant admins and the subjects of the project's grants see it.
- `your_role`: the reader's own role in the project, one of `none`, `viewer`, `member`, `maintainer`, `manager`,
  already narrowed by the scopes of the token it reads with.

and, for a project's managers (`project:write` in that project), the project's access: whether it is restricted
and its grants. A grant names its subject (a handle, or `group:NAME`), the actor or group behind it, its role,
who last set it and when. A grant is set by subject (setting it again changes its role), removed by subject, and
the restriction is switched on its own. Each change emits `project.access_changed`.

A project the reader may not see answers as not found, never forbidden, so nobody learns it exists. A project the
reader sees but whose role lacks a scope answers forbidden.

| Operation | Route |
| --- | --- |
| `project.access` | `GET /api/v1/projects/{ref}/access` |
| `project.grant` | `PUT /api/v1/projects/{ref}/grants` with `{subject, role}` |
| `project.ungrant` | `DELETE /api/v1/projects/{ref}/grants/{subject}` |
| `project.restrict` | `PUT /api/v1/projects/{ref}/restriction` with `{restricted}` |

Roles travel as plain strings, so the app parses them into its own `ProjectRole` and reads an unknown one as no
role sent. Deleting a project stays with the tenant-wide `project:write`: tix refuses it to a manager grant.

The operation names and paths are tix's (`api/tix-openapi.yaml` at the pinned commit); the client is generated
from them like every other operation.

## Roles and what they allow

`ProjectRole` mirrors tix's `core.ProjectRole`, each role holding everything the one before it holds:

| Role | Adds |
| --- | --- |
| viewer | read the project, its tasks, its workflow and its events |
| member | create, edit, move and claim tasks, comment, attach, export |
| maintainer | delete tasks, import |
| manager | change the project and its fields, manage access, force-release claims, approve |

`ProjectRights` is the app's value for one project: built from `your_role` when the server sends it, and from the
tenant `Access` (role and token scopes) when it does not, so a server without grants behaves as before. A screen
asks the rights of the project it shows through `projectRightsProvider(key)`, which reads the project the app
already holds (the list, else `project.show`), and never computes a role of its own beyond that table. While
neither the project nor the tenant access can be read, as offline, everything is offered and the server decides,
as before this change. A task list row reads the rights from the projects the list already holds.

The table is a mirror, like `Access.roleScopes`. It only decides what is offered: every write still goes to the
server, which decides, and a refusal is shown as one.

## Leaving things out

What a role does not allow is left out, not disabled, as the app already does for tenant scopes: a viewer's task
detail has no editors, no composer and no delete, and the property rows read as text. A disabled control would
need an explanation per control; a left-out one needs one line. A project the reader may only view says so once,
under its header ("You can view this project. Ask a manager of it to change your role.").

## Refusals

- `forbidden` on a write in a project: the toast says the role in this project does not allow it.
- `not_found` reading a project, its tasks or one of its tasks: the error state says the project or task is gone
  or no longer shared with the reader, with Back and Go to projects. Retry stays, since a grant may come back.

`errorForbidden` stops naming a token, because a session is refused the same way.

## Access taken away

Three paths, each dropping what was saved:

1. The project list, read in full (no next cursor, or the offline sync's `allProjects`), no longer names a
   project the saved copy named.
2. Reading the project, its first page of tasks or one of its tasks answers not found.
3. `project.access_changed` arrives: the list, the project's tasks and the open task reload, which lands in 1 or
   2 when access went.

Dropping a project removes its saved copies (`project/KEY`, `project/KEY/fields`, `tasks/KEY`, every
`task/KEY-N` with its comments and tree), takes it out of the saved project lists and starred projects, and out
of the offline selection. Saved views and task listings are dropped whole, because they mix projects and are cheap
to read again.
Writes still waiting in the outbox stay: they are the person's work, and replay shows them as refused.

`CacheStore` gains `removeWhere`, keeping the sync entries like `clearScope` does.

## Managing access

The project access screen is a `TixPage` reached from an **Access** section in project settings, shown when the
reader's role in the project is manager (so only against a server with grants). It has:

- A **Restricted** switch with an `InfoTip`: on, only tenant admins and the grants below see the project.
- The grants, people first then groups, each a row with the subject, its role and a role picker.
- The one primary action, **Grant access**, opening a sheet: a person from the directory or a group name typed
  as it is in the identity provider, and a role. Granting `none` keeps the project from that subject.
- Remove on each row, `TixButton.danger` then `confirmDestructive`.

Changing a grant on oneself is allowed; the server decides whether the reader keeps access, and the screen then
reads the project again, which may end in the not-found state.

The screen fits the design rules: one primary action, sections, no expanders, destructive actions confirmed.

## Not done here

- No per-project view of what a role allows beyond the table in the grant sheet.
- No group directory: tix lists no SSO groups, so a group is typed by name.
