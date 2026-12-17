## ADDED Requirements

### Requirement: People on a task wear their pictures

The task's assignee, the assignee picker, comment bylines and the list of who reacted SHALL draw each actor's picture
when it carries `avatar_image`, and the monogram otherwise. Task rows and cards SHALL keep the monogram.

#### Scenario: Comment byline

- **WHEN** ada, who has a picture, commented on a task
- **THEN** her comment's byline draws her picture, labelled Ada

#### Scenario: Removed picture

- **WHEN** ada removes her picture and the task is opened again
- **THEN** her byline draws her monogram
