# Architecture

How the app is put together, and the rules that keep it that way. [AGENTS.md](../AGENTS.md) has the terse version
of the same rules; this page has the reasons.

## Layers

```mermaid
flowchart TB
  subgraph presentation["features/*/presentation"]
    W["Screens and widgets"]
  end
  subgraph application["features/*/application"]
    PR["Riverpod providers and notifiers"]
  end
  subgraph data["data/"]
    RE["Repositories"]
    AC["API client"]
    DTO["DTOs and models"]
  end
  subgraph core["core/"]
    CO["config, router, theme, l10n, errors, logging"]
  end
  W --> PR --> RE --> AC
  RE --> DTO
  AC --> DTO
  W -.-> CO
  PR -.-> CO
  RE -.-> CO
  AC -- "HTTPS" --> API["tix /api/v1"]
```

Dependencies point one way, down and to the right. A layer never imports from the one above it.

| Layer | Lives in | Owns | Never |
| --- | --- | --- | --- |
| Presentation | `lib/src/features/<feature>/presentation/` | Widgets, layout, user input, localised text | Calls a repository or the API client, holds business state |
| Application | `lib/src/features/<feature>/application/` | Providers and notifiers: loading, paging, refreshing, mutating | Builds widgets, knows about HTTP |
| Data | `lib/src/data/` | The API client, request and response DTOs, the models the app uses, repositories | Imports Flutter widgets or Riverpod |
| Core | `lib/src/core/` | Configuration, the router, themes, localisation setup, the error types, logging, session, storage, paging, shared widgets | Depends on a feature (only `core/router` imports feature screens, to wire routes) |

`lib/main.dart` only bootstraps: it initialises bindings, builds the root `ProviderScope` and runs `App` from
`lib/src/app.dart`. `App` is a `MaterialApp.router` that wires the router, the light and dark themes and the
localisation delegates. Nothing else belongs in either file.

A feature does not import another feature. Anything two features need moves to `data/` or `core/`.

## The data layer

### The pinned API description

`api/tix-openapi.yaml` is tix's own `api/openapi.yaml` at the commit `tix.lock` pins, the same pin the engine is
built from, so the app's client and its embedded engine always describe one tix version. `just openapi-check` (in
CI) fails while the copy differs; `just openapi-sync` refreshes it.

### Generated client

`tool/openapi.dart gen` turns the spec into two committed files under `lib/src/data/api/gen/`:

- `models.gen.dart`: one freezed + json_serializable class per schema and one enum per string enum. A schema a
  request body uses is an input, with every field nullable so a PATCH sends only what is set; the rest default to
  zero values and empty lists. An input field whose description says null clears it is a `Patch<T>?` (`json.dart`):
  null leaves it out, `Patch(v)` sends `v` and `Patch.clear()` sends a JSON null, through the class's generated
  `toBody()`, which the client sends. Unknown fields are ignored and an unknown enum value reads as null, because tix adds
  both without a version bump. `Connection`, `Membership` and `Session` are renamed `LiveConnection`,
  `TenantMembership` and `AuthSession`, so they cannot be confused with the app's own classes.
- `client.gen.dart`: `TixClient`, one group per area and one method per operation, named from the operationId:
  `task.list` is `api.task.list(...)`, `inbox.channel.add` is `api.inbox.channelAdd(...)`. Path parameters are
  positional, the body follows, query parameters are named. A listing returns `Page<T>`; a GET listing also has an
  NDJSON twin (`listStream`) that streams items. An operation that answers JSON or a document format its request
  picks, such as `task.export` (CSV, Markdown), also has a `…File` twin returning the bytes as the server wrote them.

Why a generator of our own rather than a package is in the `api-foundation` design
(`openspec/changes/archive/*-api-foundation/design.md`). `data/models/*.dart` re-export the generated classes the
app uses by name (`Task`, `Project`, `Actor`), so screens import a stable path.

### Transport

`TixApi` extends `TixClient` with one Dio per connection, holding its base URL and a `Credential` read from secure
storage. An API token goes out as `Authorization: Bearer <token>`. A sign-in session goes out as the `tix_session`
cookie and nothing else: tix's bearer authenticator accepts API tokens only and refuses the request when a session
token arrives there. `X-Tix-Tenant` is sent only when a sign-in on a shared host names a tenant. `X-Tix-Client` is
not sent: tix defines only `cli` and `mcp`.

Every generated method goes through `TixTransport`, which encodes the query (lists repeated, instants in UTC),
decodes JSON, text, files and NDJSON, and turns every failure, a failed stream included, into one `TixException`.
It performs no validation and applies no rules: whatever the server decides is the answer. This mirrors tix's own
`internal/client`, which marshals and nothing else. The client never logs a token, a full `Authorization` header,
or a request body that may contain one.

### Repositories

A repository is the only thing a provider talks to. It turns DTOs into the models the UI uses, hides which endpoint
serves what, and keeps cached copies (below) without the providers noticing.

## Live updates

```mermaid
flowchart LR
  WS["tix /api/v1/events<br/>WebSocket"] --> LE["LiveEvents<br/>cursor, transport"]
  HP["tix /api/v1/events/poll<br/>long poll"] --> LE
  LE --> P["tixEventStreamProvider<br/>one per active context"]
  P --> R["refreshOn / onEvents<br/>in a provider's build"]
  R -- "invalidateSelf" --> L["lists and pages"]
  LE --> S["liveStatusProvider<br/>indicator, diagnostics"]
```

