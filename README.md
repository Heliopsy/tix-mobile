<!-- markdownlint-disable MD013 -->
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/branding/logo-dark.svg">
    <img src="assets/branding/logo-light.svg" alt="tix mobile" width="300">
  </picture>
</p>

<p align="center">
  The <a href="https://github.com/heliopsy/tix">tix</a> client for Android, iOS, Linux, macOS and Windows.<br>
  Your tasks from a tix server, in one Flutter app.
</p>

<!-- Badge markup and link tables are naturally long; wrapping them helps nobody. -->
<table align="center">
  <tr>
    <th>CI</th>
    <th>Code</th>
    <th>Security</th>
  </tr>
  <tr>
    <td>
      <a href="https://github.com/heliopsy/tix-mobile/actions/workflows/ci.yaml"><img src="https://github.com/heliopsy/tix-mobile/actions/workflows/ci.yaml/badge.svg" alt="CI"></a><br>
      <a href="https://github.com/heliopsy/tix-mobile/actions/workflows/release.yaml"><img src="https://github.com/heliopsy/tix-mobile/actions/workflows/release.yaml/badge.svg" alt="Release"></a><br>
      <a href="https://github.com/heliopsy/tix-mobile/actions/workflows/codeql.yaml"><img src="https://github.com/heliopsy/tix-mobile/actions/workflows/codeql.yaml/badge.svg" alt="CodeQL"></a>
    </td>
    <td>
      <a href="https://github.com/heliopsy/tix-mobile/releases/latest"><img src="https://img.shields.io/github/v/release/heliopsy/tix-mobile?include_prereleases" alt="Latest Release"></a><br>
      <a href="https://codecov.io/gh/heliopsy/tix-mobile"><img src="https://codecov.io/gh/heliopsy/tix-mobile/branch/main/graph/badge.svg" alt="codecov"></a><br>
      <a href=".tool-versions"><img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white" alt="Flutter 3.50.1"></a><br>
      <a href=".tool-versions"><img src="https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white" alt="Dart 3.14.0"></a>
    </td>
    <td>
      <a href="https://scorecard.dev/viewer/?uri=github.com/heliopsy/tix-mobile"><img src="https://api.scorecard.dev/projects/github.com/heliopsy/tix-mobile/badge" alt="OpenSSF Scorecard"></a><br>
      <a href="SECURITY.md"><img src="https://img.shields.io/badge/security-policy-blue.svg" alt="Security Policy"></a><br>
      <a href="LICENSE"><img src="https://img.shields.io/badge/License-AGPL%20v3-blue.svg" alt="License: AGPL v3"></a><br>
      <a href="CLA.md"><img src="https://img.shields.io/badge/CLA-required-lightgrey.svg" alt="CLA"></a>
    </td>
  </tr>
</table>
<!-- markdownlint-enable MD013 -->

tix is task management for humans and AI agents: a server with a CLI, a terminal board, an HTTP API, a WebSocket
event stream and a web UI. tix-mobile is a native client for that server. It talks to the same `/api/v1` the CLI
uses when you point it at a server, so a task an agent claims from a terminal is the task you read on your phone a
second later.

> **Status: early, pre-release.** The first slice below is what is being built now. Nothing has been released yet,
> the app has not been run by anyone but its author, and it covers a small part of what the tix API offers.
> Expect rough edges and breaking changes until 1.0. [ROADMAP.md](ROADMAP.md) says what comes next.

## How it fits with tix

```text
tix serve ── /api/v1 (JSON, keyset paginated) ── tix-mobile
    │
    ├── tix CLI, tix TUI, web UI, tix mcp      the same service, other ways in
    └── agents claiming work with leases
```

tix-mobile keeps no data of its own beyond the servers you added and a few preferences. The server is the source of
truth, its rules apply unchanged, and the token you give the app limits what it can see and do, exactly as it would
for the CLI.

## Platforms

