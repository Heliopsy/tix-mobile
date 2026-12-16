# Proposal

## Why

tix is gaining per-project permissions. A project can be restricted to tenant admins and the people and groups
granted a role on it, and a grant can raise or narrow what someone's tenant role lets them do in one project:
none, viewer, member, maintainer or manager. The same rules hold for people who sign in with a password and for
people who sign in through single sign-on, whose groups the identity provider names.

The app today decides what to offer from the tenant role alone. Against a tix with grants it would offer a viewer
of one project the edit controls the server then refuses, keep showing a project from its saved copies after
access to it was taken away, and give a project's manager no way to see or change who may use it.

## What Changes

- Each project's own role comes from the server: `your_role` on every project the server lists or shows. What a
  screen offers in a project follows that role. Against a server without it, the tenant role decides as before.
- The task detail screen, the project's task list, quick add, bulk actions, project settings and custom fields
  leave out what the role does not allow: editing, moving, claiming, commenting, attaching, deleting, importing and
  managing the project.
- A refused action says that the role in this project does not allow it. A project or task the server no longer
  shows (not found) says it is gone or no longer shared with you, with the way back, instead of a bare error.
- Access taken away does not linger: a project the server stops listing, or answers as not found, and its tasks
  are dropped from the saved copies, the offline selection and the open screens. A `project.access_changed` event
  reloads the project list, its tasks and the open task.
- A project's settings gain an **Access** section for its managers, opening the project access screen: whether
  the project is restricted, every grant (person or group, and its role), granting a role to a person or a group,
  changing a grant's role and removing a grant.

## Capabilities

- New: `project-permissions`.
- Modified: `project-admin` (read only follows the role in the project).

## Depends on

The tix release that ships per-project permissions (after v0.73.0). Until `tix.lock` pins it, the generated client
lacks `your_role` and the grant operations, so this change stays a draft; the last task pins it.