`LiveEvents` (`data/events/live_events.dart`) owns live updates for the active context and the `seq` cursor, so
each event is delivered once and in order whichever transport carried it.

- **WebSocket first.** `TixEventStream` holds the socket, presenting the connection's credential. It subscribes,
  and on a dropped connection retries after 1, 2, 4 … 60 seconds (plus jitter), resuming with `since_seq`.
- **Polling when it keeps failing.** Three failed connects or abnormal closes within two minutes switch to long
  polling `GET /api/v1/events/poll?since_seq=N&wait=25s` from the same cursor, back to back, backing off on
  errors. Every two to five minutes a WebSocket is tried in the background; once its subscription is
  acknowledged, polling stops and the socket carries on from the cursor. Anything both delivered is dropped by
  `seq`.
- **Periodic refresh without the endpoint.** A server older than the poll endpoint answers 404 or 405; then a gap
  is reported every 45 seconds while in the foreground, which reloads every provider that called `refreshOn`
  (what is on screen). The WebSocket keeps being tried.
- **Unavailable.** A refused handshake, subscription or poll (401, 403, a token without `event:subscribe`) stops
  everything, with no retries.
- **Background.** On phones polling, refresh and the background tries stop while the app is paused, cancelling
  the request in flight; coming back to the foreground retries everything at once from the cursor.
- **Asleep with a local engine.** When the active local instance's engine stops (idle, hidden, suspended or
  stopped from Instances) `LocalEngines.halted` puts `LiveEvents` to sleep before the engine goes: the socket
  closes and nothing is polled, refreshed or retried, so live updates never wake it. The mode is `paused` and the
  indicator shows nothing. `LocalEngines.started` wakes them, WebSocket first, from the cursor.

A cursor tix no longer keeps, or a handover without a cursor after having been live, is reported as
`EventsMissed`. The thresholds and timings are `LiveConfig` (`liveConfigProvider`). `liveStatusProvider` gives the
mode (`connecting`, `websocket`, `polling`, `refreshing`, `offline`, `unavailable`, `paused`) and the last error;
the `LiveIndicator` shows it: on a phone right after the context's name in the switcher bar, on the rail as a dot
at the avatar's end corner.

`LiveEvents.diagnostics` says why: the transport, when the mode started, the last contact and event, consecutive
failures and those counting towards the fallback, whether the poll endpoint is missing, the next retry and
background WebSocket try, and the last error as a `LiveError` (its class, the exception type, the HTTP status,
the OS error, the WebSocket close code and reason). The last 20 mode changes and errors are kept, so a drop can be
read after it recovered. Messages are redacted when recorded: the connection's header values, credential headers
and parameters, query strings and long opaque strings never reach them. `liveDiagnosticsProvider` carries it to
the connection details sheet (`core/widgets/live_details.dart`), opened by tapping the indicator in the phone bar,
by a long press on the switcher, and from About. Its Reconnect now (`LiveEvents.retryNow`) tries the WebSocket at
once, also after a refusal; Copy details puts a plain-text report on the clipboard.

`TixEventPoller` calls the generated `api.event.poll` on a client of its own, whose Dio hands each poll a
`CancelToken`, so pausing or switching context drops the request in flight. It keeps the cursor at `next_seq` even
when no event came back (tix reads past events the filter or the credential leaves out), retries with a 10 s wait
when a server with a shorter request timeout refuses 25 s, and turns 404 or 405 from an older tix into periodic
refresh.

**Tails.** `LiveEvents.tail(types, projectIds, since)` hands out an `EventTail`: a filtered view of the log with its
own cursor, for Live events. It never opens its own socket. Over the WebSocket it is another subscription on the open
connection (`w1`, `w2`, ...), with the server's filter and `since_seq`; `TixEventStream` routes frames by their `id`,
resubscribes tails from their cursor after a reconnect, and keeps a tail's refusal or expired cursor away from the
app's own subscription. While polling, each tail is polled once, without waiting, before each of the app's own long
polls. While refreshing on a timer a tail reports `TailUnsupported`; a refused connection reports `TailRefused` to
every tail, which comes back with Reconnect now. A tail starts after the app's cursor unless asked to replay.

A provider declares what it depends on in `build`:

```dart
refreshOn(ref, EventTopics.taskDetail, where: (e) => e.subjectId == task.id);
```

It refreshes when a matching event arrives, at most once per 300 ms burst, and on every gap. `onEvents` hands the
batch over instead, for a provider that patches its state. `EventTopics` in `core/events/invalidation.dart` is the
table of which events touch which data.

## Cache

The last good first page of each listing and the last read of each record are kept per context, one JSON file per
entry under the app support directory (`cache/v1/<connection>/<tenant>/<key>.json`). Nothing is ever queried,
only read by key, so files are enough and add no native code. The cache is best effort: an unreadable entry is a
miss and a failed write is dropped. Removing a connection deletes its directory.

A repository wraps a read in `ResponseCache.remember` and offers a `cached…` twin; a provider builds with
`cachedFirst`, which returns the cached value at once and sets the server's when it arrives. Each key is served
from the cache once per context, so a pull to refresh always asks the server and shows its error.

### Offline

`remember` takes the entry's decoder too. When a read cannot reach the server (`network`, `timeout`, `upstream`)
and an entry exists, it answers with the entry instead, whatever `peek` already served, and
`savedCopySinceProvider` tells the task screen to say "Offline, showing saved copy from …". A 403, 404 or 500 is
still the caller's: the server answered.

