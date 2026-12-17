# Proposal

## Why

Connecting the app to a server means typing its address and a token or a password on a phone keyboard. tix is
gaining QR pairing: the web, CLI, TUI and SSH interfaces show a QR code, for a person or a service account, that
holds the server's address, the tenant and a one-time pairing code that expires within minutes. Scanning it should
be the quickest way to connect, and nothing long-lived should ever sit in the code.

## What Changes

- The connect screen gains a **Scan QR code** action, also when adding another instance beside a session. It opens
  a pairing screen with the camera on Android and iOS, and a paste field everywhere (the only way on desktop, and
  the fallback when the camera is refused or missing).
- The pairing link is checked for its shape and version only. The screen then shows the server and the tenant it
  names and asks before redeeming the code, so a link someone else crafted never connects silently.
- Confirming redeems the code at `POST /api/v1/auth/pair`, without a credential. A token pairing's API token is
  saved exactly as a token typed on the connect screen is: secure storage only, on a new or the existing instance
  for that server, and made active. A sign-in pairing's session is saved as a password sign-in's is, and a second
  factor challenge goes on on the connect screen as it does after a password.
- Refusals (expired, already used, unknown, rate limited, a tix without pairing) show as an error with the server's
  words and a way back.
- A pairing link opened as a `tix://` link, or shared to the app, opens the same confirmation, signed in or not.
- iOS registers the `tix` scheme and serves the `tix/links` channel like Android, so a pairing QR code scanned with
  the iPhone Camera app opens that confirmation too.
- New dependencies `camera` (Flutter team; CameraX on Android, AVFoundation on iOS) and `zxing2` (a pure Dart port
  of ZXing, BSD-3-Clause) decode QR codes from camera frames. `mobile_scanner` was rejected because its Android side
  is Google ML Kit, which `scripts/fdroid-check.sh` refuses.

## Capabilities

- New: `pairing`.

## Depends on

tix's QR pairing (`mobile-pairing`, branch `feat/qr-pairing`, not released yet). The client call is written by hand until a tix
release carries the endpoint in its OpenAPI document; then `tix.lock` moves and the generated client is used.

## Impact

- Code: `lib/src/data/models/pairing_link.dart`, `lib/src/data/api/tix_api.dart`, `AuthRepository`,
  `features/connect/application/pairing_flow.dart`, `features/connect/presentation/{pair_screen,qr_scan_view}.dart`,
  the connect screen, `core/platform/{qr_scanner,deep_links}.dart`, `core/router/`, `core/errors`, l10n.
- Platforms: Android manifest (camera permission, camera not required, the plugin's audio and storage permissions
  removed), iOS `NSCameraUsageDescription` wording, the `tix` URL type and `tix/links` in `SceneDelegate.swift`.
- Docs: README feature list, `docs/adb.md` (links only navigate; pairing asks first).
