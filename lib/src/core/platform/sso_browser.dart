// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/platform/deep_links.dart';
import 'package:tix_mobile/src/data/models/sso.dart';
import 'package:url_launcher/url_launcher.dart';

part 'sso_browser.g.dart';

/// Runs a command and answers how it went, as [Process.run] does.
typedef ProcessRunner = Future<ProcessResult> Function(
  String executable,
  List<String> arguments,
);

/// The text of the file at a path, null when there is none.
typedef FileReader = Future<String?> Function(String path);

/// Writes a file, creating its directory; throws [FileSystemException] when
/// it cannot.
typedef FileWriter = Future<void> Function(String path, String contents);

/// The external user agent a provider sign-in runs in: never a WebView
/// inside the app.
abstract interface class SsoBrowser {
  /// Whether this platform can hand the redirect back to the app, now or
  /// once [authenticate] registers a handler for it.
  Future<bool> supported();

  /// Opens [attempt]'s address and answers the `red.tix.mobile:` redirect
  /// that carries its state, or null when the person gave up. A redirect
  /// with another state, such as one from an older tab, is ignored.
  Future<Uri?> authenticate(SsoAttempt attempt);

  /// Gives up on the sign-in under way; its [authenticate] answers null.
  Future<void> cancel();

  /// The redirect that arrived while no sign-in waited, such as the one
  /// that restarted the app, while its code still lasts; null otherwise.
  Future<Uri?> leftOver();
}

/// ASWebAuthenticationSession on iOS and macOS, Custom Tabs on Android and
/// the default browser on Linux and Windows, where the redirect comes back
/// through the scheme handler and [DeepLinkIntake].
class PlatformSsoBrowser implements SsoBrowser {
  /// Hears redirects through [intake], opens the browser with [launch] and
  /// runs `xdg-mime` and `reg` with [run]. On Linux it registers a handler
  /// for [executable] with [read] and [write]. A desktop sign-in fails
  /// after [desktopWait].
  PlatformSsoBrowser(
    this.intake, {
    this.launch = _launch,
    this.run = Process.run,
    this.read = _read,
    this.write = _write,
    this.executable = _executable,
    Map<String, String>? environment,
    this.desktopWait = const Duration(minutes: 5),
  }) : environment = environment ?? Platform.environment;

  /// Where scheme handler redirects arrive.
  final DeepLinkIntake intake;

  /// Opens an address in the browser, false when none would.
  final Future<bool> Function(Uri url) launch;

  /// Runs a desktop command.
  final ProcessRunner run;

  /// Reads the Linux desktop entry already there.
  final FileReader read;

  /// Writes the Linux desktop entry.
  final FileWriter write;

  /// The path of the running executable.
  final Future<String> Function() executable;

  /// The process environment, read for a Flatpak sandbox and the home and
  /// data directories.
  final Map<String, String> environment;

  /// How long Linux and Windows wait for the browser to hand back.
  final Duration desktopWait;

  static const _channel = MethodChannel('tix/sso');

  /// How long Android waits for a redirect once the app is back in front,
  /// before counting the return as a cancel. A slow phone can take seconds
  /// between showing the app and handing it the redirect.
  static const _resumeGrace = Duration(seconds: 5);

  Completer<Uri?>? _waiting;

  bool get _session => Platform.isIOS || Platform.isMacOS;

  bool get _desktop => Platform.isLinux || Platform.isWindows;

  /// The desktop entry id the Linux packages install, and the one a handler
  /// registered on first use is written under.
  static const linuxEntry = 'red.tix.tix_mobile.desktop';

  @override
  Future<bool> supported() async =>
      _session || Platform.isAndroid || Platform.isWindows || Platform.isLinux;

  /// Whether the desktop hands `red.tix.mobile:` links to an app: a Flatpak
  /// exports its desktop entry with the handler, and elsewhere `xdg-mime`
  /// names the entry that declares it. Without one the browser's redirect
  /// would go nowhere.
  @visibleForTesting
  Future<bool> linuxHandlerRegistered() async {
    if (environment.containsKey('FLATPAK_ID')) return true;
    try {
      final answer = await run('xdg-mime', [
        'query',
        'default',
        'x-scheme-handler/$ssoScheme',
      ]);
      return answer.exitCode == 0 && '${answer.stdout}'.trim().isNotEmpty;
    } on ProcessException {
      return false;
    }
  }

