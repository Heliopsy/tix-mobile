# Proposal

## Why

A fresh install opened on "Server", so a person who only wanted to try tix on their phone first had to find the
"This device" choice, then fill in an instance name, a file name, a tenant key and a tenant name before seeing a
single task. Every one of those has an obvious answer on a first run.

## What Changes

- The first instance added on a plain first run, with no invite, sign-in link, address or connection to replace,
  starts on "This device" when this build offers local databases. Links, addresses and builds without the engine
  keep "Server". Once any instance is saved, adding another starts on "Server" as before.
- The local form starts with the instance name "Local" (localised) and the database file name `tix`.
- The new tenant form starts with the key `local` and the name "Local" (localised) when the database has no tenant
  with that key.
- Every prefilled value is an ordinary field value: editable, validated the same way, and never written over once
  the person has typed in it. Switching to "Server" clears the untouched local instance name.

## Impact

- Capabilities: `local-instances`.
- Code: `features/connect` (the default kind in the application layer, the prefills in the screen), l10n (one
  string added in English, Bulgarian, German and French), README.
