# Design

## Contract

tix's `mobile-pairing` change (branch `feat/qr-pairing`, unreleased) defines it:

- The QR code holds `tix://pair?v=1&server=<url>&tenant=<key>&code=<code>`. `v` is the format version; the app
  reads version 1 and refuses any other with "update the app". The code is 43 base64url characters, works once and
  for ten minutes, and nothing long-lived is in the link.
- Redeeming is `POST <server>/api/v1/auth/pair` with `{"code": "..."}`, `X-Tix-Tenant: <tenant>` and no credential
  (`pairing.redeem`). The answer, `PairingResult`, has `kind` and `tenant_key` and one of: `token` (an
  `IssuedToken`) for a token pairing, `session` for a sign-in pairing, or `challenge` when that sign-in needs a
  second factor or a new password, completed at `POST /api/v1/auth/login` with the ticket as any sign-in is.
- An unknown, used or expired code answers `401 invalid credentials`; the route is on the sign-in throttle, `429`.

## Parsing

`PairingLink.read` checks the scheme and path, the version, that `server` passes `normalizeServerUrl` (so `http`
and `https` follow the connect screen's rules and a bare host gets `https://`), and that `tenant` and `code` are
present without spaces. It never decides whether a code is valid: the server does. `isPairingLink` only looks at the
scheme and host, so a link of a newer version still reaches the pairing screen and is refused there with the right
words instead of "link not recognised".

## Flow

`PairingFlow` (application) steps through scan, confirm, redeeming, failed and done. Confirming calls
`ConnectFlow.pair` in the connect flow keyed `pairing`, so a pairing goes through the same code as the connect
screen. `AuthRepository.redeemPairing` maps refusals to `pairingRefused`, `rateLimited` and `pairingUnsupported`
(a 404 without an envelope or 405, a tix without the route).

- A token goes to `SessionController.connect`, the call the token form makes: it checks the server, reads
  `whoami`, reuses the saved instance at that address, writes the token to secure storage and activates it.
- A sign-in goes to the same `_signedIn` a password sign-in reaches, with the tenant fixed to the link's, so no
  tenant is asked for. When it answers a challenge, the pairing screen hands over to the connect screen opened on
  that flow (`/connect?flow=pairing`), which asks for the code, the new password or the enrolment as it does after
  a password, then saves the session.

The confirmation is shown for every source, scan included, so scanning and links behave the same and nothing is
redeemed without a press. A plain `http` server gets a warning on the confirmation.

## Scanner

`QrScanner` (`core/platform`) is the only code that knows the camera. `supported` is true on Android and iOS.
`start()` opens the back camera through `camera`, streams YUV frames, and decodes the luminance plane with zxing2's
`QRCodeReader` in a background isolate, one frame at a time. A refused permission throws
`QrScanFailure.permissionDenied`, no camera `unavailable`. The screen stops the camera when the app goes to the
background and on leaving. Tests override `qrScannerProvider` with a fake, so no test needs a camera.

## Links

`DeepLinkIntake` routes pairing links to their own stream, held while nobody listens, as single sign-on redirects
are. The router follows that stream whether or not there is a session, waiting until the saved session has loaded,
and pushes the pairing screen.

iOS registers the `tix` URL scheme. `SceneDelegate` passes the URL a scene connects with (a cold start) and the ones
`scene(_:openURLContexts:)` gets (a warm one) to `TixLinks`, which serves `tix/links` exactly as Android's
`MainActivity` does: it holds the latest link for `take` and says `opened` when one arrives while Dart listens. So the
Camera app, which offers to open a `tix://` QR code in the app that owns the scheme, lands on the same confirmation
as the in-app scanner, and the navigation links work on iOS too. Both delegate methods call `super`, so `home_widget`
still sees its `tixwidget://` launches. The native side only forwards; every check stays in Dart, where it is tested.

## Dependencies

| Package | Why | Platforms |
| --- | --- | --- |
| `camera` 0.12 | Camera preview and frames | Android (CameraX), iOS (AVFoundation); no native code on Linux, macOS, Windows |
| `zxing2` 0.2 | QR decoding in pure Dart | Every platform; no native code |

`mobile_scanner` decodes faster but uses ML Kit on Android (`com/google/mlkit`, refused by `fdroid-check.sh`).
`flutter_zxing` builds zxing-cpp natively for every target, a second native build beside libtix.

## Client and server version

tix v0.75.0 carries pairing in its OpenAPI document, so the redeem goes through the generated `PairingOps` and
`PairingResult`. `pairing_link.dart` only adds a reading of the result: the minted token, and the sign-in part as a
`LoginResult` for the password path. `pairing.create` is exempt: pairings are issued on the CLI, TUI or web UI.

Before sending a code the app reads the server's version from `/healthz` and refuses one older than v0.75.0
(`pairingSince`), so the code is never sent to a tix that cannot redeem it. A 404 without the route still maps to
the same error, for a development build that reports no version.