| Platform | Minimum | Release artifact | Token stored in |
| --- | --- | --- | --- |
| Android | 7.0, API 24 (Flutter's default `minSdk`) | APK per ABI, AAB | Android Keystore |
| iOS | 15.0 | None yet, build from source | Keychain |
| macOS | 12.0 | `.zip` | Keychain |
| Linux | x64 and arm64 desktop with GTK 3 | `.tar.gz` | libsecret (GNOME Keyring, KWallet) |
| Windows | Windows 10, x64 | `.zip` | DPAPI |

Every platform carries the embedded tix engine for local databases, which makes each artifact roughly 30 MB
larger than the client alone. iOS builds are not published until signing is set up. Store listings (Google Play,
App Store, F-Droid, Flathub) are on the [roadmap](ROADMAP.md), not available today.

## Features

- **Several tix servers**, each with one or more connections: an API token, or a sign-in with email and password
  (second factor included). A sign-in can follow you between your tenants on that server or stay pinned to one.
- **Single sign-on**: where the server allows it for apps, Sign in with your tenant's OIDC, GitHub or SAML
  provider in the system browser (ASWebAuthenticationSession on iOS and macOS, Custom Tabs on Android, your
  default browser on Linux and Windows), second factor included. A tenant that turned passwords off shows only
  its providers and the token option. Servers older than the app sign-in support show no provider buttons.
  A password your administrator asks you to replace, or a second factor your tenant requires, is set up right
  there, recovery codes included, without a detour through the browser.
- **Invite links**: paste one, or share it to tix, see what it admits you to, accept it, and the server and the
  sign-in are added for you.
- **Scan a QR code to connect**: tix shows one in its web, CLI, TUI and SSH interfaces, for you or a service account.
  The app reads it with the camera on Android and iOS, or takes the pasted link anywhere, shows the server and
  tenant, and connects only when you confirm. The phone's own camera app works too: it opens the code in tix, on the
  same confirmation. No address, token or password to type.
- **Create an account** where the server lets people sign up: the sign-in form offers it only then, says which role
  and address domains the server allows, shows each refusal under its field and signs you in once it is accepted.
- **Token rotation** for a token connection: one tap swaps its API token for a new one and keeps only the new value.
- **Names of your own** for saved instances and their connections, kept on this device; renamed from Instances
  or the command palette.
- **A switcher on every screen** showing Instance › Tenant, recent ones first, each tenant with its icon.
- **Connection details** behind the live status: why updates are live, polling or offline, the last error with
  what it may mean (a proxy timing out idle connections, one that drops WebSocket upgrades, a certificate), the
  recent history, Reconnect now and a redacted report to copy.
- **Local databases** on every platform: tix itself is built into the app and serves a `.db` file on this device,
  with no server anywhere. Android, iOS and macOS import a copy into the app and export it back through the share
  sheet or a save dialog. An advanced choice opens a database in place on every platform, for example in a folder
  Nextcloud, Syncthing or iCloud Drive syncs (Android needs "All files access" for it, and a Google Play build can
  leave that out). The engine runs only for the active local instance, stops after 10 minutes without a request
  (a setting) and starts again on the next one. It costs about 32 MB per Android ABI and 34 MB on desktop.
  A fresh install starts here, filled in: a database `tix.db`, an instance and a tenant both named Local (key
  `local`), so the defaults alone get you to your first task. Every value can be changed before you tap on, and an
  invite or a server address still starts on the server form.
- **Projects** visible to the active connection, each in its colour with its open task count, and a switcher in
  the project's title. Create one, change its name, key, description, colour, icon, workflow and lease bounds,
  archive it, or delete it with its tasks moved or deleted. Archived projects show behind a filter, badged.
  Star the ones you use most: they get their own section at the top and come first in the switcher, quick add and
  the Project widget's picker. A star is yours alone and follows you to tix's web and terminal views.
- **Project access**: a project's managers restrict it to its grants and give people or `group:NAME` a role in it
  (viewer, member, maintainer or manager), change it or take it away. Every screen follows your role in the
  project: a viewer reads and is told so, and a project no longer shared with you drops out of the lists, the
  saved copies and the offline selection.
- **Access levels and visibility** (tix v0.80.0 and later, where the tenant turns them on): a level mark on
  sensitive tasks, a level picker capped at your ceiling on the task screen and in Add with details, `level:` in
  filters, your ceiling and visibility mode on Account, agent and token visibility modes, and "Who can see this?",
  tix's explanation of every grant, ceiling and mode behind an answer, also one tap away from a refused change.
- **Manage**: every management area the credential can use, grouped, nothing offered that the server would refuse.
  Server status, bundles of workflows, fields, tags and webhooks out and in after a preview, and snapshot imports
  after a dry run.
- **Workflows**: states reordered by drag, categories, terminal and revert rules, "can move to" chips with comment
  and scope rules, the route from the initial state to each state, migrations for removed states.
- **Custom fields** per project, every type, with a default entered as its type.
- **Task detail** where every attribute the web edits is edited in place: title, Markdown description with the
  web's formatting toolbar (Ctrl+B, Ctrl+I, Ctrl+\`, lists that continue on Enter) and a checklist you tick,
  workflow moves, priority, assignee, due date, tags, custom fields and the repeat rule;
  the subtask tree with folding, dependencies, comments with `@` mentions, history and attached files; star,
  snooze, copy and delete with Undo. How long a claim on the task lasts, and which level decides it. Hand a task
  to a coding agent with the same copy-ready prompt and client commands the web gives. Share a task through the
  system share sheet, or copy its link, a Markdown link or its key and title. Each history row shows its entry raw
  and copies it as JSON. Keys on a keyboard, haptics on a phone, the properties beside the description on a wide
  screen.
- **Task lists** with pull to refresh and keyset pagination, so a long list loads a page at a time and stays stable
  while tasks are being added. Sort, group by status or project, swipe to complete or snooze, star in place, and
  pick many tasks for one bulk move, priority, tag, assignee, star, copy or delete with a single Undo. Move one
  task or many into another project, where each takes a new reference and the old one keeps leading to it.
  A line above the tasks says what they add up to, as the web does: how many to go and done, across how many
  projects, how many an agent holds and how many wait on other tasks, with a tap to the waiting ones.
- **Board and lanes**: a workflow's columns with drag and drop, or lanes by project, assignee, priority, tag or
  deadline, each lane's name narrowing the list to it. Each column and lane is starred, collapsed, moved or hidden
  the way tix keeps it for your account.
- **Filters and search** in tix's filter language, with suggestions for keys and values as you type (arrows, Enter,
  Tab and Escape on a keyboard), pickers for status, priority, assignee and tag, a removable chip per term, one-tap
  chips (mine, starred, snoozed, blocked, due windows, finished), and saved filters, your own and shared ones, also
  opened by name from `/tasks?filter=<name>`. A saved filter keeps its sort and view (list, board or lanes), and
  your own drag into order under Settings, Saved filters, or move up and down from their menu, shared with the web.
