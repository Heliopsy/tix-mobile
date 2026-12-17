## MODIFIED Requirements

### Requirement: Single sign-on is offered when the server allows it

Once the server address is known, the sign-in step SHALL read `GET /api/v1/auth/sso/options` and show one "Sign in with" button per provider, named by its `display_name`, only when the answer has `app_sign_in` true and the platform can hand the redirect back, now or after registering a handler on first use. A missing `app_sign_in`, or a server without the route, SHALL show no buttons.

#### Scenario: A server that allows app sign-in

- **WHEN** the options answer `app_sign_in: true` with providers `Acme` and `GitHub`
- **THEN** the sign-in step shows "Sign in with Acme" and "Sign in with GitHub"

#### Scenario: An older server

- **WHEN** the options answer has no `app_sign_in` field, or the route is missing
- **THEN** no provider button is shown and the password form works as before

#### Scenario: Linux without a scheme handler

- **WHEN** the app runs on Linux outside a Flatpak, `xdg-mime query default x-scheme-handler/red.tix.mobile` names no application, and the options answer `app_sign_in: true`
- **THEN** the provider buttons are shown

## ADDED Requirements

### Requirement: Linux registers its sign-in handler on first use

On Linux outside a Flatpak, a provider sign-in SHALL first check `xdg-mime` for a `red.tix.mobile` handler. With none, it SHALL write a desktop entry for this executable under `$XDG_DATA_HOME/applications`, run `update-desktop-database` there when present, and make the entry the default with `xdg-mime`, before opening the browser.

#### Scenario: First provider sign-in from a tarball

- **WHEN** no handler is registered and a person signs in with a provider
- **THEN** the app writes its desktop entry, makes it the handler, opens the browser and finishes the sign-in

#### Scenario: A handler is already registered

- **WHEN** `xdg-mime` names a handler for `red.tix.mobile`
- **THEN** the browser opens and nothing is written or changed

#### Scenario: A Flatpak

- **WHEN** the app runs in a Flatpak
- **THEN** the browser opens and `xdg-mime` is not run

### Requirement: Linux never overwrites a handler or writes outside home

The Linux registration SHALL NOT change a handler `xdg-mime` already names, SHALL keep an entry of its name that already declares the scheme and passes `%u`, and SHALL NOT write outside the home directory: an `XDG_DATA_HOME` outside `$HOME` SHALL be ignored for `~/.local/share`.

#### Scenario: An entry from an older install

- **WHEN** `red.tix.tix_mobile.desktop` in the user's applications directory declares only `x-scheme-handler/tix` and no `%u`, and no handler is registered
- **THEN** the entry is rewritten to declare both schemes and pass `%u`, then made the handler

#### Scenario: XDG_DATA_HOME points at a system directory

- **WHEN** `XDG_DATA_HOME` is `/usr/share` and no handler is registered
- **THEN** the entry is written under `~/.local/share/applications`

### Requirement: A failed Linux registration explains the way on

When the Linux registration fails, such as `xdg-mime` missing or the home directory read-only, the sign-in SHALL stop before the browser opens and the screen SHALL say that sign-in links cannot reach the app, naming the fallbacks: install the package or Flatpak, or pair with a QR code or link from Settings > Mobile app in tix on the web.

#### Scenario: No xdg-mime

- **WHEN** a person signs in with a provider and `xdg-mime` cannot be run
- **THEN** no browser opens and the screen shows the explanation with the fallbacks
