# Design

## One expression, parsed only for display

The server reads the filter. The app keeps the expression as the reader built it and sends it whole as
`filter`. To draw pills it splits the expression into terms with tix's tokenizer rules (spaces, double quotes,
a leading `-`, the first `:`), but it never decides what a term means: a term tix cannot read comes back as a
400 or 404 and is shown as tix words it. To mark the term at fault the app asks tix once per term with
`limit=1`, as the web does, and only after the whole expression was refused.

A preset is on only when its exact term is in the expression, so a preset and a typed term are the same thing.
Today and This week write `since:` with the RFC 3339 instant of local midnight in the reader's zone; picking one
time preset replaces any `since:` and `until:` already there.

## Vocabulary from the server

Kinds, actions, channels, surfaces, tokens and actors come from `GET /audit/facets`. Kind, channel and surface
names the app already has in every locale are used where it has them, and tix's label otherwise. The fixed
lists and the action wording table stay only behind the older-server screen.

## Folding runs

`foldRuns` ports `Page.SameRun`: same actor, and either the same task (from `task_id` or `display.task`), or no
task and the same action on the same kind. A run never crosses a day heading. A run of one is an ordinary row.
The run's sentence is worded by the app from localized phrases, following `RunSentence`; a single entry uses
tix's `display.summary`.

## Server version

`supportsActivityFilter` is true from v0.78.0, and for a development build past v0.77.0 (`v0.77.0-N-g…`), which
is what tix.lock pins until v0.78.0 is cut. Below that the previous screen is drawn unchanged.

## Trade-offs

- tix words `display.summary`, facet labels and action labels in English only; the app shows them as sent.
- The new pill and option components live in `core/design` with gallery entries; their goldens follow once they
  can be drawn on a Linux runner.
