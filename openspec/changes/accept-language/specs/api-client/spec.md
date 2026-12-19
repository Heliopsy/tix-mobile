## ADDED Requirements

### Requirement: Requests ask for the app's language

Every request SHALL carry `Accept-Language` naming the language the app shows: the one picked in Settings, else the
first system language the app speaks, else English. The language SHALL be read as each request goes out, so a
client built before the reader switched language asks for the new one.

#### Scenario: Language picked in Settings

- **WHEN** the reader has picked Bulgarian and the app reads Activity
- **THEN** the request carries `Accept-Language: bg`

#### Scenario: Switching language

- **WHEN** the reader switches from German to French
- **THEN** the next request from an existing client carries `Accept-Language: fr`

#### Scenario: Following the system

- **WHEN** no language is picked and the system prefers Spanish, then French
- **THEN** requests carry `Accept-Language: fr`
