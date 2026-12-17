## ADDED Requirements

### Requirement: The connect screen offers to scan a QR code

The connect screen SHALL show a Scan QR code action when it adds a new server, on first run and when adding
another instance beside a session. It SHALL open the pairing screen. Signing in again to a saved connection SHALL
not offer it.

#### Scenario: First run

- **WHEN** the app opens with no saved instance
- **THEN** the connect screen shows Scan QR code, and pressing it opens the pairing screen

#### Scenario: Adding another instance

- **WHEN** a signed-in person adds a server
- **THEN** the connect screen shows Scan QR code

### Requirement: The pairing screen scans or takes a pasted link

The pairing screen SHALL show the camera where the platform has one (Android and iOS) and a field to paste the
pairing link on every platform. A recognised QR code or a pasted link SHALL lead to the confirmation.

#### Scenario: Desktop

- **WHEN** the pairing screen opens on Linux, macOS or Windows
- **THEN** it shows the paste field and no camera

#### Scenario: Scanned

- **WHEN** the camera reads a pairing link
- **THEN** the camera stops and the confirmation shows

### Requirement: A refused camera falls back to pasting

When the camera permission is refused, or no camera can be opened, the pairing screen SHALL say so, explain how to
allow it in the system settings, and keep the paste field.

#### Scenario: Permission refused

- **WHEN** the person refuses the camera permission
- **THEN** the screen explains the camera is not allowed and the paste field still works

### Requirement: Only the link's shape and version are checked

The app SHALL accept a pairing link only with the `tix` scheme, the `pair` host, version 1, a server address the
connect screen would accept (`http` or `https`, `https` added when none is given), a tenant and a code without
spaces. It SHALL not judge the code; the server does.

#### Scenario: Not a pairing link

- **WHEN** the person pastes a web address or arbitrary text
- **THEN** the app says it is not a pairing link and sends nothing

#### Scenario: Newer version

- **WHEN** a pairing link says `v=2`
- **THEN** the app says the link needs a newer app and sends nothing

#### Scenario: Bad server

- **WHEN** a pairing link names `ftp://host` as its server
- **THEN** the app says it is not a pairing link and sends nothing

### Requirement: Pairing asks before connecting

Before redeeming, the app SHALL show the server's address and the tenant the link names, with Connect and Cancel.
Nothing SHALL be sent to the server until Connect is pressed. A plain `http` server SHALL carry a warning.

#### Scenario: Confirmation

- **WHEN** a valid pairing link is read
- **THEN** the app shows its server and tenant and has sent no request

#### Scenario: Cancel

- **WHEN** the person presses Cancel on the confirmation
- **THEN** nothing is sent and the pairing screen is back to scanning

### Requirement: Redeeming saves a token like the token form

Connect SHALL send the code to `POST /api/v1/auth/pair` without a credential, naming the link's tenant in
`X-Tix-Tenant`. An API token in the answer SHALL be saved as a token typed on the connect screen is: in secure
storage only, on the saved instance for that server or a new one, and made the active context.

#### Scenario: Paired

- **WHEN** the person confirms and the server answers with a token
- **THEN** the token is in secure storage, nowhere else, and the app opens on the new context

#### Scenario: Known server

- **WHEN** the server is already saved as an instance
- **THEN** the token is added as a connection of that instance and no second instance appears

### Requirement: A sign-in pairing signs in like a password

A session in the answer SHALL be saved as a password sign-in's is, pinned to the link's tenant without asking for
one. A challenge SHALL continue on the connect screen exactly as after a password: second factor code, new
password or enrolment, then the session is saved.

#### Scenario: Session

- **WHEN** a sign-in pairing answers a session
- **THEN** a sign-in connection for that tenant is saved and opened

#### Scenario: Second factor

- **WHEN** a sign-in pairing answers a code challenge
- **THEN** the connect screen asks for the code, and a good code saves and opens the session

### Requirement: Refusals are explained with a way back

A refused pairing SHALL show an error with the server's message: an unknown, used or expired code asks for a new
QR code, too many attempts asks to wait, and a tix without pairing says the server needs a newer tix. The error
SHALL offer to try again, which scans again, and to go back.

#### Scenario: Expired code

- **WHEN** the server refuses the code with `401 invalid credentials`
- **THEN** the screen asks for a new QR code, shows the server's message, and offers Retry and Back

#### Scenario: Rate limited

- **WHEN** the server answers 429
- **THEN** the screen says there were too many attempts and to wait

### Requirement: Pairing needs tix v0.75.0

Before sending a code, connect SHALL read the server's version from `/healthz`. A server older than v0.75.0 SHALL be
refused as a tix without pairing, and the code SHALL NOT be sent. A version the app cannot read SHALL be tried.

#### Scenario: Older tix

- **WHEN** the person confirms a link to a server reporting v0.74.2
- **THEN** the screen says the server needs a newer tix, and the code is not sent

### Requirement: Pairing links open the confirmation

A pairing link opened as a `tix://` link, or shared to the app, SHALL open the pairing screen on its confirmation,
whether or not a session exists, once the saved session has loaded. It SHALL never redeem without the confirmation.

#### Scenario: Link while signed out

- **WHEN** the app is launched by a pairing link with no saved instance
- **THEN** the confirmation for that link shows

#### Scenario: Link while signed in

- **WHEN** a pairing link arrives while a context is open
- **THEN** the confirmation shows over it, and Cancel returns to where the person was

### Requirement: iOS opens tix:// links like Android

The iOS app SHALL register the `tix` URL scheme and hand each `tix://` link it is opened with, at launch or while
running, to Dart over the `tix/links` channel as Android does. A pairing link opened from the iPhone Camera app
SHALL open the same confirmation as a code scanned in the app and SHALL redeem nothing before Connect.

#### Scenario: Camera app starts the app

- **WHEN** the iPhone Camera app opens a pairing link while tix is not running
- **THEN** tix starts on the confirmation for that link, showing its server and tenant, and has sent no request

#### Scenario: Camera app while running

- **WHEN** the Camera app opens a pairing link while a context is open in tix
- **THEN** the confirmation shows over it and nothing is sent until Connect is pressed

#### Scenario: Other links

- **WHEN** `tix://inbox` is opened on iOS
- **THEN** tix opens the inbox, as it does on Android
