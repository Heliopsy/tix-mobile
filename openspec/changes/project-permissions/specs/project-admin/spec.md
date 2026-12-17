## MODIFIED Requirements

### Requirement: Read only without write access

Without `project:write` in the project, which against a server with grants means a role below manager there, the
settings screen SHALL show the values without editing controls and say why. Import SHALL need `maintainer`.

#### Scenario: Member

- **WHEN** a member opens a project's settings
- **THEN** no save, archive or delete control is shown

#### Scenario: Tenant member who manages one project

- **WHEN** a tenant member whose role in infra is `manager` opens infra's settings
- **THEN** save and archive are shown, and delete is not

## ADDED Requirements

### Requirement: Deleting a project takes the tenant-wide right

The delete control SHALL be shown only to a reader whose tenant access holds `project:write`, whatever their role in
the project, because tix refuses a project delete to a manager grant.

#### Scenario: Manager grant

- **WHEN** a tenant member whose role in infra is `manager` opens infra's settings
- **THEN** no delete control is shown

#### Scenario: Tenant admin

- **WHEN** a tenant admin opens infra's settings
- **THEN** the delete control is shown