`OfflineSync` (`core/offline/sync.dart`) fills the cache for what the person keeps offline (Settings, Offline: the
chosen projects, My work and Starred, per context). `Prefetcher` (`data/offline`) reads through the repositories,
so it writes the keys the screens read; the task screen's request comes from `TaskListRepository.requestFor`,
shared with `TaskListing`, and `listAll` stores every page as the first page with no cursor. It runs for remote
instances on activation, every 30 minutes and when the network returns, never on mobile data, battery saver or a
low battery on a phone; Sync now always runs. Steps in `syncStepsProvider` (the outbox replay) run first.
`networkStateProvider` and `onlineProvider` (`core/offline/connectivity.dart`) wrap connectivity_plus.

Keys under `sync/` are reserved for work waiting to be sent: `CacheStore.clearScope` keeps them, `sizeOf` counts
them, and only removing the connection deletes them.

### Outbox

A write the server cannot take now (no network, a timeout, a 502/503/504, or earlier writes to the same task still
waiting) goes into the context's outbox (`data/offline`, kept under `sync/state`) with the task's version and JSON
as the person saw it, the new values and an `Idempotency-Key`. Repositories do this themselves through
`Outbox.write`, so providers and screens keep their calls; a queued write answers with how it will look, lists and
records draw waiting writes on top of the server's answer, and rows carry a `SyncMark`. Tasks created offline get a
draft reference such as `infra-draft1`; work queued on a draft is rewritten to the real reference once it exists,
and the router redirects links to a sent draft.

`OutboxSync` (`core/offline/outbox.dart`) replays the outbox: on reconnect, when the event stream goes live, when a
write is queued, every minute while writes wait, and first in every sync. Writes to one task go in order, tasks in
parallel. A 409 is merged three ways per attribute (`merge3`); same-attribute conflicts follow the per-context
policy (Ask, Keep mine, Keep theirs) and every one is recorded on the Conflicts screen (`/settings/conflicts`),
where it can be settled or reversed. After a replay sends anything, `LiveEvents.reportGap()` makes every
`refreshOn` provider reload.

## Optimistic updates

The design system's `runOptimistic` (`core/design/components/toast.dart`) shows the change, the error toast and the
Undo. It takes `apply` and `rollback` callbacks, which have to change provider state, so a notifier hands out an
`OptimisticChange` (`core/cache/optimistic.dart`) and the widget passes its members on.

## Parity with the web UI

The app aims to do everything the tix web UI does. As in tix's `internal/capability`, every operation is
classified once: bound in `core/capability/registry.dart` (operationId to feature, action and the wave it shipped
in), or listed in `core/capability/exemptions.yaml` as exempt with a reason or pending in a wave.
`test/core/capability/operations_test.dart` fails on an operation in neither, in both, or gone from the spec, so a
tix bump that adds an operation fails until someone decides about it. `just parity` prints coverage per wave.

## Building a feature on the data layer

The steps for a screen that performs an operation, say `task.star`:

1. **Find the method.** `lib/src/data/api/gen/client.gen.dart` has it: `api.task.star(ref)`. Its doc names the route
   and scope. If tix lacks something, it is a tix change first; never hand-write a request.
2. **Repository.** Add a method to the repository for the area (or a new one in `data/repositories/`, built in
   `core/session/session.dart` from `sessionApiProvider` and `responseCacheProvider`). Reads that open a screen use
   `_cache.remember(key, fresh, encode)` and get a `cached…` twin; first pages only, never a page after a cursor.
   Never cache anything carrying a secret (tokens, sessions, recovery codes, invite links). A value tix shows once
   (a token, an invite link, a calendar address) goes from the notifier method straight back to the widget that
   shows it in a `OneTimeSecret`; `test/core/session/secrets_test.dart` checks none reaches the cache, the log or
   provider state.
3. **Provider.** In `features/<feature>/application/`, an `AsyncNotifier`:
   - load with `cachedFirst(ref: ref, cached: repo.cachedX(), fresh: repo.x, onFresh: (v) => state = AsyncData(v))`;
   - declare live updates with `refreshOn(ref, EventTopics.<topic>, where: ...)`;
   - page with `loadNextPage` from `core/paging`;
   - expose each mutation as a method returning an `OptimisticChange` (quick actions) or a `Future` (forms).
4. **Screen.** Watch the provider; run a quick action with `runOptimistic(context, apply: c.apply, rollback:
   c.rollback, commit: c.commit, undo: c.undo, ...)`; show errors with the shared error views.
5. **Parity.** Move the operationId from `pending` in `exemptions.yaml` to `bindings` in `registry.dart` with the
   feature, action and wave. Run `flutter test test/core/capability` and `just parity`.
6. **Tests.** Extend `FakeTix` with the route, test the repository against it, the provider through a
   `ProviderContainer`, and the screen at both widths. For live updates, pass a `FakeEventSockets` connector to
   `fakeOverrides(events: ...)` and push events.

## The filter expression

`GET /api/v1/tasks` takes parameters, not tix's filter expression. tix's own CLI parses the expression on the
client and sends parameters, and the app does the same: `data/query/filter_expression.dart` ports `internal/query`
term for term (keys, `-` negation, the `~` operator, quotes, `due:` windows against the clock, priority names) and
leaves every value for the server to judge. A key the language does not have is refused under the field with
tix's own wording, before anything is sent. A saved filter's expression is checked by the server when saved.

