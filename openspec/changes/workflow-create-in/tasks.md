# Tasks

## 1. Pin

- [x] 1.1 tix.lock at v0.78.0, `just openapi-sync gen`, doc anchors and engine notices regenerated
- [x] 1.2 `supportsActivityFilter` without the v0.77.0 development build case

## 2. Behaviour

- [x] 2.1 `canCreateIn` and `createStates` on workflows
- [x] 2.2 `quickWorkflow` provider; `TaskDetails.status`
- [x] 2.3 Add with details: Starts in field limited by `create_in`, initial by default, refusal under it
- [x] 2.4 Quick add marks a status the workflow does not start tasks in
- [x] 2.5 Quick add completes `status:` with the states the workflow starts tasks in

## 3. Strings and tests

- [x] 3.1 Strings in English, Bulgarian, German and French
- [x] 3.2 Model, form and quick add tests
- [x] 3.3 Completion tests for `status:`, with and without `create_in`
