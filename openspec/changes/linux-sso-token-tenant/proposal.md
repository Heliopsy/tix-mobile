# Proposal

## Why

Two connect problems reported on a Linux desktop running 0.27.0, against a tix whose tenants sign in only through
an identity provider.

- The provider buttons never showed. On Linux the app offered single sign-on only when `xdg-mime` already named a
  handler for `red.tix.mobile:`, which a Flatpak or a distribution package sets up and a binary or tarball run does
  not. The buttons disappeared without a word, and with passwords off the only way left was a token.
- Adding a token for a second tenant on the same server looked impossible: the token form says nothing about
  tenants and has nothing to pick. The token path already asks `whoami` with no `X-Tix-Tenant` header, so tix
  answers in the token's own tenant, but two gaps could still fold a second tenant into the first connection: a
  connection whose tenant the app could not learn matched any other with an unknown tenant, and a token pasted to
  replace a connection took that connection over whatever tenant the token was in.

## What Changes

- On Linux the provider buttons show whether or not a handler is registered. The first provider sign-in without
  one registers a per-user handler, as Windows already does with `reg`: a desktop entry under
  `$XDG_DATA_HOME/applications` that runs this executable, then `xdg-mime default`. A handler already registered
  is never replaced, an entry of the same name is kept when it already passes the link, and nothing is written
  outside the home directory.
- When that registration fails, the sign-in stops before the browser opens and the screen says why, naming the
  fallbacks: install the package or the Flatpak, or pair with a QR code or link from tix on the web.
- A token always lands in its own tenant. A connection is replaced only by one in the same known tenant, and a
  token from another tenant pasted while replacing a connection is saved as a new connection beside it.
- The token form says that a token opens the tenant it was made in, and how to add another tenant.

No tenant field is added to the sign-in step. A provider sign-in runs in the system browser, which cannot carry
`X-Tix-Tenant`, and tix refuses tenant parameters on its web routes, so the field could steer only the password
form. A person who belongs to several tenants already picks one after signing in, and a pairing link carries its
tenant.

## Capabilities

### Modified Capabilities

- `sign-in`: provider sign-in on Linux without a registered handler.
- `instances`: when saving a connection replaces another.
- `server-connection`: a token's tenant comes from the token.

## Impact

- `lib/src/core/platform/sso_browser.dart`: Linux handler registration, `supported()` true on Linux.
- `lib/src/core/session/session.dart`, `lib/src/data/repositories/instances_repository.dart`: tenant-aware
  replacing.
- `lib/src/features/connect/presentation/connect_screen.dart`: the token form's tenant note.
- A new error kind and strings in en, bg, de and fr.