The task screen's list, board and lanes draw one query, as the web does. The list narrows to the unfinished
states of the tenant's workflows when the expression names no status; the board and the lanes do not. A board
needs one workflow, so projects whose workflows differ in states or transitions get the list and a notice. Lanes
group by project, assignee, priority, tag or deadline; `buildLanes` ports tix's `lanegroup.go`, and each grouping
keeps its arrangement under tix's view name (`lanes`, `lanes:assignee` and so on).

## What the credential may do

`currentAccessProvider` (`core/session/access.dart`) reads `whoami` once per context, cached like any read, and
answers `Access.has(scope)` as tix's `Actor.HasScope` does: direct scopes, then the role's bundle, `*` covering all
but `global:admin` and `account:read`. Screens leave out what the credential cannot do rather than letting the
server refuse it, and say when a screen is read only.

The Manage destination lists every management area from `features/manage/manage_sections.dart`, a flat list of
`ManageEntry` values (group, icon, title, route, scope). A new area adds one entry there and its route in
`core/router`; the hub groups and filters the entries itself. On a phone the bottom bar holds at most five
destinations, the rest open from More, which ends with About. The rail ends with an About button.

## Instances, connections and the active context

- An **instance** is a tix server: `remote` (an address) or `local` (a `.db` file served by tix embedded in the
  app over loopback HTTP).
- A **connection** is one identity on an instance: an API token, pinned by tix to the tenant it was minted in, or
  a sign-in holding a session. A sign-in is pinned to one tenant or switchable between the person's memberships;
  switching calls `POST /api/v1/auth/switch`, which mints a session in the target and ends the old one.
- The **active context** is a connection and the tenant it targets. `SessionController` in `core/session` builds
  it, and everything that talks to the server watches it, so switching rebuilds the client and every list.
- A connection whose credential the server refused carries `refused_at`. `RefusedCredentials`
  (`core/session/refused.dart`) sets it for a refusal heard now: it confirms a `401` with `whoami`, cancels the
  connection's jobs, deletes a session but keeps a token, and posts the account notification. The session
  controller uses it for the active connection and the widget writer for every other one, in the app and in the
  headless widget run. A refused connection builds no session, so the router opens reconnect for it on the next
  start without sending anything, and `openStoredFeed` builds no client for it. Saving a new token or session on
  the connection clears it. Once per run, `InstancesRepository.migrate` also sets it on a remote sign-in that has
  no session, as 0.22.0 left one it signed out. The instances screen and the context switcher read only
  `refused`, mark the row with `RefusedMark` (`core/widgets/refused_mark.dart`) and open reconnect on a tap.

- A **provider sign-in** (single sign-on) ends as an ordinary sign-in connection. The connect screen reads
  `GET /api/v1/auth/sso/options` once the server is known and shows a button per provider only when the answer
  has `app_sign_in`; `password_login: disabled` hides the password form. `AuthRepository.startSso` makes a PKCE
  verifier (32 random bytes), its S256 challenge and a random state, and `SsoBrowser` (`core/platform`) opens
  `/login/sso/<key>` in an external user agent: ASWebAuthenticationSession over `tix/sso` on iOS and macOS,
  Custom Tabs on Android, the default browser on Linux and Windows. The `red.tix.mobile:/sso` redirect comes
  back through the scheme handler and `tix/links` (Android's `SsoCallbackActivity`, the Linux desktop entry, a
  per-user `HKCU` class on Windows), where `DeepLinkIntake.ssoRedirects` keeps it away from `DeepLinkHost`.
  The browser waits only for the redirect carrying its attempt's state, so an older tab cannot end it. Linux
  always offers providers: outside a Flatpak, when `xdg-mime` names no `red.tix.mobile` handler, the first
  provider sign-in writes `red.tix.tix_mobile.desktop` for the running executable under
  `$XDG_DATA_HOME/applications` and makes it the default with `xdg-mime`, never replacing a handler already
  there, and a failure says how else to connect. The desktop gives up after 5 minutes. `finishSso` checks the
  state and posts the code with the verifier to `POST /api/v1/auth/sso/exchange`, whose answer goes through the
  same path as a password login, so reconnecting this way also clears `refused_at`. `access_denied` (a decline
  at the provider, but also a disabled account or a disallowed domain), `not_linked` and `expired` have their own
  messages; the first two offer no Retry.
- While the browser is open the attempt is kept under `sso.pending` (`PendingSsoStore`, `core/platform`), in
  case the platform ends the app. A redirect that arrives with nothing listening is held by `DeepLinkIntake`;
  the connect screen finishes the kept attempt with it on start, or says the sign-in was interrupted, and
  `DeepLinkHost` opens that connect screen when the app restarted beside a session.
  `SsoOps` and its models are written by hand until the pinned OpenAPI document has the routes.

| Where | Key | Holds |
| --- | --- | --- |
| Preferences | `instances`, `connections` | The saved instances and connections, no secrets |
| Preferences | `context.active`, `context.recent` | The active context and the recent ones |
| Secure storage | `token.<connection>` | An API token (the 0.1 key, so upgrading moves nothing) |
| Secure storage | `session.<connection>` | A sign-in's session token |
| Secure storage | `sso.pending` | The provider sign-in waiting in the browser, verifier included, cleared when it ends |
| Nowhere | | An app password for another app: held by the setup sheet only, then dropped |

