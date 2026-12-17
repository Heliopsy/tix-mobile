# Design

- **Where the rules live.** `InstanceNames` in `data/models/instance.dart` holds the limit (80 characters,
  counted as Unicode code points) and the trim. The repository refuses an empty or too long instance name with an
  `ArgumentError`, so a caller that skips the sheet cannot store one. The sheet applies the same rules to disable
  Save and say why.
- **Duplicates.** Allowed. Instances and connections are keyed by id; secrets by connection id. Two servers both
  called "Work" are told apart by their address, which the card and the switcher show under the name.
- **Labels.** A label may be empty: `connectionTitle` already falls back to `@handle`, then email. A label longer
  than 80 characters is refused like a name.
- **Writes.** Both reload the store first, as `update` does, so a write from the widgets' headless run is not lost,
  then replace the one record. A missing id is a no-op that returns null.
- **Reactivity.** `SessionController` swaps the renamed instance or connection into the active session with
  `withInstance`/`withConnection` (no rebuild, no engine restart, no refetch), ticks `savedContextsEdited`, which
  `contextDirectory` watches, so the lists reread a rename that left the session alone, and touches `widgetsStale`
  so the home screen widgets are written again with the new name. The switcher, tray, desktop tray label and page
  subtitles already watch the session or the directory. The directory cannot be invalidated from the controller
  instead: it depends on the session, and Riverpod refuses that cycle.
- **Keyboard.** The instances screen registers one palette command per instance. No single-key binding: the only
  rename action in the keymap is the task title's, and its help text says so.