- **My work**: your open tasks under Overdue, Today, This week, Later and No date.
- **Keyboard**: every screen works without a mouse, with the same keys as tix web. `j` and `k` to move, Enter to
  open, `x` to pick, `/` to filter, `v` to switch the view, `d` to mark done, `e` to rename, `t` to move, `m` to
  comment, `g i` or Ctrl+1 and the like to change destination, Esc to go back, `?` for the full list. Default, Vim,
  Emacs and Off presets, picked in Settings, where shortcuts can also be turned off.
- **Quick add** in tix's one-line syntax: `Fix login !high #auth @raj due:fri +web ^web-3`, from any screen (Ctrl+N
  or Cmd+N), with a live preview of what the server makes of the line, completions for projects, tags and people,
  and "add another". The server parses the line, so the app understands exactly what the CLI and the browser
  understand.
- **Add with details**: a form with a field per attribute, as tix's web has it: title, description, project,
  priority, starting state, due date, assignee, tags, repeat rule, parent, dependencies and lease. The starting
  state offers only the states the project's workflow lets a new task start in. More details in quick add opens it
  with the typed line as the title; so does "Add with details" in the command palette.
- **Templates**: save a task as a template, edit or delete it, and create a task from one in one tap.
- **Share to tix** on Android: shared text and links open quick add as a draft. Launcher shortcuts for Quick add,
  Inbox and My work on Android and iOS.
