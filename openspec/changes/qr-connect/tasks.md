# Tasks

- [x] `PairingLink` parser, `isPairingLink`
- [x] Redeem through the generated client and `AuthRepository.redeemPairing` with refusal mapping
- [x] `ConnectFlow.pair`: a token through `SessionController.connect`, a sign-in through the password path
- [x] `PairingFlow`: scan, confirm, redeem, failed, sign-in goes on, done
- [x] `QrScanner` over `camera` and `zxing2`, behind `qrScannerProvider`
- [x] Pairing screen: camera, paste, permission denied, confirmation, refusals, compact and expanded
- [x] Connect screen: Scan QR code action, also when adding; going on with a pairing's sign-in
- [x] Pairing links from `tix://` and shares open the confirmation, signed in or not
- [x] Android and iOS camera permission and wording
- [x] Strings in en, bg, de, fr
- [x] README feature list, `docs/adb.md`
- [x] Tests: parser, decoder, intake, router, flow, screen states, connect action, second factor
- [x] Pin the tix release with pairing, use the generated client, confirm the contract against it
- [x] Gate pairing on tix v0.75.0; bind `pairing.redeem`, exempt `pairing.create`
- [x] iOS: register the `tix` scheme and a `tix/links` channel so pairing links open the app there too
- [x] Tests: a pairing link through `tix/links`, at launch and while signed in, confirms first and sends nothing
