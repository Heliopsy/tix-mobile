# Proposal

## Why

An instance takes its name when it is added, usually the server's host or the database file's name, and a
connection takes no label at all unless it came from 0.1. Neither could be changed afterwards, so a person with two
servers on similar hosts, or two sign-ins on one server, had no way to tell them apart by a name of their own.

## What Changes

- Each instance on the instances screen gets Rename. A sheet prefilled with the current name saves a new one,
  trimmed, between 1 and 80 characters. Two instances may share a name; they are told apart by id. Remote and local
  instances alike.
- Each connection gets Rename too, editing its label. An empty label is allowed and falls back to the handle or
  email, as a connection without a label reads today.
- Names are kept on the device only, in the saved instance list. Nothing is sent to the server.
- Everything that shows the name follows at once: the switcher, the page headings, the tray, the command palette's
  contexts and the home screen widgets.
- The command palette on the instances screen offers "Rename" for each instance.

## Impact

- Capabilities: `instances`.
- Code: `InstancesRepository.renameInstance` and `relabelConnection`, `SessionController.renameInstance` and
  `relabelConnection`, `Session.withInstance`, `features/instances`, l10n.
