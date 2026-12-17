// SPDX-License-Identifier: AGPL-3.0-or-later

@TestOn('linux')
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/platform/deep_links.dart';
import 'package:tix_mobile/src/core/platform/sso_browser.dart';
import 'package:tix_mobile/src/data/models/sso.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('tix/links-sso-test');
  const attempt = SsoAttempt(
    baseUrl: 'https://tix.example',
    provider: 'acme',
    verifier: 'v',
    state: 's',
  );
  late DeepLinkIntake intake;
  late List<Uri> launched;
  late List<List<String>> ran;
  late Map<String, String> files;

  setUp(() {
    intake = DeepLinkIntake(channel);
    addTearDown(intake.dispose);
    launched = [];
    ran = [];
    files = {};
  });

  PlatformSsoBrowser browser({
    bool opens = true,
    ProcessResult Function(String exe, List<String> args)? answer,
    Map<String, String> environment = const {'HOME': '/home/ana'},
    Duration desktopWait = const Duration(minutes: 5),
    bool readOnly = false,
  }) => PlatformSsoBrowser(
    intake,
    launch: (u) async {
      launched.add(u);
      return opens;
    },
    run: (exe, args) async {
      ran.add([exe, ...args]);
      return (answer ?? (_, _) => ProcessResult(1, 0, 'tix.desktop\n', ''))(
        exe,
        args,
      );
    },
    read: (path) async => files[path],
    write: (path, contents) async {
      if (readOnly) throw FileSystemException('read-only', path);
      files[path] = contents;
    },
    executable: () async => '/opt/tix bundle/tix_mobile',
    environment: environment,
    desktopWait: desktopWait,
  );

  ProcessResult unregistered(String exe, List<String> args) =>
      args.first == 'query'
      ? ProcessResult(1, 0, '\n', '')
      : ProcessResult(1, 0, '', '');

  const entry =
      '/home/ana/.local/share/applications/red.tix.tix_mobile.desktop';
  final redirect = Uri.parse('red.tix.mobile:/sso?code=c&state=s');

  Matcher kind(TixErrorKind k) =>
      throwsA(isA<TixException>().having((e) => e.kind, 'kind', k));

  test('the desktop opens the browser and hears the redirect', () async {
    final b = browser();
    final answer = b.authenticate(attempt);
    await pumpEventQueue();
    expect(launched, [attempt.url]);
    intake.deliver(Uri.parse('tix://inbox'));
    final redirect = Uri.parse('red.tix.mobile:/sso?code=c&state=s');
    intake.deliver(redirect);
    expect(await answer, redirect);
  });

  test(
    'a redirect from an older tab is ignored and the wait goes on',
    () async {
      final b = browser();
      final answer = b.authenticate(attempt);
      await pumpEventQueue();
      intake
        ..deliver(Uri.parse('red.tix.mobile:/sso?code=old&state=older'))
        ..deliver(Uri.parse('red.tix.mobile:/sso?code=none'));
      final redirect = Uri.parse('red.tix.mobile:/sso?code=c&state=s');
      intake.deliver(redirect);
      expect(await answer, redirect);
      expect(intake.hasSsoRedirect, isFalse);
    },
  );

  test('cancel gives up the sign-in', () async {
    final b = browser();
    final answer = b.authenticate(attempt);
    await pumpEventQueue();
    await b.cancel();
    expect(await answer, isNull);
  });

  test('a desktop wait past its limit fails as expired', () async {
    final b = browser(desktopWait: const Duration(milliseconds: 10));
    await expectLater(b.authenticate(attempt), kind(TixErrorKind.ssoExpired));
    final late = Uri.parse('red.tix.mobile:/sso?code=c&state=s');
    intake.deliver(late);
    expect(intake.takeSso(within: ssoCodeLifetime), late);
  });

  test('a browser that will not open fails the sign-in', () async {
    await expectLater(
      browser(opens: false).authenticate(attempt),
      kind(TixErrorKind.ssoFailed),
    );
  });

  test('a redirect that restarted the app is handed over once', () async {
    final b = browser();
    final redirect = Uri.parse('red.tix.mobile:/sso?code=c&state=s');
    intake.deliver(redirect);
    expect(await b.leftOver(), redirect);
    expect(await b.leftOver(), isNull);
  });

  group('Linux', () {
    test('offers provider sign-in without asking xdg-mime', () async {
      expect(await browser(answer: unregistered).supported(), isTrue);
      expect(ran, isEmpty);
    });

    test('a registered handler is used as it is', () async {
      final b = browser();
      final answer = b.authenticate(attempt);
      await pumpEventQueue();
      intake.deliver(redirect);
      expect(await answer, redirect);
      expect(ran, [
        ['xdg-mime', 'query', 'default', 'x-scheme-handler/red.tix.mobile'],
      ]);
      expect(files, isEmpty);
      expect(launched, [attempt.url]);
    });

    test('registers a handler on first use, then signs in', () async {
      final b = browser(answer: unregistered);
      final answer = b.authenticate(attempt);
      await pumpEventQueue();
      expect(ran, [
        ['xdg-mime', 'query', 'default', 'x-scheme-handler/red.tix.mobile'],
        ['update-desktop-database', '/home/ana/.local/share/applications'],
        [
          'xdg-mime',
          'default',
          'red.tix.tix_mobile.desktop',
          'x-scheme-handler/red.tix.mobile',
        ],
      ]);
      expect(files.keys, [entry]);
      expect(
        files[entry],
        allOf(
          contains('Exec="/opt/tix bundle/tix_mobile" %u\n'),
          contains(
            'MimeType=x-scheme-handler/tix;x-scheme-handler/red.tix.mobile;\n',
          ),
          contains('Name=tix\n'),
        ),
      );
      expect(launched, [attempt.url]);
      intake.deliver(redirect);
      expect(await answer, redirect);
    });

    test('keeps an entry of its name that already hands it links', () async {
      const mine =
          '[Desktop Entry]\nExec=/usr/bin/tix_mobile %u\n'
          'MimeType=x-scheme-handler/red.tix.mobile;\n';
      files[entry] = mine;
      final b = browser(answer: unregistered);
      unawaited(b.authenticate(attempt));
      await pumpEventQueue();
      expect(files[entry], mine);
      expect(ran.last, [
        'xdg-mime',
        'default',
        'red.tix.tix_mobile.desktop',
        'x-scheme-handler/red.tix.mobile',
      ]);
      await b.cancel();
    });

    test('rewrites an older install entry without the scheme', () async {
      files[entry] =
          '[Desktop Entry]\n'
          'Exec="/home/ana/.local/opt/tix-mobile/tix_mobile"\n'
          'MimeType=x-scheme-handler/tix;\n';
      final b = browser(answer: unregistered);
      unawaited(b.authenticate(attempt));
      await pumpEventQueue();
      expect(PlatformSsoBrowser.handsLinks(files[entry]!), isTrue);
      expect(files[entry], contains('x-scheme-handler/tix;'));
      expect(launched, [attempt.url]);
      await b.cancel();
    });

    test('goes on without update-desktop-database', () async {
      final b = browser(
        answer: (exe, args) => exe == 'update-desktop-database'
            ? throw ProcessException(exe, args)
            : unregistered(exe, args),
      );
      unawaited(b.authenticate(attempt));
      await pumpEventQueue();
      expect(launched, [attempt.url]);
      await b.cancel();
    });

    test('writes under XDG_DATA_HOME only inside home', () {
      expect(
        browser(
          environment: const {
            'HOME': '/home/ana/',
            'XDG_DATA_HOME': '/home/ana/.data/',
          },
        ).linuxApplicationsDir(),
        '/home/ana/.data/applications',
      );
      for (final data in ['/usr/share', 'relative', '/home/ana/../bob']) {
        expect(
          browser(environment: {'HOME': '/home/ana', 'XDG_DATA_HOME': data})
              .linuxApplicationsDir(),
          '/home/ana/.local/share/applications',
        );
      }
      expect(browser(environment: const {}).linuxApplicationsDir(), isNull);
    });

    test('without xdg-mime, fails before the browser opens', () async {
      final b = browser(
        answer: (exe, args) => throw ProcessException(exe, args),
      );
      await expectLater(
        b.authenticate(attempt),
        kind(TixErrorKind.ssoNoHandler),
      );
      expect(launched, isEmpty);
    });

    test('a refused xdg-mime default fails the sign-in', () async {
      final b = browser(
        answer: (exe, args) => args.first == 'default'
            ? ProcessResult(1, 2, '', 'no')
            : unregistered(exe, args),
      );
      await expectLater(
        b.authenticate(attempt),
        kind(TixErrorKind.ssoNoHandler),
      );
      expect(launched, isEmpty);
    });

    test('a read-only home fails the sign-in and changes nothing', () async {
      final b = browser(answer: unregistered, readOnly: true);
      await expectLater(
        b.authenticate(attempt),
        kind(TixErrorKind.ssoNoHandler),
      );
      expect(ran.where((c) => c[1] == 'default'), isEmpty);
      expect(launched, isEmpty);
    });

    test('a Flatpak exports its handler and asks no one', () async {
      final b = browser(
        environment: const {'FLATPAK_ID': 'red.tix.tix_mobile'},
        answer: unregistered,
      );
      expect(await b.supported(), isTrue);
      unawaited(b.authenticate(attempt));
      await pumpEventQueue();
      expect(ran, isEmpty);
      expect(files, isEmpty);
      expect(launched, [attempt.url]);
      await b.cancel();
    });

    test('the entry escapes the path as the desktop entry spec reads it', () {
      expect(
        PlatformSsoBrowser.linuxDesktopEntry(r'/a "b"/c$d\e%f'),
        contains(r'Exec="/a \\"b\\"/c\\$d\\\\e%%f" %u'),
      );
    });
  });

  group('the Windows scheme', () {
    test('is written in three reg calls', () async {
      await browser(answer: (_, _) => ProcessResult(1, 0, '', ''))
          .registerWindowsScheme();
      expect(ran, hasLength(3));
      expect(ran.every((c) => c.first == 'reg' && c[1] == 'add'), isTrue);
    });

    test('fails the sign-in when reg refuses', () async {
      final b = browser(
        answer: (_, args) =>
            ProcessResult(1, args.contains('URL Protocol') ? 1 : 0, '', 'no'),
      );
      await expectLater(
        b.registerWindowsScheme(),
        kind(TixErrorKind.ssoFailed),
      );
      expect(ran, hasLength(2));
    });

    test('fails the sign-in when reg is missing', () async {
      final b = browser(
        answer: (exe, _) => throw ProcessException(exe, const []),
      );
      await expectLater(
        b.registerWindowsScheme(),
        kind(TixErrorKind.ssoFailed),
      );
    });
  });
}