- **Quick Settings tiles** on Android: Quick add opens the sheet over the app, and Inbox shows the unread count and
  opens the inbox.
- **Controls and Siri** on iOS 18: Quick add and Inbox (with the unread count) in Control Center, on the Lock
  Screen and on the Action Button, and "Add a task", "Open inbox" and "Open my work" as App Shortcuts for Siri,
  Spotlight and Shortcuts. See [docs/widgets.md](docs/widgets.md#controls-and-app-shortcuts-ios).
- **Add to home screen** on a project or a saved filter, on Android launchers that pin shortcuts. The shortcut
  opens it in the context it was made in.
- **Tray and menu bar** on Linux, Windows and macOS: Open tix, Quick add, Inbox with the unread count, Activity, the
  active context and Quit. Closing the window keeps tix running there (a setting, on wherever a tray shows), with the
  unread count in the tooltip and on the macOS Dock. Optional start at login, and Ctrl+Shift+Space (⌃⇧Space on a
  Mac) to open quick add from any app, where the desktop allows global shortcuts. A second launch or a `tix://`
  link brings the running window forward instead of starting another copy.
- **Updates** for the desktop downloads from GitHub: tix looks for a new release at start and every three hours,
  shows it in Settings, About and the tray, and sends one system notification per new version. On Linux and
  Windows it downloads the archive for your system from GitHub, checks it against the release's `SHA256SUMS` (and
  its signature, once the release key is pinned), and installs it when you pick Restart to update, or on quit if
  you turn that on. macOS, and any install in a folder it cannot write, get a link to the release page instead.
  An APK installed from GitHub notifies and links to the release page; the App Store build asks the App Store and
  opens it, and the Google Play build asks Play and updates in the app through Play. On phones the check also runs
  in the background while tix is closed, when the system lets it.
  Flatpak, Snap, F-Droid and TestFlight leave updates to their store. "Check for updates" in
  Settings turns the checks and the notifications off.
- **Command palette** (Ctrl+K or Cmd+K): every command, projects, recent tasks and any task by reference; `?` lists
  the shortcuts.
- **Inbox**: mentions, assignments, comments and status changes, grouped by day, with filters per kind, swipe to
  mark read, mark all read, an unread badge, a summary of what is overdue and due today, and live updates.
- **Notifications** for new inbox items while the app runs, per context and per kind, on every platform; the
  kinds the server sends you and your own Slack, Discord, ntfy or signed JSON channels, with their delivery log.
  Task content can be hidden per context, and an Android lock screen only ever shows "New in your inbox". On
  Android, Done, Snooze and an inline Reply act on the task from the notification without opening the app, offline
  too: they go through the outbox and are sent when the server is back. With content hidden there is no Reply, and
  Done and Snooze ask for an unlock first.
- **Home screen widgets**: My work (tick to complete), Inbox, Quick add and Project, natively on Android (Glance),
  iOS and macOS (WidgetKit), following the active context or pinned to one, with the inbox count on the iPhone lock
  screen. See [docs/widgets.md](docs/widgets.md).
- **ADB control** on Android: `adb shell dumpsys` prints the app's state (contexts, live status, outbox, engine),
  `tix://` links open any screen, and `am broadcast` commands switch context, add tasks, sync or change the theme,
  from the shell only. See [docs/adb.md](docs/adb.md).
