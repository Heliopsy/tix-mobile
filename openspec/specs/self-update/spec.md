# self-update Specification

## Purpose
The Linux, Windows and macOS downloads from the GitHub release look for newer releases, verify them against a signed `SHA256SUMS` and install them on restart, falling back to a link to the release page where they cannot; builds that a store or package manager updates never check.

## Requirements

### Requirement: Check GitHub releases for a newer version

Where updates are not off, the app SHALL ask for the latest release at start and about every three hours while "Check for updates" is on, and whenever the person picks Check now: GitHub's latest release of heliopsy/tix-mobile, or in the `store` mode the App Store's version. It SHALL skip drafts and prereleases and SHALL offer a release only when its version is newer than the running one by semantic version precedence.

#### Scenario: Newer release

- **WHEN** version 0.11.0 runs and the latest release is v0.12.0
- **THEN** Settings and About say an update to 0.12.0 is available, with a What's new link to its release notes

#### Scenario: Same version

- **WHEN** version 0.12.0 runs and the latest release is v0.12.0
- **THEN** Settings says tix is up to date and nothing is downloaded

#### Scenario: Checking turned off

- **WHEN** "Check for updates" is off
- **THEN** nothing is fetched until the person picks Check now

#### Scenario: Every three hours

- **WHEN** the app keeps running with "Check for updates" on
- **THEN** it checks again three hours after the last check, give or take twenty minutes

### Requirement: Pick the asset for this system

The app SHALL download only the release asset built for its own operating system and architecture: the Linux tarball for x64 or arm64, the Windows x64 zip, or the macOS zip. When the release has no such asset, it SHALL offer the release page instead of installing.

#### Scenario: Linux on arm64

- **WHEN** the app runs on Linux arm64 and v0.12.0 is offered
- **THEN** it downloads `tix-mobile-0.12.0-linux-arm64.tar.gz`

#### Scenario: Windows on arm64

- **WHEN** the app runs on Windows arm64
- **THEN** it shows the update with a Download link to the release page and installs nothing

### Requirement: Verify before installing

Before installing, the app SHALL check the downloaded asset's SHA-256 against its line in the release's `SHA256SUMS`. When an Ed25519 public key is built into the app, it SHALL first verify `SHA256SUMS` against `SHA256SUMS.sig` with that key, and a missing or invalid signature SHALL stop the install. With no key built in the check SHALL be checksum-only. A missing `SHA256SUMS`, a missing line or a different hash SHALL stop the install.

#### Scenario: Unsigned release

- **WHEN** the app pins a key and the latest release has `SHA256SUMS` but no `SHA256SUMS.sig`
- **THEN** the app says the update could not be verified, installs nothing and offers Download

#### Scenario: Checksum-only

- **WHEN** the app pins no key and the downloaded archive matches its line in `SHA256SUMS`
- **THEN** the update is staged and installs on restart

#### Scenario: Tampered download

- **WHEN** the downloaded archive's SHA-256 differs from its line in `SHA256SUMS`, with or without a key pinned
- **THEN** the archive is deleted and nothing is installed

### Requirement: Install on restart

On Linux, Windows and macOS, a verified update SHALL be staged next to the installed app and applied only when the app restarts: when the person picks Restart to update, or, with "Install updates automatically" on, when the app quits. Applying SHALL replace the installed directory or app bundle as a whole and keep the old one until the new one is in place.

#### Scenario: Restart to update

- **WHEN** an update is staged and the person picks Restart to update
- **THEN** the app quits, the new version replaces the old one and starts

#### Scenario: Install on quit

- **WHEN** "Install updates automatically" is on, an update is staged and the person picks Quit tix in the tray
- **THEN** the new version is in place the next time tix starts, and tix does not start by itself

### Requirement: Fall back to the release page

When the install location cannot be written, the app runs in the macOS App Sandbox or the build is not a release build, the app SHALL still show an available update but SHALL offer Download, which opens the release page, instead of installing.

#### Scenario: Read-only install

- **WHEN** the Linux bundle sits in a directory the user cannot write
- **THEN** Settings shows the update with Download and What's new, and no Restart to update

### Requirement: Off where something else updates the app

Updates SHALL be off, with no check and no Updates section, in a Flatpak, in a Snap, on iOS outside an App Store install, in the F-Droid build, in any other build made with `TIX_SELF_UPDATE=false`, and when a store or any installer other than the system package installer installed the GitHub APK. On Android installed from the GitHub APK the app SHALL only show a notice with a link and SHALL never download or install an APK.

#### Scenario: Flathub

- **WHEN** the app runs inside Flatpak
- **THEN** it never contacts GitHub and Settings has no Updates section

#### Scenario: Play install

- **WHEN** Google Play installed the app
- **THEN** GitHub is never asked; Play's in-app update API is

#### Scenario: F-Droid

- **WHEN** the F-Droid build runs
- **THEN** no update check runs and no update notification shows

#### Scenario: TestFlight

- **WHEN** the iOS app was installed from TestFlight
- **THEN** no update check runs, as TestFlight tells testers about new builds itself

#### Scenario: GitHub APK

- **WHEN** the APK from the GitHub release was installed through the system package installer and a newer release exists
- **THEN** Settings shows the update with a Download link to the release page and nothing is installed

### Requirement: Update settings

Settings SHALL offer, where updates are not off, "Check for updates" (on by default, its help saying it also notifies), Check now, and, where the app can install updates itself, "Install updates automatically" (off by default). The choices SHALL be kept on the device.