The 0.1 list of servers is migrated once, on first start: each becomes a token connection with the same id on a
remote instance per address. `whoami` names the tenant only for a person's session; for a token the app reads
`GET /api/v1/tenants/{id}`, which needs `tenant:admin`, and leaves a narrower token's tenant unnamed.

A local instance's engine sits behind `LocalTixEngine` in `data/local`. It starts when a local context becomes
active and stops when another instance becomes active or the app exits. On phones it also stops while the app is in
the background and restarts on resume, asking for the port it had so the session's address stays valid; if the port
is taken, the session rebuilds against the new one.

## The local engine

The engine is tix itself, built as a C library (`embedded/libtix` in tix) and loaded with `dart:ffi`.

```mermaid
flowchart LR
  L["tix.lock<br/>pinned commit"] --> H["hook/build.dart<br/>go build per target"]
  H --> A["code asset<br/>libtix.so / .dylib / .dll"]
  A --> F["FfiLocalTixEngine<br/>@Native, Isolate.run"]
  F -- "TixStart → http://127.0.0.1:PORT" --> C["TixApi, as for any server"]
```

- **Building.** `hook/build.dart` runs inside every `flutter build`, `run` and `test`. It fetches tix at the commit
  `tix.lock` pins, builds libtix with Go for the platform and architecture being built, caches the result under
  `~/.cache/tix-mobile/libtix`, and bundles it as a code asset. Flutter places it where each platform loads native
  code from. Without Go it bundles nothing and the app falls back to `UnavailableLocalTixEngine`.
- **Calling.** `FfiLocalTixEngine` binds the seven `Tix*` functions with `@Native`. Every call blocks inside tix, so
  each runs on a short-lived isolate; every returned string is freed with `TixFree`, and the JSON error object
  becomes a `TixException`. Tests use `InMemoryLocalTixEngine`, and one integration test drives the real library.
- **Files.** SQLite needs a real path and writes `-wal` and `-shm` files beside the database. Android and iOS
  pickers hand over a copy, and the macOS sandbox does not let the app create files beside one the person picked,
  so by default those platforms import a copy into the documents folder and export it (engine stopped, so the file
  is whole) through the share sheet or a save dialog.
- **Open in place.** An advanced choice on the add-instance screen uses a database where it is, and saves the
  instance with `inPlace` (and a `bookmark` on Apple platforms). `LocalFileAccess` (`core/platform/local_access.dart`)
  hides how each platform gets there:

  | Platform | How | Stored |
  | --- | --- | --- |
  | Linux, Windows | The system open dialog | the path |
  | Android | "All files access", then an in-app browser of shared storage | the path |
  | iOS, macOS | A native folder picker, a security-scoped bookmark of the folder | the path and the bookmark |

  Apple platforms bookmark the folder because SQLite must create files beside the database. The bookmark is
  resolved and access started before the engine starts and released after it stops; a stale one is renewed and
  saved through `LocalEngines.renewed`. On Android `MANAGE_EXTERNAL_STORAGE` lives in an overlay manifest
  (`android/app/src/allFilesAccess/`) that Gradle merges into the oss flavour and leaves out of the play flavour (the
  Google Play bundle), since Play restricts the permission; `-PtixAllFilesAccess=true|false` overrides that. The app
  offers open in place only when the permission is declared. SAF content URIs are never used: SQLite cannot lock
  through them.
- **Sync safety.** Before opening in place, `probeInPlace` (`data/local/in_place.dart`) checks the folder takes new
  files, the file starts with the SQLite header and can be locked; an iCloud file not yet downloaded is refused.
  Conflict copies (`name (conflicted copy ...).db`, `name.sync-conflict-....db`, `name (1).db`, `name 2.db`) and a
  leftover `-wal` are looked for whenever the engine starts and shown on the connect screen and the Instances card.
  In-place engines rest whenever the app is hidden, on every platform: tix closes the database on stop, SQLite
  checkpoints the log into the file and removes `-wal`, and the sync client sees one whole file.
- **Lifecycle.** `LocalEngines` runs at most one engine: activating any context stops every other instance's
  engine, and a remote context stops them all. Phones suspend engines on pause and resume them on the same
  address. An engine that served no request for the idle timeout (10 minutes by default, `settings.local_idle_minutes`,
  0 for never) rests: it stops and remembers its address. The session's client for a local instance carries a
  `LocalWakeInterceptor`, which calls `LocalEngines.wake` before every request and rewrites its base URL, so a
  resting engine starts again, on the same address when it is free, before the request goes out. A request in
  flight holds the engine awake, and requests to the engine do not reuse connections, since a pooled socket to an
  engine that stopped and came back on the same port is dead. Event polls are background work: they go to the
  running engine without touching the idle timer and never start a stopped one. So are the reads in the five
  seconds after a periodic live refresh (`LocalEngines.quiet`). Navigation and the app coming back to the
  foreground call `SessionController.wakeLocal`, which starts a resting engine. The Instances
  screen shows each engine's state from `localEngineStatusesProvider`, with a Stop button that rests it.
- **Talking to it.** Once started, a local instance is an ordinary server on loopback: the same `TixApi`, the same
  errors. Android allows cleartext HTTP to `127.0.0.1` only; Apple platforms set `NSAllowsLocalNetworking`.

