# Design

## Where the workflow comes from

Quick add already lists the projects a person may add to, each with its `workflow_id`. `quickWorkflow(project)`
reads that workflow through the task detail repository's cache, so the quick feature does not import the tasks
feature. While it loads, or when it cannot be read, the form shows no status field and sends none, and quick add
marks nothing: the server still decides.

## The rule mirrors tix

`WorkflowRules.canCreateIn` is tix's `CanCreateIn`: a defined state, and one `create_in` names when it lists any.
`createStates` keeps the workflow's order, as tix's `CreateStates` does.

## The initial state is not sent

Picking the initial state leaves `status` out of the request, so the server's default applies and requests from a
form left alone stay as they were.

## Quick add is not parsed here

The app never parses quick-add syntax. The preview already reports the status the server read from the line; the
app only compares that answer with the workflow, as tix's web preview marks a refused chip.