- **People and access**: the tenant's users with their roles, invite links, role changes, disabling and deleting; API
  tokens issued with scopes and an expiry, shown once, listed with their last use, rotated with a grace window for
  the old value (retiring until it ends) and revoked; your account, tenants and history; the private calendar feed
  for Google, Apple or Outlook; profile pictures for people and agents, drawn beside their names, set from your
  account or, by an admin, from an agent's page. Each shows only when your role or token allows it.
- **Tasks in other apps**: your tix tasks as to-do lists in Apple Reminders, tasks.org or jtx Board through DAVx5,
  Thunderbird and Evolution, over tix's CalDAV server (tix 0.69.0 and later). Set up mints an app password for that
  app alone, with the lists it shows (Assigned to me, one per project, or both), and hands it over: a configuration
  profile on iOS and macOS, DAVx5's login filled in on Android, copyable details on Linux and Windows. The app
  keeps no copy; the screen lists the passwords with their last use and revokes them.
- **Import and export**: a project's tasks, or a filtered part of them, as CSV, JSON, NDJSON or Markdown with the
  columns you choose, a snapshot of the whole tenant, and an import in five steps, as on the web: a file or a
  pasted list in quick-add syntax, which field each column fills, what each status, priority and person becomes,
  a preview with the rows in error and a CSV report of them, then the result. Every step has a way back. A
  project's header opens it on that project.
- **Settings**, grouped by where each is kept and searchable: on this device the colour scheme (System, Light, Dark,
  OLED, Low contrast, or System with OLED when dark, the same choices as tix web), language, reduced motion, touch
  feedback, start screen and saved instances; with your account the profile, security, your API tokens, the
  calendar feed, the date format and time zone every screen follows, inbox kinds and channels, saved filters and the
  board arrangement; for administrators, the tenant's own settings.
- **About**: the app, engine and server versions, links to the site, source, roadmap and changelog, and a bug
  report with the versions filled in.
- **Help on every screen**: the (?) in a screen's header opens the section of tix's documentation about it, for the
  release your server runs.
- **Administration**: tenant settings with a live theme preview and the tenant's icon, how long sign-ins last and
  when idle ones end, Keep me signed in, artifact size and type limits, domains, the server's live connections, and
  for a global admin every tenant, its users and the global admins. Your own second factor (recovery codes shown once),
  SSH keys and active sessions (revoke any, this one included) under Settings, Security.
- **Integrations and upkeep** for tenant admins: webhook endpoints with a test event and their delivery log with
  Redeliver, external sync sources from Jira, OpenProject or a file (check, run, preview, history), retention and
  pruning, housekeeping, and the trash with restore and delete for good.
- **Activity**: the tenant's audit log as tix web shows it. One filter expression drawn as pills (tap to exclude),
  quick filters (Mine, People only, Today, This week), Add filter with people, projects, kinds, actions, channels and
  tokens, and a time control. Entries sit under day headings, back-to-back work folds into one counted row in
  tix's words (tix v0.79.0 and later), and a row's person, project, kind or channel narrows the feed. A task's
  History, a project and a person link to their own activity. Copy JSON gives the entry exactly as tix returned it.
  It has its own place in the navigation, after Projects and before Statistics, and the desktop tray opens it.
- **Live events** under Manage: the tenant's events as they happen, as `tix watch` shows them, newest first with the
  sequence number,
  how long ago, who (name, handle, and the channel and token it came through), a coloured type badge and what
  changed: states, field names, the start of a comment. Filter by project, type (`task.*`) and actor, pause with a
  count of what arrived, replay from a sequence number, open the task or project and come back, read the whole
  payload or copy the event as JSON.
- **Statistics**, as the web's: completed, created, median and slowest lead time over 7, 14, 30 or 90 days, for
  every project or one, completed per day, where the work is by state, who moved the most tasks and what has
  waited longest.