  @override
  Future<Uri?> authenticate(SsoAttempt attempt) async {
    if (_session) return await _viaSession(attempt.url);
    if (Platform.isLinux) await ensureLinuxHandler();
    await cancel();
    final waiting = _waiting = Completer<Uri?>();
    final redirects = intake.ssoRedirects
        .where((r) => ssoStateOf(r) == attempt.state)
        .listen(_complete);
    Timer? grace;
    final lifecycle = Platform.isAndroid
        ? AppLifecycleListener(
            onResume: () {
              grace?.cancel();
              grace = Timer(_resumeGrace, () => _complete(null));
            },
          )
        : null;
    final deadline = _desktop
        ? Timer(desktopWait, () {
            if (!waiting.isCompleted) {
              waiting.completeError(
                const TixException(TixErrorKind.ssoExpired),
              );
            }
          })
        : null;
    try {
      if (Platform.isWindows) await registerWindowsScheme();
      final opened = await launch(attempt.url);
      if (!opened) throw const TixException(TixErrorKind.ssoFailed);
      return await waiting.future;
    } finally {
      grace?.cancel();
      deadline?.cancel();
      lifecycle?.dispose();
      await redirects.cancel();
      if (identical(_waiting, waiting)) _waiting = null;
    }
  }

  /// Custom Tabs where a browser offers them, never url_launcher's WebView
  /// fallback; the browser itself otherwise.
  static Future<String?> _read(String path) async {
    try {
      return await File(path).readAsString();
    } on FileSystemException {
      return null;
    }
  }