## Tasks in other apps

tix serves tasks over CalDAV under `/dav/`, behind HTTP Basic with an app password: an API token whose only scope is
`caldav`, which tix accepts on `/dav/` and nowhere else. The app sets other apps up and never speaks CalDAV itself
(`openspec/changes/tasks-in-other-apps`).

```mermaid
flowchart LR
  S["OtherAppsScreen<br/>features/dav"] --> P["davStatusProvider<br/>AppPasswords"]
  P --> R["DavRepository"] --> A["api.appDav<br/>/api/v1/dav*"]
  S --> H["DavHandoff<br/>core/platform"]
  H --> I["iOS: profile served once<br/>on 127.0.0.1 to Safari"]
  H --> M["macOS: profile file<br/>System Settings"]
  H --> D["Android: DAVx5 login<br/>over tix/dav"]
  H --> C["every platform:<br/>details and copy"]
```

- **Asking.** `davStatusProvider` maps the active context onto the screen's states: a local instance sends nothing;
  `GET /api/v1/dav` answering 404 or 405 is a tix before 0.69.0; `enabled: false` is off (passwords can still be
  listed and revoked); 403 is a credential tix refuses, such as an agent's token. `url` and `username` come from
  tix, never from `whoami`; an empty `url` means `path` on the connection's address.
- **The password.** `dav.password.create` answers it once. The notifier hands the answer straight to the setup
  sheet, which holds it in widget state, builds the hand-off from it and drops it when it closes or the context
  changes. Nothing caches, stores or logs it, and `IssuedDavPassword.toString` leaves it out;
  `test/core/session/secrets_test.dart` checks it. The list refreshes on `token.*` events.
- **Refusals stay apart.** The app sends the app password in none of its own requests, so `RefusalInterceptor` and
  `RefusedCredentials` can never see it refused. A `401` on `dav.*` is the connection's own credential, handled as
  any other. A revoked or expired app password is a row state from the list, never a `RefusedMark`.
- **Hand-off.** `DavHandoff` is chosen by platform service. iOS: `ProfileServer` serves the
  `com.apple.caldav.account` profile (`buildCalDavProfile`, identified per connection so setting up again replaces
  the account) once, on loopback, at a random path, for two minutes, while `tix/dav` holds background time; Save the
  profile shares the file when Safari never came. macOS: the profile goes to `tix-dav/` in the temporary directory
  and opens in System Settings, deleted when the sheet closes and before the next one is written. Android:
  `tix/dav` `openDavx5` starts DAVx5 (`at.bitfire.davdroid`, declared in `<queries>`) with a `caldavs://` address
  that carries no user info and the user name and password as extras; without DAVx5 the sheet links to DAVx5,
  tasks.org and jtx Board on F-Droid, or on Google Play in the play build. Linux and Windows get the details with
  Thunderbird and Evolution steps. Copying the password goes through `tix/dav` `copySensitive`: Android marks the clip
  sensitive, iOS makes it local and expiring after two minutes; elsewhere it is plain text and the toast says so.
- **Phase 2.** When `dav.info` answers `write: true` the lead says changes come back, the sheet offers Read only,
  and a password created read only offers Replace. Writes made in Reminders reach the app as ordinary task events.
- `DavOps` and `data/models/dav.dart` are written by hand until `tix.lock` reaches the release with the routes; the
  screen's (?) entry waits for the same move, and the screen links to tix's `caldav.md` per client meanwhile.

## Desktop updates

Builds from the GitHub release update themselves, and App Store builds point at the App Store. Nothing here is
the tix API: `data/update/` has its own small GitHub client (`GitHubReleaseFeed`) and App Store lookup
(`AppStoreReleaseFeed`), and the rest is pure functions and one interface.

```mermaid
flowchart LR
  GH["GitHub releases/latest"] --> F["GitHubReleaseFeed"]
  F --> U["Updater<br/>compare, pick asset, verify"]
  U --> I["UpdateInstaller<br/>stage, apply"]
  U --> C["updatesProvider<br/>core/update"]
  C --> P["UpdatePanel<br/>Settings, About"]
  C --> T["DesktopHost<br/>tray entry, install on quit,<br/>notification taps"]
  C --> N["update_notice<br/>notification once per version"]
```

- **Mode.** `updateModeProvider` is `off`, `notify`, `store` or `install` (`updateModeFor` in
  `data/update/updater.dart`). Store for an iOS App Store install (`package_info_plus` reports `com.apple`;
  TestFlight's sandbox receipt reports `com.apple.testflight`, and TestFlight, the simulator and debug builds are
  off), and for the Play bundle (`--dart-define=TIX_DISTRIBUTION=play`). Off for F-Droid (`TIX_DISTRIBUTION=fdroid`),
  for other builds made with `--dart-define=TIX_SELF_UPDATE=false` (Flatpak), inside Flatpak or Snap, and
  when a store installed the GitHub APK. Notify for the GitHub APK installed through the system package installer, and
  for a desktop that is a debug build, runs in the macOS App Sandbox or cannot write its install. Install otherwise.