- **Actor pages**: a person's or agent's handle, name and id, the tasks assigned to them, their API tokens and SSH
  keys (with `token:admin`) and their last 20 audit entries (with `audit:read`). Names in comments, history,
  Activity, audit, the leaderboard and token lists, and every `@handle`, open them.
- **Server release**: the version the server runs, whether it is up to date, the upgrade command for each way tix
  is installed, the newest release's notes and the changelog the server carries.
- **Connect an agent**: the CLI, MCP (one tab per client), SSH, API and skill commands for the active server, with
  a token issued on the spot filled into every one and kept nowhere.
- **Adaptive layout**: a bottom navigation bar on phones, a navigation rail and a two-pane list and detail on tablets
  and desktops, in tix web's order: Inbox, My work, Tasks, Projects, Activity, Statistics, Manage,
  Settings.

API tokens and sign-in sessions are kept in the platform's secure storage and are never written to logs or
preferences. Passwords are not stored at all, and a provider sign-in never runs inside the app: the browser hands
back a one-time code that only this attempt's PKCE verifier can redeem. How long a sign-in session lasts is the
server's call: 12 hours by default on tix, or 30 days with **Stay signed in**, which the sign-in form turns on by
default where the server offers it. When the server ends a session or refuses a saved API token, the app stops
syncing that account, says so in a notification and opens Sign in again with the instance and email filled in, or a
form to paste a new token. A refused token is kept, never deleted behind your back, and the data already on the
device stays. The home screen widgets notice it too, stop refreshing that account and ask you to sign in again.

## Screenshots

