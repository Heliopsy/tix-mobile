# task-detail

## MODIFIED Requirements

### Requirement: Subtasks, parent and dependencies are linked

The task view SHALL list the task's direct subtasks and the tasks it waits for, each opening its own task, link
the parent and the task it was copied from, add a subtask with `POST /tasks` and `parent_ref`, add a dependency by
reference and remove one. Dependencies SHALL come from `GET /tasks/{ref}/deps` alone, each shown with its
reference, title, status and whether it is open or finished, without reading each dependency's task.

#### Scenario: Adding a dependency

- **WHEN** a person adds infra-2 as a dependency
- **THEN** the app sends `POST /tasks/{ref}/deps` and lists infra-2 with its title and status

#### Scenario: A finished dependency

- **WHEN** a task waits on infra-3, which is done
- **THEN** its row shows infra-3, its title struck through, its status and Finished, and no request reads infra-3

## ADDED Requirements

### Requirement: The dependency graph is drawn natively

Beside the dependencies' Add, Graph SHALL open the graph from `GET /tasks/{ref}/deps/graph`: what the task waits on
to its left, the task highlighted, what waits on it to its right. Nodes SHALL show reference, title and status in
the token colours, light and dark, and open their task when tapped. The canvas SHALL pan and zoom. The edges SHALL
also be listed in words. When the server says the graph was truncated the screen SHALL say so.

#### Scenario: Upstream and downstream

- **WHEN** infra-1 waits on infra-2 and infra-3 waits on infra-1, and a person opens infra-1's graph
- **THEN** infra-2 is drawn left of infra-1 and infra-3 right of it, and the list reads "infra-1 waits on infra-2"

#### Scenario: Truncated

- **WHEN** the server answers with `truncated: true`
- **THEN** the screen says only the nearest tasks are shown

### Requirement: A finishing move says what still waits

After a move to a finishing state whose answer carries `open_dependencies`, the app SHALL say "{ref} is {status}
but still waits on {ref} ({status})" without undoing or blocking the move.

#### Scenario: Done while waiting

- **WHEN** a person moves infra-1 to done while it waits on infra-2 in todo
- **THEN** the toast reads "infra-1 is done but still waits on infra-2 (todo)" and infra-1 shows done

### Requirement: A gated move is shut while the task waits

A route through a transition with `requires_dependencies_done` SHALL be shown shut, saying it waits on open
dependencies, while the task is blocked by open dependencies. When the server refuses such a move anyway the
app SHALL show its reason.

#### Scenario: Refused by the server

- **WHEN** a move to done is refused with "cannot move infra-1 to \"done\": it still waits on infra-2 (todo)"
- **THEN** the app shows that text and the task keeps its state
