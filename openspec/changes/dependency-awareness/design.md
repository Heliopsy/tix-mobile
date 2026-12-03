# Design

## Still waiting

`StillWaiting` (in `data/models/dependency`) carries the moved task, the state it reached and the open
dependencies, and formats them as tix's `core.StillWaitsOn` does. The repository's `move` and `route` return it
from the answer; a bulk run reads it from each applied outcome. The message is a notice in the move's toast, never
a refusal: the move stands and Undo stays. The replayer collects them in `ReplayReport.stillWaiting`, and the sync
badge, which already keeps replay running, toasts them once per report.

Moves run from a home-screen widget or a notification action have no screen to speak on, so they say nothing.

## Gated transitions

`Transition.requiresDependenciesDone` comes from the generated model. `WorkflowRoute` is gated when any hop is.
`Task.blocked` is the server's own "waits on open work", so the move sheet shuts a gated route and the tick plan
locks with `TickLock.needsDependencies` only when it is set; otherwise the move is offered and the server decides.
A refusal is 422 `precondition_failed` and shows through `errorPrecondition`; replayed, it is an `invalidMove`
conflict whose reason is the server's text.

## Graph

`DependencyLayout.of` puts nodes in columns by `layer`, sorted, keeps the order the server sent within a column,
and drops edges to nodes that were not drawn. `TixDependencyGraph` lays out fixed-size nodes, paints bezier arrows
under them (accent where they touch the root), and sits in an `InteractiveViewer` that starts with the root in
view. Each node is one semantics node with its reference, title, status and whether it waits; the arrows are
excluded from semantics and the edges are listed in words below the canvas instead.
