# Design

## Linux handler on demand

`SsoBrowser.supported()` keeps one meaning: the platform can hand a provider sign-in back to the app, now or after
registering a handler on first use. On Linux that is always true, so `signInOptions` keeps its single check and the
buttons show. `authenticate` on Linux calls `ensureLinuxHandler()` before opening the browser:

1. A Flatpak exports its handler; nothing to do.
2. `xdg-mime query default x-scheme-handler/red.tix.mobile` naming any entry means a handler is registered. It is
   left alone, even when it names another installation of the app.
3. Otherwise `red.tix.tix_mobile.desktop` is written to `$XDG_DATA_HOME/applications` (`~/.local/share` when unset,
   relative, or outside `$HOME`), unless an entry of that name there already declares `red.tix.mobile` and passes
   `%u`. It mirrors the packaged entry's name, icon and both schemes, and runs the resolved `/proc/self/exe` with
   `%u`. An entry the README installer wrote from an older release declares only `tix` and has no `%u`; making that
   the default would launch the app without the link, so it is rewritten.
4. `update-desktop-database` runs on that directory when installed; its absence or failure is not an error.
5. `xdg-mime default red.tix.tix_mobile.desktop x-scheme-handler/red.tix.mobile` makes it the handler.

A write that fails, a missing home, or an `xdg-mime` that is missing or refuses throws
`TixErrorKind.ssoNoHandler`, whose message names the fallbacks. The browser is never opened then. The file system,
the executable path and the processes are injectable, so tests touch neither the real `xdg-mime` nor the home
directory.

The entry keeps the packaged id, so a later package install shadows or replaces it rather than adding a second
"tix" to the menu, and the redirect reaches the running app through GApplication's single instance either way.

## A token's tenant

The token path builds its clients without a tenant, and tix resolves a request with no `X-Tix-Tenant` header to the
credential's own tenant. That stays, now pinned by a test. Saving replaces an existing connection only when both
name the same tenant; an unknown tenant on either side never matches, so a tix that does not name a token's tenant
cannot fold two tenants into one connection. `connect(replacing:)` keeps the old connection only when the token is
in its tenant, or either tenant is unknown, and saves a new connection otherwise.

## No tenant field on the sign-in step

Considered and left out, see the proposal. The memberships picker after sign-in and the tenant in pairing links
already cover choosing a tenant on a shared host.