- **Google Play.** The bundle is the `play` Gradle flavour; the APKs (GitHub, Obtainium, F-Droid) are `oss`. Only
  `android/app/src/play/` uses Play Core (`com.google.android.play:app-update`), through `PlayUpdate.kt` on the
  `tix/play-update` channel: `info` answers AppUpdateManager's `updateAvailability` and `availableVersionCode`,
  `start` starts a FLEXIBLE in-app update where Play allows one and otherwise opens the Play listing (`market://`,
  then `https://play.google.com`). A finished download installs at once, or on the next resume. `src/oss/` has a
  `PlayUpdate.kt` with the same members that answers null, so oss builds carry no Play code and
  `scripts/fdroid-check.sh` still passes on them. On the Dart side `ChannelPlayUpdates` is only built when
  `TIX_DISTRIBUTION=play`, a constant, so other builds compile it out. `PlayReleaseFeed`
  (`data/update/play_feed.dart`) turns the version code back into a version (`MAJOR*1000000 + MINOR*1000 + PATCH`,
  as `scripts/build-version.sh` stamps it) and offers it only when Play says an update is available, so a release
  still on the internal track is never offered.
- **Check.** `releases/latest` (or, in the store mode, `itunes.apple.com/lookup?bundleId=red.tix.tixMobile` in the
  device's storefront on iOS and Play's in-app update API on Android) at start and every three hours plus up to twenty
  minutes of jitter while "Check for updates" is on, and on Check now. `ReleaseVersion` compares by semver precedence;
  drafts and prereleases never count.
- **Notify.** An automatic check that finds a newer version shows one system notification for it
  (`core/update/update_notice.dart`), worded for the mode: download, App Store, Google Play, Restart to update or
  install on quit. The version is stored (`update.notified`), so neither later checks nor restarts repeat it, and
  nothing is stored while the platform allows no notifications. Check now never notifies. Android posts it on its own
  "Updates" channel. A tap, or a launch from one, opens About (`DesktopHost`), or in the store mode
  `Updates.openStore`: the App Store page, or Play's flexible update (the Play listing where Play allows none).
