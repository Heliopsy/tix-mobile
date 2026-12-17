# Proposal

## Why

tix can now let people create their own account (`auth.signup`, off by default). The web sign-in screen links to
a sign-up page while the server offers it, but the app only signs in existing accounts, so someone told "just sign
up in the app" has to go to the browser first.

## What Changes

- The sign-in form offers Create an account only while the server's sign-in options carry `sign_up`. A server
  without it, a tix that predates it, or options that could not be read offer nothing.
- Create an account asks for the address, an optional handle and display name, and the password twice, and says
  which role new accounts get and, in domains mode, which address domains are accepted, as the server reports.
- The form posts `POST /api/v1/auth/signup`. A refusal naming a field (`email`, `password`, `handle`,
  `display_name`) is shown under that field; any other failure says the account could not be created, with the
  reason.
- tix does not sign anyone in on sign-up. Once it accepts, the app signs in with the address and password just
  typed through the normal sign-in, so second factor enrolment, tenant choice and secure storage work as they do
  for any sign-in. When that sign-in fails, the form goes back to sign-in with the address filled in and says the
  sign-up was sent but the sign-in did not work.
- `session.signup` is bound in the capability registry.
- Strings in en, bg, de and fr.

## Capabilities

### Modified Capabilities

- `sign-in`: creating an account where the server offers it.

## Impact

`lib/src/data/repositories/auth_repository.dart`, `lib/src/data/models/sso.dart`, the connect flow and screen,
`lib/src/core/errors`, `lib/src/core/l10n/l10n.dart`, the ARB files, the capability registry and the generated
client. `session.signup` shipped in tix v0.74.0; `tix.lock` pins v0.75.0. A server without sign-up never sends
`sign_up`, so the action stays hidden there without a version check.
