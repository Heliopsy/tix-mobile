# Tasks

## 1. Spec

- [x] 1.1 `task-detail`, `task-views`, `workflow-admin` and `offline-sync` deltas

## 2. Data

- [x] 2.1 Dependencies from one call, with reference, title, status and open
- [x] 2.2 `StillWaiting` from move, route, bulk and replay answers
- [x] 2.3 `requires_dependencies_done` on transitions, drafts and routes
- [x] 2.4 `GET /tasks/{ref}/deps/graph` and its layout

## 3. Screens

- [x] 3.1 Dependency rows and the Graph action
- [x] 3.2 Graph screen and `TixDependencyGraph` with gallery entry and goldens
- [x] 3.3 Still-waiting notice on every move path with a screen
- [x] 3.4 Gated routes shut in the move sheet and the tick while the task waits
- [x] 3.5 Rules sheet switch for dependencies done first
