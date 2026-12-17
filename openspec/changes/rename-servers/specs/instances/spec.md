## ADDED Requirements

### Requirement: An instance can be renamed

Each instance on the instances screen SHALL offer Rename, remote and local alike. Its sheet SHALL be prefilled with the current name, trim what is typed, refuse an empty name or one over 80 characters, and save the name on this device only. Two instances MAY share a name.

#### Scenario: Rename a server

- **WHEN** a person renames the instance "Work" to "Office"
- **THEN** the instances screen lists "Office" and nothing is sent to the server

#### Scenario: Empty name refused

- **WHEN** a person clears the name in the Rename sheet
- **THEN** Save is disabled and the sheet says a name is needed

#### Scenario: Duplicate name allowed

- **WHEN** a person renames a local instance to the name of a remote one
- **THEN** both instances are listed under that name

### Requirement: A connection's label can be edited

Each connection SHALL offer Rename, editing its label in a sheet prefilled with the current label. The label SHALL be trimmed and at most 80 characters. An empty label SHALL be saved, and the connection SHALL then read as its handle or email.

#### Scenario: Label a sign-in

- **WHEN** a person labels the sign-in of `ana@example.com` "Personal"
- **THEN** the connection reads "Personal"

#### Scenario: Clear a label

- **WHEN** a person clears the label "CI bot" of the token acting as `@ci`
- **THEN** the connection reads "@ci"

### Requirement: A new name shows everywhere at once

After a rename, the switcher, page headings, tray, command palette and home screen widgets SHALL show the new name without restarting the app or reconnecting. Renaming the active instance SHALL keep its session.

#### Scenario: Active server renamed

- **WHEN** a person renames the active instance
- **THEN** the switcher shows the new name and the session stays signed in

### Requirement: The command palette renames instances

On the instances screen the command palette SHALL offer Rename for each instance, opening the same sheet.

#### Scenario: Palette

- **WHEN** a person types "rename" in the palette on the instances screen
- **THEN** one Rename command per instance is listed
