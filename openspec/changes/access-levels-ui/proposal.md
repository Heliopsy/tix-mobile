# Proposal

## Why

tix v0.80.0 adds task access levels and ceilings (flag `task-access-levels`), visibility modes for agents and tokens
(flag `agent-visibility`) and an access explanation (`GET /api/v1/access/explain`). `whoami` now carries `features`,
`ceilings` and `effective_visibility`, so a client can hide what a tenant has off without calling an admin route.
The app pinned v0.79.0 and showed none of it.

## What Changes

- tix.lock moves to the v0.80.0 release; the vendored OpenAPI document, the generated client, the doc anchors and
  the engine's licence notices follow it. The new operations are classified.
- Everything below is drawn only while `whoami` lists its flag. With both flags off the app looks as it did.
- Access levels: a level mark on task rows and cards above public, a level row on the task screen that a project
  manager edits with a picker capped at their ceiling in the project, a level choice in Add with details, and a
  `level:` filter term the filter field completes.
- The account screen says how high the credential reads and what visibility mode it is held to.
- Visibility modes: an agent's page shows its mode, and its owner or a tenant admin changes it; the token form
  offers a mode and the token list names a narrow one.
- Explain: "Who can see this?" on the task screen opens tix's explanation for reading or any task action, with the
  verdict, the refusal and its fix, and every factor. A `403` on a task change offers Why? into the same sheet.

## Impact

- Capabilities: `task-detail`, `quick-add`, `task-browsing`, `account`, `people-admin`.
- Code: `data/models/access_level.dart`, `Access` flag and ceiling helpers, `core/design/components/access.dart`,
  `features/tasks` (level row and picker, access sheet), `features/quick`, `features/account`, `features/people`,
  `features/tokens`, the filter language, l10n.
- API: `features`, `ceilings`, `effective_visibility` on `whoami`; `level` on tasks and `CreateTaskRequest`;
  `task.level`, `access.explain`, `agent.visibility`; `visibility` on tokens and `CreateTokenInput`.