#### Scenario: Defaults

- **WHEN** a Linux tarball install opens Settings for the first time
- **THEN** "Check for updates" is on and "Install updates automatically" is off

### Requirement: Tray shows the update

On a desktop with a tray, while an update is available the tray menu SHALL carry one entry for it: "Update available" with the version, which shows the window on About, or, once staged, "Restart to update" with the version, which installs it as Restart to update does.

#### Scenario: Staged update in the tray

- **WHEN** v0.12.0 is staged
- **THEN** the tray menu shows "Restart to update (0.12.0)", and picking it restarts into 0.12.0

### Requirement: Download only from GitHub over HTTPS

The app SHALL fetch a release's archive, `SHA256SUMS` and `SHA256SUMS.sig` only over HTTPS from `github.com` or a `githubusercontent.com` host, and SHALL refuse the update when a URL or the address a redirect ends at is anything else.

#### Scenario: Plain HTTP asset

- **WHEN** a release lists its archive under an `http://` URL
- **THEN** nothing is downloaded and the app offers Download

### Requirement: Ask the App Store in App Store builds

An iOS build installed from the App Store SHALL use the `store` mode: it SHALL ask Apple's public lookup for bundle `red.tix.tixMobile` in the device's storefront, offer the version found there when it is newer, and send the person to the app's App Store page to update. It SHALL download nothing itself.

#### Scenario: App Store has a newer version

- **WHEN** an App Store install of 0.20.0 runs and the lookup answers version 0.21.0
- **THEN** Settings says an update to 0.21.0 is available with Open the App Store, which opens the app's App Store page

#### Scenario: Not listed in the storefront

- **WHEN** the lookup answers no result
- **THEN** no update is offered

### Requirement: Notify a newer version once

When an automatic check finds a newer version, the app SHALL show a system notification titled with that version, worded for what the build does with it: download from the release page, update from the App Store, or, once staged, restart to update or install on quit. It SHALL notify each version once, remembered across restarts, SHALL not notify from Check now, and SHALL show nothing while the platform does not allow notifications.

#### Scenario: Once per version

- **WHEN** a sideloaded APK finds 0.21.0 at start, again three hours later and again after a restart
- **THEN** one notification "tix 0.21.0 is available" showed, and 0.22.0 later shows one more

#### Scenario: Notifications not allowed

- **WHEN** notifications are off for tix in the system settings
- **THEN** no update notification shows and it is not counted as shown

#### Scenario: Staged on the desktop

- **WHEN** a Linux tarball install stages 0.21.0 with "Install updates automatically" on
- **THEN** the notification says tix 0.21.0 is ready to install and installs when tix quits

### Requirement: Open the update from its notification

Tapping an update notification, or launching the app from one, SHALL open About, which shows the update panel, or, in the `store` mode, the app's App Store page.

#### Scenario: Tap on a desktop

- **WHEN** the person clicks the update notification on Windows
- **THEN** the window shows About with the update

#### Scenario: Tap in an App Store build

- **WHEN** the person taps the update notification on an iPhone with an App Store install
- **THEN** the App Store opens on tix's page

### Requirement: Look for updates while the app is closed

On Android and iOS, the background runs the app already has (iOS background refresh, Android's widget refresh) and an Android job every three hours SHALL run the same check while the app is closed, at most once every three hours by the stored time of the last check, and notify as the running app does. The OS decides when they run; this is best effort.

#### Scenario: Rate limit

- **WHEN** iOS runs a background refresh one hour after the last check
- **THEN** nothing is fetched

#### Scenario: Checking off

- **WHEN** "Check for updates" is off
- **THEN** the background runs fetch nothing and Android's update job is cancelled

### Requirement: Ask Google Play in the Play build

The Google Play build SHALL use the `store` mode backed by Play's in-app update API: it SHALL offer an update only when Play reports one available, as the version its version code stands for, and SHALL check nothing on GitHub. It SHALL download nothing itself.

#### Scenario: Play has a newer version

- **WHEN** the Play build of 0.20.0 runs and Play reports an update with version code 21000
- **THEN** Settings says an update to 0.21.0 is available with Update from Google Play

#### Scenario: Play has none

- **WHEN** Play reports no update, or the build was not installed by Play
- **THEN** no update is offered

### Requirement: Update through Play

In the Play build, Update from Google Play and a tap on the update notification SHALL start Play's flexible in-app update when Play allows one, and SHALL otherwise open the app's Play listing, in the Play Store app when there is one and on the web when not.

#### Scenario: Flexible update allowed

- **WHEN** the person taps the update notification and Play allows a flexible update
- **THEN** Play's update prompt shows and the app restarts into the new version once it is downloaded

#### Scenario: Not allowed

- **WHEN** Play allows no flexible update
- **THEN** the Play listing of `red.tix.tix_mobile` opens

### Requirement: Play updates notify once per version code

The Play build SHALL notify a newer version once per version code Play reports, in the running app and from Android's background update job, worded for Google Play. A background run that carries no answer from Play SHALL fetch nothing and SHALL not count towards the three-hour limit.

#### Scenario: Same code again

- **WHEN** the background job finds version code 21000 twice, three hours apart, and later 21001
- **THEN** one notification for 0.21.0 showed and one more for 0.21.1

#### Scenario: Widget refresh

- **WHEN** the widget refresh runs the background check in the Play build
- **THEN** nothing is checked and the next update job still runs its check
