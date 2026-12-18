## ADDED Requirements

### Requirement: A tenant's new icon shows without signing in again

When the app comes back to the foreground with a session, it SHALL read `whoami` again, at most once every ten
minutes, and keep the tenant's name and icon it returns with the connection.

#### Scenario: Icon changed on the web

- **WHEN** a tenant admin changes the tenant's icon on the web and the person returns to the app ten minutes after
  it last read `whoami`
- **THEN** the switcher shows the new icon

#### Scenario: Quick focus changes

- **WHEN** the desktop window regains focus twice within ten minutes
- **THEN** `whoami` is read at most once