There are none yet. They arrive with the first release, taken from a real build against a demonstration server, and
live in `screenshots/` ([conventions](docs/development.md#screenshots)).

## Install

[tix.red/en/apps](https://tix.red/en/apps/) has every download with install steps, Obtainium for Android included,
and [the app section of tix's docs](https://tix.red/en/docs/#app) covers tokens, local databases and troubleshooting.

### From a release

Every release attaches Android APKs (one per ABI: take `arm64-v8a` for any phone from the last several years)
and an AAB for Google Play, Linux `.tar.gz` files for x64 and arm64, a macOS `.zip`, a Windows `.zip`, and a
`SHA256SUMS` file. The APKs, like F-Droid's build, contain nothing proprietary; the Google Play build is a separate
flavour of the same app that adds Google's Play Core library for in-app updates
([docs/releasing.md](docs/releasing.md#artifacts)).
[tix.red/en/apps](https://tix.red/en/apps/) has a one-paste install for Windows and macOS too.

On Linux, this downloads the latest release for your CPU, checks it against `SHA256SUMS`, installs or upgrades it in
`~/.local/opt/tix-mobile` with a launcher entry and `~/.local/bin/tix-mobile`, and starts it. Paste it from any
directory; a failed step stops it without touching what is installed. It needs curl, GTK 3 and a Secret Service
keyring (GNOME Keyring or KWallet). The tray icon's libraries (libayatana-appindicator3 0.6, which gives the icon its
status tooltip on KDE, and the ayatana-indicator, ayatana-ido and libdbusmenu libraries the tray plugin loads) ship
inside the tarball, so no extra package is needed. The icon itself shows only where a StatusNotifier host runs: KDE
Plasma, Xfce, Cinnamon and Budgie have one, GNOME needs the AppIndicator extension. Once installed, tix updates itself
from Settings or the tray menu.

```sh
(
set -eu
v="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/Heliopsy/tix-mobile/releases/latest)"
v="${v##*/v}"
case "$(uname -m)" in
  x86_64|amd64) f="tix-mobile-$v-linux-x64.tar.gz" ;;
  aarch64|arm64) f="tix-mobile-$v-linux-arm64.tar.gz" ;;
  *) echo "tix mobile has no Linux build for $(uname -m)" >&2; exit 1 ;;
esac
url="https://github.com/Heliopsy/tix-mobile/releases/download/v$v"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
for a in "$f" SHA256SUMS; do curl -fL -sS -o "$a" "$url/$a"; done
sha256sum --check --ignore-missing --quiet SHA256SUMS
dest="$HOME/.local/opt/tix-mobile"
mkdir -p "$HOME/.local/opt" "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons"
rm -rf "$dest.new" "$dest.old"
mkdir "$dest.new"
tar -xzf "$f" -C "$dest.new"
if [ -e "$dest" ]; then mv "$dest" "$dest.old"; fi
mv "$dest.new" "$dest" || { mv "$dest.old" "$dest"; exit 1; }
rm -rf "$dest.old"
cp -R "$dest/share/icons/." "$HOME/.local/share/icons/"
sed -e '/^#/d' -e "s|^Exec=.*|Exec=\"$dest/tix_mobile\" %u|" \
  "$dest/share/applications/red.tix.tix_mobile.desktop" \
  > "$HOME/.local/share/applications/red.tix.tix_mobile.desktop"
if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database -q "$HOME/.local/share/applications" || true; fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -q -t "$HOME/.local/share/icons/hicolor" || true; fi
ln -sfn "$dest/tix_mobile" "$HOME/.local/bin/tix-mobile"
cd "$HOME"
nohup "$dest/tix_mobile" >/dev/null 2>&1 &
echo "tix mobile $f installed in $dest"
)
```

To uninstall:

```sh
rm -rf ~/.local/opt/tix-mobile ~/.local/bin/tix-mobile ~/.local/share/applications/red.tix.tix_mobile.desktop
find ~/.local/share/icons/hicolor -name 'red.tix.tix_mobile.*' -delete
```

Each file also carries GitHub build provenance, and the checksums file a cosign signature. To check a download by
hand, fetch it next to `SHA256SUMS` and verify both:

```sh
gh release download --repo heliopsy/tix-mobile --pattern '*-linux-x64.tar.gz' --pattern SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
gh attestation verify tix-mobile-*-linux-x64.tar.gz --repo heliopsy/tix-mobile
```

### From source

```sh
git clone git@github.com:heliopsy/tix-mobile.git
cd tix-mobile
just setup          # toolchain from .tool-versions, dependencies, generated code
just build-linux    # or build-apk, build-macos, build-windows, build-ios
```

[docs/development.md](docs/development.md#prerequisites) lists the per-OS prerequisites.

## Quick start

On the machine running tix, start the server and mint a token for the app:

```sh
tix serve --listen 127.0.0.1:8080
tix token create phone --scope task:read --scope task:write --scope project:read
```

The token is printed once. Those three scopes cover everything the app does today; with a narrower token the app
shows what the server refused. `tix token create` defaults to a 90-day expiry, and `tix token rm ID` revokes the
token if the device is lost. The **Connect an agent** screen in tix's web UI issues tokens too.

In the app, add an instance with its URL and the token, or sign in with your email and password. That is the
whole setup.

A phone cannot reach `127.0.0.1` on your laptop, and tix refuses to bind anything but loopback without TLS. For a
real device, serve tix over TLS, in tix itself or behind a reverse proxy, and give the app the `https://` address
(see tix's [deployment guide](https://github.com/heliopsy/tix/blob/main/docs/deployment.md)). The Android emulator
reaches the host's loopback at `http://10.0.2.2:8080`, and a desktop build on the same machine uses
`http://127.0.0.1:8080` directly.

### Several tenants on one server

One tix server can hold several tenants. Add the server once, then add one connection per tenant under it:

- **Token**: a token belongs to the tenant it was created in, and tix reads the tenant from the token. Paste a
  token made in each tenant (Settings, API tokens, while signed in to that tenant) and each lands in its own.
- **QR code**: Settings, Mobile app in a tenant's web UI, or `tix pair`, shows a code that carries the server,
  the tenant and a one-time credential. Scan it and the app opens that tenant.
- **Sign-in** (password or single sign-on): if your account is in several tenants, the app asks which one to open
  after you sign in, and you can add the others later.

A domain an administrator bound to a single tenant serves only that tenant. There, a token from another tenant is
refused; use the server's shared address or that tenant's own one.

## Development

```sh
just setup     # first-time setup
just run       # run on a device; pass flutter flags through, e.g. just run -d linux
just check     # fast pre-push gate
just ci        # the CI suite locally
```

Requires [just](https://just.systems/) and [asdf](https://asdf-vm.com/) or [mise](https://mise.jdx.dev/); versions
are pinned in `.tool-versions`. [docs/development.md](docs/development.md) lists every recipe and
[docs/testing.md](docs/testing.md) the test conventions and the coverage floor.

## Architecture

Feature-first, with one direction of dependency. Widgets read Riverpod providers, providers call repositories,
repositories call the API client, and only the API client speaks HTTP.

```mermaid
flowchart LR
  subgraph app["tix-mobile"]
    UI["Widgets<br/>features/*/presentation"] --> P["Riverpod providers<br/>features/*/application"]
    P --> R["Repositories<br/>data/"]
    R --> C["API client<br/>data/"]
    R -.-> S[("Secure storage<br/>tokens, sessions")]
  end
  C -- "HTTPS, token or session" --> API["tix HTTP API<br/>/api/v1"]
  C -. "planned" .-> WS["tix event stream<br/>WebSocket /api/v1/events"]
```

```text
lib/main.dart                 # bootstrap only
lib/src/app.dart              # MaterialApp.router, theme, l10n
lib/src/core/                 # config, router, theme, l10n, errors, logging, session, storage, paging, widgets
lib/src/data/                 # API client, DTOs and models, repositories
lib/src/features/<feature>/   # presentation/ and application/ (providers)
lib/l10n/                     # app_en.arb, app_bg.arb
test/                         # mirrors lib/src
openspec/                     # normative specs (OpenSpec)
```

[docs/architecture.md](docs/architecture.md) covers the layers, the state management rules, navigation, and how the
client maps tix's error envelope and keyset pagination.

## Documentation

[docs/README.md](docs/README.md) is the index.

| Document | Contents |
| --- | --- |
| [docs/development.md](docs/development.md) | Prerequisites per OS, every `just` recipe, codegen, localisation, emulators, screenshots |
| [docs/architecture.md](docs/architecture.md) | Layers, state management, navigation, errors, pagination |
| [docs/widgets.md](docs/widgets.md) | Home screen widgets: platforms, data flow, the snapshot contract |
| [docs/adb.md](docs/adb.md) | ADB control: dumpsys sections, `tix://` links, shell commands and their security |
| [docs/testing.md](docs/testing.md) | Unit, widget and golden tests, the coverage floor, watching a guard fail |
| [docs/releasing.md](docs/releasing.md) | release-please, release artifacts, signing secrets, promoting to production |

| | |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Coding standards and architecture invariants |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Build, test and pull request process |
| [ROADMAP.md](ROADMAP.md) | What comes after the first slice |
| [SECURITY.md](SECURITY.md) | Reporting a vulnerability |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | Expected behaviour in issues, pull requests and reviews |

## Roadmap

After the first slice: live updates over the tix event stream, an offline cache, push notifications, home screen
widgets, Wear OS and Apple Watch companions, and store releases. [ROADMAP.md](ROADMAP.md) has the detail and the open
questions for each.

## Contributing

Bug reports and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first: behaviour changes start in
`openspec/`, and the PR title is a Conventional Commit. Contributions are accepted under the [CLA](CLA.md), and a bot
asks you to sign it on your first pull request.

Problems with the server itself belong in [heliopsy/tix](https://github.com/heliopsy/tix/issues).

## Licence

[AGPL-3.0-or-later](LICENSE). Contributions are accepted under the [CLA](CLA.md), which keeps the option of offering
tix-mobile under other terms in future, including the terms app stores require.