  static Future<void> _write(String path, String contents) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(contents, flush: true);
  }

  static Future<String> _executable() async {
    try {
      return await File('/proc/self/exe').resolveSymbolicLinks();
    } on FileSystemException {
      return Platform.resolvedExecutable;
    }
  }

  static Future<bool> _launch(Uri url) async => await launchUrl(
    url,
    mode:
        Platform.isAndroid &&
            await supportsLaunchMode(LaunchMode.inAppBrowserView)
        ? LaunchMode.inAppBrowserView
        : LaunchMode.externalApplication,
  );

  void _complete(Uri? redirect) {
    final waiting = _waiting;
    if (waiting != null && !waiting.isCompleted) waiting.complete(redirect);
  }

  Future<Uri?> _viaSession(Uri url) async {
    try {
      final answer = await _channel.invokeMethod<String>('authenticate', {
        'url': url.toString(),
        'scheme': ssoScheme,
      });
      return answer == null ? null : Uri.tryParse(answer);
    } on PlatformException catch (e) {
      if (e.code == 'cancelled') return null;
      throw TixException(TixErrorKind.ssoFailed, message: e.message ?? '');
    }
  }

  @override
  Future<void> cancel() async {
    if (_session) {
      await _channel.invokeMethod<void>('cancel');
      return;
    }
    _complete(null);
  }

  @override
  Future<Uri?> leftOver() async {
    await intake.start();
    return intake.takeSso(within: ssoCodeLifetime);
  }

  /// Points the per-user `red.tix.mobile` URL class at this executable,
  /// which hands the redirect to the running app. Windows has no installer
  /// to declare it, and the current user's classes need no elevation. A
  /// key `reg` will not write fails the sign-in before the browser opens.
  @visibleForTesting
  Future<void> registerWindowsScheme() async {
    const key = r'HKCU\Software\Classes\' + ssoScheme;
    final exe = Platform.resolvedExecutable;
    for (final args in [
      ['add', key, '/ve', '/d', 'URL:tix sign-in', '/f'],
      ['add', key, '/v', 'URL Protocol', '/d', '', '/f'],
      ['add', '$key\\shell\\open\\command', '/ve', '/d', '"$exe" "%1"', '/f'],
    ]) {
      final ProcessResult answer;
      try {
        answer = await run('reg', args);
      } on ProcessException {
        throw const TixException(TixErrorKind.ssoFailed);
      }
      if (answer.exitCode != 0) {
        throw const TixException(TixErrorKind.ssoFailed);
      }
    }
  }

  /// Makes sure `red.tix.mobile:` links reach this app on Linux: a handler
  /// already registered is kept, whichever app it names, and otherwise
  /// [registerLinuxScheme] registers one. Throws
  /// [TixErrorKind.ssoNoHandler] when that fails.
  @visibleForTesting
  Future<void> ensureLinuxHandler() async {
    if (await linuxHandlerRegistered()) return;
    await registerLinuxScheme();
  }

  /// Writes a desktop entry for this executable to the user's applications
  /// directory, unless one of that name there already hands it the links,
  /// and makes it the default `red.tix.mobile` handler. An entry an older
  /// install wrote without the scheme or `%u` is rewritten. A binary or
  /// tarball run has no entry of its own, and the user's data directory
  /// needs no elevation. Nothing is written outside the home directory.
  @visibleForTesting
  Future<void> registerLinuxScheme() async {
    const failed = TixException(TixErrorKind.ssoNoHandler);
    final dir = linuxApplicationsDir();
    if (dir == null) throw failed;
    final path = '$dir/$linuxEntry';
    try {
      if (!handsLinks(await read(path) ?? '')) {
        await write(path, linuxDesktopEntry(await executable()));
      }
    } on FileSystemException {
      throw failed;
    }
    try {
      await run('update-desktop-database', [dir]);
    } on ProcessException {
      // Optional: xdg-mime reads the entry without the cache.
    }
    final ProcessResult answer;
    try {
      answer = await run('xdg-mime', [
        'default',
        linuxEntry,
        'x-scheme-handler/$ssoScheme',
      ]);
    } on ProcessException {
      throw failed;
    }
    if (answer.exitCode != 0) throw failed;
  }

  /// Whether the desktop entry [text] declares the `red.tix.mobile` scheme
  /// and passes the link to its command.
  @visibleForTesting
  static bool handsLinks(String text) {
    String value(String key) =>
        RegExp('^$key=(.*)\$', multiLine: true).firstMatch(text)?.group(1) ??
        '';
    final exec = value('Exec');
    return value('MimeType')
            .split(';')
            .contains('x-scheme-handler/$ssoScheme') &&
        (exec.contains('%u') || exec.contains('%U'));
  }

  /// `$XDG_DATA_HOME/applications`, or `~/.local/share/applications` when
  /// it is unset, relative or outside the home directory; null without a
  /// home.
  @visibleForTesting
  String? linuxApplicationsDir() {
    final home = _trimSlash(environment['HOME'] ?? '');
    if (home.isEmpty) return null;
    final data = _trimSlash(environment['XDG_DATA_HOME'] ?? '');
    final inHome = data.startsWith('$home/') && !data.contains('/../');
    return '${inHome ? data : '$home/.local/share'}/applications';
  }

  static String _trimSlash(String path) => path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;

  /// The desktop entry that hands `red.tix.mobile:` links to [executable],
  /// named as the packaged one is. The path is quoted and escaped twice, as
  /// the desktop entry spec reads `Exec` first as a string, then as an
  /// argument list.
  @visibleForTesting
  static String linuxDesktopEntry(String executable) {
    final quoted = executable
        .replaceAllMapped(RegExp(r'["`$\\]'), (m) => '\\${m[0]}')
        .replaceAll(r'\', r'\\')
        .replaceAll('%', '%%');
    return [
      '[Desktop Entry]',
      'Type=Application',
      'Name=tix',
      'GenericName=Task tracker',
      'Comment=Mobile and desktop client for tix',
      'Exec="$quoted" %u',
      'Icon=red.tix.tix_mobile',
      'Terminal=false',
      'Categories=Office;ProjectManagement;',
      'StartupWMClass=red.tix.tix_mobile',
      'MimeType=x-scheme-handler/tix;x-scheme-handler/$ssoScheme;',
      '',
    ].join('\n');
  }
}

/// The platform's user agent for provider sign-ins; tests swap in a fake.
@Riverpod(keepAlive: true)
SsoBrowser ssoBrowser(Ref ref) =>
    PlatformSsoBrowser(ref.watch(deepLinkIntakeProvider));
