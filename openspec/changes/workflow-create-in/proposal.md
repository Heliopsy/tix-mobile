# Proposal

## Why

tix v0.78.0 lets a workflow list `create_in`, the states a new task may start in. A create naming any other state
is refused with the allowed states and the move that gets there. The app pinned an unreleased tix build and its Add
with details form had no status at all, so a task could only start in the initial state, and quick add's
`status:` word gave no hint before the server refused it.

## What Changes

- tix.lock moves to the v0.78.0 release; the vendored OpenAPI document, the generated client, the doc anchors and
  the engine's licence notices follow it.
- Add with details gets a "Starts in" field offering the states the project's workflow starts new tasks in,
  defaulting to the initial state, which is left out of the request. Without `create_in` every state is offered.
  A refusal naming `status` shows under it.
- Quick add's preview marks a status chip the project's workflow does not start tasks in and names the states it
  does. The line is still sent as typed; a refusal shows the server's reason.
- Quick add completes `status:` with the states the line's project starts new tasks in.
- `supportsActivityFilter` drops the special case for development builds past v0.77.0, which only existed while
  tix.lock pinned one.
- Changing an existing task's status is unaffected.

## Impact

- Capabilities: `quick-add`.
- Code: `data/models/workflow.dart` (`canCreateIn`, `createStates`), `features/quick` (a `quickWorkflow` provider,
  the form's status field, the preview mark), `core/capability/server_features.dart`, l10n.
- API: `create_in` on `WorkflowDefinition` and `status` on `CreateTaskRequest`, both from tix v0.78.0.
