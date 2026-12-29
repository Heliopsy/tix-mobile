## ADDED Requirements

### Requirement: Runs come from the server

Against tix v0.79.0 or later, Activity SHALL ask for `fold=true` on every page and SHALL draw adjacent entries
sharing `display.run.first_seq` as one row, worded with the run's summary and counted with the run's count. An
entry without a run SHALL stand alone. A run SHALL never cross a day heading.

#### Scenario: A run of comments and updates

- **WHEN** tix marks entries 4 and 5 as one run summarised "ana commented on INFRA-5 and updated it"
- **THEN** Activity shows one row with that sentence that expands to both entries

#### Scenario: A v0.78 server

- **WHEN** the server reports v0.78.0
- **THEN** the feed is not asked to fold and every entry is its own row

### Requirement: Facet labels in the reader's language

Against tix v0.79.0 or later, Activity SHALL name kinds, channels and surfaces with the labels `audit/facets`
returns, and SHALL fall back to the app's own words when a label is missing or empty. Against older servers the
app's own words SHALL win.

#### Scenario: Bulgarian labels from the server

- **WHEN** the server reports v0.79.0 and its facets label the kind `task` "Задачи"
- **THEN** the kind reads "Задачи"
