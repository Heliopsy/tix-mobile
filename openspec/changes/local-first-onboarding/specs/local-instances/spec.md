## ADDED Requirements

### Requirement: A plain first run starts on this device

When no instance is saved and the screen was opened without an invite, an email, an address, a connection to replace or an instance to add to, the add-instance screen SHALL select "This device" if local databases are offered. Otherwise it SHALL select "Server".

#### Scenario: Fresh install with the engine

- **WHEN** a person opens the app for the first time in a build with the engine
- **THEN** "This device" is selected

#### Scenario: Opened from a link

- **WHEN** the screen opens with an invite, a sign-in email or a server address
- **THEN** "Server" is selected

#### Scenario: No engine

- **WHEN** the screen opens on a first run in a build without the engine
- **THEN** "Server" is selected and the local choice says why it is off

#### Scenario: Another instance

- **WHEN** an instance is already saved and the person adds another
- **THEN** "Server" is selected

### Requirement: The local form starts filled in

A new local instance SHALL start with the instance name "Local" in the app's language and the database file name `tix`. These SHALL be ordinary editable values, checked like typed ones. Selecting "Server" SHALL clear the instance name only while it still holds the prefilled value.

#### Scenario: Defaults only

- **WHEN** a person on a phone taps create without changing a field
- **THEN** `tix.db` is created in the documents folder and the instance is named "Local"

#### Scenario: Typed values stay

- **WHEN** a person names the instance "Notes" and switches to "Server" and back
- **THEN** the name is still "Notes"

### Requirement: The new tenant form starts filled in

When the tenants of a local database are listed, an empty new tenant key SHALL be filled with `local` and an empty name with "Local" in the app's language, unless the database already has a tenant with the key `local`. A value the person typed SHALL NOT be replaced.

#### Scenario: Create with the defaults

- **WHEN** a person on a first run creates a database and taps create tenant without typing
- **THEN** the tenant `local` named "Local" is created and becomes the active context

#### Scenario: Key taken

- **WHEN** the database already has a tenant with the key `local`
- **THEN** the new tenant fields start empty
