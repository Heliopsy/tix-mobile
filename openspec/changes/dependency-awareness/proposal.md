# Proposal

## Why

tix 0.70 and 0.71 made dependencies first class. `GET /tasks/{ref}/deps` now names each task waited on with its
reference, title, status and whether it is still open, so the app no longer has to read every dependency one by
one. A move to a finishing state answers with `open_dependencies` when the task still waits on open work. A
workflow transition can carry `requires_dependencies_done`, which refuses the move with 422 `precondition_failed`
while anything is open. `GET /tasks/{ref}/deps/graph` returns the graph around a task. The web shows all of it;
the app showed none.

## What Changes

- The task screen lists dependencies from the one call, each with reference, title, status pill and Open or
  Finished, and offers Graph beside Add.
- A Graph screen draws the task's dependency graph natively: upstream to the left, the task highlighted,
  downstream to the right, nodes tappable, status colours from the tokens, pan and zoom, the edges as a text list
  beneath, and a notice when the server cut the graph short.
- After any move to a finishing state that leaves open dependencies, the app says "infra-1 is done but still
  waits on infra-2 (todo)" without blocking: the task screen, a row's tick or swipe, the board, bulk moves and an
  offline move replayed later.
- A move refused by a dependency gate shows the server's reason, online and when replayed from the outbox.
- The workflow editor's transition rules gain "Dependencies done first", which round-trips. The move sheet and the
  tick know a gated route: while the task waits on open work it is shut and says why, as the web lanes do.

## Impact

- Capabilities: `task-detail`, `task-views`, `workflow-admin`, `offline-sync`.
- Code: `data/models/dependency` (new), `data/models/workflow`, `workflow_draft`, `task_detail`,
  `data/repositories/task_list_repository` and `task_detail_repository`, `data/offline/replayer`,
  `core/design/components/dependency_graph` (new, with gallery entry and goldens), `features/tasks` (detail
  sections, move sheet, tick, bulk bar, graph screen), `features/workflows` (rules sheet), `features/shell` (replay
  notice), router and screen help, l10n in every locale.
- No new package: the graph is a `CustomPaint` inside an `InteractiveViewer`.