- **In the background.** On phones the headless runner (`widgetHeadlessMain`, `widgetBackgroundCallback`) runs
  `runBackgroundUpdateCheck` for `tixwidget://refresh` (iOS background refresh, Android's widget worker) and
  `tixwidget://update` (Android's `UpdateWorker`, every three hours with a network, scheduled and cancelled from Dart
  over `tix/update` as the mode and "Check for updates" allow). It skips a run within three hours of the last check
  (`update.lastCheck`, also written by the running app). iOS and WorkManager decide when a run happens, so this is
  best effort. The headless engine has no `tix/play-update` channel, so in the play flavour `UpdateWorker` asks
  AppUpdateManager itself and adds the answer to its link (`tixwidget://update?play=1&code=N`); `main.dart` hands that
  to the run as `LinkPlayUpdates`, and runs without it (the widget refresh) are skipped without counting towards the
  three hours. iOS may run it rarely or never for an app the person seldom opens. A running app and a background run
  keep separate preference caches, so in rare cases both can post the same version; the notification has one id, so
  the second replaces the first.
- **Verify.** The archive's SHA-256 must match its line in `SHA256SUMS`. With a key pinned in
  `data/update/signing_key.dart`, `SHA256SUMS.sig` (Ed25519) must verify first, before the archive is fetched;
  with none pinned the check is checksum-only, the trust of a download by hand. Every file must be HTTPS from
  `github.com` or `*.githubusercontent.com` (`trustedReleaseUrl`), before and after redirects. Any failure means
  Download (the release page), never an install.
- **Install.** `UpdateInstaller` (`data/update/installer.dart`) stages the archive next to the install and swaps
  it in on restart. `LinuxInstaller` swaps the bundle directory by rename and relaunches once this process has
  exited; `WindowsInstaller` leaves the swap to a PowerShell script that waits for the exe to unlock;
  `MacInstaller` unpacks with `ditto` and swaps `tix.app`. Tests use `FakeInstaller`; only the swap itself is
  platform code.
- **When.** Restart to update applies it and quits. With "Install updates automatically" on, the tray's Quit and
  the window's close button (held while an update waits) apply it without relaunching.

## Licences

`TixBinding` replaces Flutter's licence collector. It lists Flutter's notices for runtime packages only (the
closure of `dependencies`, generated into `core/licences/packages.g.dart` from `dart pub deps`) and the engine's
components, leaves out licences that ask for no notice (CC0, the Unlicense, 0BSD), and adds tix and the Go modules
libtix links for this platform from `assets/licenses/libtix.json`.

## Errors

tix answers every failure with one envelope:

```json
{"error":{"code":"not_found","message":"task \"default-999\"","details":{}}}
```

The API client reads `code` into a closed set of error kinds and keeps `message` and `details` alongside it:

| `code` | HTTP status | What the app does |
| --- | --- | --- |
| `invalid` | 400 | Shows the server's message next to the input that caused it |
| `unauthenticated` | 401 | The token or session is wrong, expired or revoked: show the error, check the credential once with `whoami`, then mark the connection refused, stop its sync and open reconnect for it, keeping the connection and its cache; a session is deleted, a token kept |
| `forbidden` | 403 | The token lacks a scope: say which action was refused, do not retry |
| `not_found` | 404 | The item is gone or not visible to this token |
| `conflict`, `lease_expired` | 409 | Someone changed it first: reload and show the current state |
| `precondition_failed` | 422 | Show the server's message; the action is not allowed in this state |
| `internal` | 500 | Generic failure with the `X-Request-Id`, so a server log line can be found |

Everything else is classified on the client: no network, timeout, TLS failure, a response that is not the
envelope (a proxy's HTML error page, for example), and an unknown `code` from a newer server, which is shown with
its message rather than dropped.

Errors travel up as values. A provider exposes them through `AsyncValue.error`, and the presentation layer renders
them with the shared error widgets in `core/`, using localised text for the kind and the server's `message` for
the detail. No layer catches an error only to hide it.

## Keyset pagination

Every tix listing is keyset paginated. A request takes `limit` and an optional `cursor`, and the response is:

```json
{"items":[...],"next_cursor":"..."}
```

Passing `next_cursor` back as `cursor` gives the next page. An empty or absent `next_cursor` means the last page.
There is no offset and no total count.

The list notifiers hold the items loaded so far, the cursor for the next page, and whether a page is in flight:

- **First load and pull to refresh** request without a cursor and replace the list.
- **Scrolling near the end** requests the next page with the stored cursor and appends. Only one page request runs
  at a time, and none runs once the last page has arrived.
- **A filter or sort change** discards the cursor and starts again. A cursor is valid only for the query that
  produced it.
- **An item can appear twice** when it moves between pages while you scroll, a property of keyset pagination that
  tix documents. Appending de-duplicates by task id.

## Quick add

Quick add sends the typed line as the title of `POST /api/v1/tasks` with `"parse": true`. The server parses
`!high`, `#tag`, `@handle`, `due:fri` and the rest, exactly as it does for the CLI and the browser. The app does not
parse the line itself, so it cannot drift from the server's grammar. Relative dates count in UTC on the server, as
tix's API documents.

The live preview is the server's too. tix's API has no preview call, but its task import does a dry run of quick-add
lines (`task.import` with `format: lines`, `dry_run: true`) and returns each row as it would create it. The sheet
sends a bare title and the typed line, 300 ms after typing pauses, and shows what differs from the bare title as
chips; only the newest answer is drawn. A credential without the `import` scope is refused once and previews stop for
that context. A line naming a project (`+ops`) is refused by the import, so picking a `+` completion moves the
project into the picker instead.

One sheet serves every entry point. Features write a `QuickAddDraft` into `quickAddDraftsProvider`
(`core/quick`): the shell's button, Ctrl+N, the palette, Android shares and launcher shortcuts. `QuickActionsHost`,
which the router mounts around the signed-in shell, opens the sheet for each draft. A draft written while nobody is
signed in waits; an Android share waits in `MainActivity` until Dart takes it over the `tix/share` channel. A
created task bumps `tasksChangedProvider`, which project lists watch. Quick add needs the server: offline, it keeps
the line and says so.

Add with details is the full form beside it, matching tix's web form of that name. A draft with `detailed: true`
opens it instead of quick add: quick add's More details writes one holding the typed line and the chosen project,
and so does the palette's "Add with details". The form sends structured fields to `POST /api/v1/tasks` without
`parse`, so its title is stored as typed; empty fields are left out and the server checks the rest. Both forms go
through `TasksRepository.create`, so where the context has an outbox either becomes a draft when the server cannot
be reached.

## State management

- Providers are written with `riverpod_annotation` and generated by `build_runner`. Hand-written providers are the
  exception and need a reason.
- A provider that loads data is an `AsyncNotifier` (or a generated function provider for read-only data) and
  exposes `AsyncValue`. Widgets switch on it for loading, data and error.
- Widgets `ref.watch` in `build` and `ref.read` in callbacks. `ref.listen` is for side effects such as snack bars
  and navigation, never for building UI.
- The active context is a provider. Everything that talks to the API depends on it, so switching instance or
  tenant rebuilds the client and invalidates every cached list without explicit bookkeeping.
- Mutations go through notifier methods that call the repository, then update or invalidate the affected state.
  A widget never calls a repository directly.

## Navigation

`go_router` owns navigation, configured in `core/router`. Routes are paths, so a task has a stable address
(`/projects/:key/tasks/:ref`) that works for back navigation, desktop windows and `tix://` links on Android, which
`DeepLinkHost` (`core/widgets`) maps onto routes ([adb.md](adb.md#links)). Single sign-on redirects
(`red.tix.mobile:`) share the same channel but never reach `DeepLinkHost` as links; one that restarted the app
beside a session makes it open the connect screen that finishes it.

The shell adapts to the window width, using Material 3's window size classes:

| Width | Navigation | Lists and detail |
| --- | --- | --- |
| Compact, under 600 | Bottom navigation bar | Detail pushes over the list |
| Medium, 600 to 839 | Navigation rail | Detail pushes over the list |
| Expanded, 840 and over | Navigation rail | List and detail side by side |

The layout reacts to the width, not to the platform, so a narrow desktop window behaves like a phone and a wide
tablet like a desktop.

When no context is active, the router redirects to the connect screen. The context switcher sits above the
bottom navigation bar on phones and at the top of the navigation rail elsewhere.

## Secrets and preferences

- API tokens and session tokens live only in platform secure storage: Keychain on iOS and macOS, Android Keystore,
  libsecret on Linux, DPAPI on Windows. Passwords are never stored.
- The saved instances and connections (names, addresses, handles, tenants), the theme and the language are
  ordinary preferences.
- The response cache is the only copy of server data the app keeps: under the app support directory, per
  connection and tenant, deleted with its connection. It never holds a token or a session.

## Specs

`openspec/` is the normative contract. A behaviour change updates the spec before the code, and the spec says what
the app does from a user's point of view; this page says how.
