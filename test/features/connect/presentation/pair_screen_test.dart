// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/theme.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/platform/qr_scanner.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart'
    show pairingFlowKey;
import 'package:tix_mobile/src/features/connect/presentation/connect_screen.dart';
import 'package:tix_mobile/src/features/connect/presentation/pair_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_pairing.dart';
import '../../../helpers/fake_qr.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

const _link =
    'tix://pair?v=1&server=https%3A%2F%2Ftix.example&tenant=default'
    '&code=K7QX-93PD';

void main() {
  late FakeTix server;
  late FakePairing pairing;
  late MemorySecretStore secrets;
  late MemoryKeyValueStore settings;
  late FakeQrScanner scanner;

  setUp(() {
    server = FakeTix();
    pairing = FakePairing.on(server);
    secrets = MemorySecretStore();
    settings = MemoryKeyValueStore();
    scanner = FakeQrScanner();
    pairing.codes['K7QX-93PD'] = FakePairingCode(tenant: 'default');
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    String link = '',
    Size size = phone,
  }) => pumpScreen(
    tester,
    PairScreen(link: link),
    size: size,
    overrides: [
      ...fakeOverrides(server, secrets: secrets, settings: settings),
      qrScannerProvider.overrideWithValue(scanner),
    ],
  );

  Finder inConfirm(Finder f) =>
      find.descendant(of: find.byKey(const Key('pair.confirm')), matching: f);

  for (final (name, size) in [('compact', phone), ('expanded', desktop)]) {
    group(name, () {
      testWidgets('scans with the camera and asks before connecting', (
        tester,
      ) async {
        await pump(tester, size: size);
        expect(find.byKey(const Key('fake.camera')), findsOneWidget);
        expect(scanner.starts, 1);
        scanner.show(_link);
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(inConfirm(find.byKey(const Key('pair.server')))),
          isA<Text>().having((t) => t.data, 'data', 'https://tix.example'),
        );
        expect(
          tester.widget<Text>(inConfirm(find.byKey(const Key('pair.tenant')))),
          isA<Text>().having((t) => t.data, 'data', 'default'),
        );
        expect(scanner.stops, 1);
        expect(server.requests, isEmpty);
        expect(pairing.minted, isEmpty);
      });

      testWidgets('connecting saves the token and leaves', (tester) async {
        final c = await pump(tester, link: _link, size: size);
        await tester.tap(inConfirm(find.byKey(const Key('pair.connect'))));
        await tester.pumpAndSettle();
        expect(pairing.minted, ['paired-1']);
        final session = c.read(sessionControllerProvider).value!;
        expect(session.connection.kind, ConnectionKind.token);
        expect(secrets.values.values, ['paired-1']);
        expect(
          settings.values.values.where((v) => v.contains('paired-1')),
          isEmpty,
        );
        expect(find.text('route:/connect'), findsOneWidget);
      });

      testWidgets('a refusal is explained with a way back', (tester) async {
        pairing.codes['K7QX-93PD']!.used = true;
        await pump(tester, link: _link, size: size);
        await tester.tap(find.byKey(const Key('pair.connect')));
        await tester.pumpAndSettle();
        final error = find.byKey(const Key('pair.error'));
        expect(error, findsOneWidget);
        expect(
          find.descendant(
            of: error,
            matching: find.textContaining('make a new QR code'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: error,
            matching: find.textContaining('invalid credentials'),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('pair.confirm')), findsNothing);
        await tester.tap(find.byKey(const Key('error.back')));
        await tester.pumpAndSettle();
        expect(find.text('route:/connect'), findsOneWidget);
        expect(secrets.values, isEmpty);
      });

      testWidgets('a refused camera explains and keeps the paste field', (
        tester,
      ) async {
        scanner.failure = QrScanFailure.permissionDenied;
        await pump(tester, size: size);
        final notice = find.byKey(const Key('pair.cameraFailure'));
        expect(
          find.descendant(
            of: notice,
            matching: find.textContaining('system settings'),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('fake.camera')), findsNothing);
        await tester.enterText(find.byKey(const Key('pair.link')), _link);
        await tester.tap(find.byKey(const Key('pair.continue')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('pair.confirm')), findsOneWidget);
        expect(server.requests, isEmpty);
      });
    });
  }

  testWidgets('a desktop shows only the paste field', (tester) async {
    scanner = FakeQrScanner(supported: false);
    await pump(tester, size: desktop);
    expect(find.byKey(const Key('fake.camera')), findsNothing);
    expect(find.byKey(const Key('pair.link')), findsOneWidget);
    expect(scanner.starts, 0);
  });

  testWidgets('a camera that will not open says so', (tester) async {
    scanner.failure = QrScanFailure.unavailable;
    await pump(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('pair.cameraFailure')),
        matching: find.textContaining('No camera'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a pasted link from the clipboard is read', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, Object?>{'text': ' $_link\n'}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pump(tester);
    await tester.tap(find.byKey(const Key('pair.paste')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pair.confirm')), findsOneWidget);
  });

  testWidgets('something else is refused without a request', (tester) async {
    await pump(tester);
    await tester.enterText(
      find.byKey(const Key('pair.link')),
      'https://tix.example/invite/tix_inv_abc',
    );
    await tester.tap(find.byKey(const Key('pair.continue')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('pair.error')),
        matching: find.textContaining('not a pairing link'),
      ),
      findsOneWidget,
    );
    expect(server.requests, isEmpty);
    await tester.tap(find.byKey(const Key('error.retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pair.link')), findsOneWidget);
  });

  testWidgets('cancel goes back to scanning and sends nothing', (tester) async {
    await pump(tester, link: _link);
    await tester.tap(find.byKey(const Key('pair.cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pair.confirm')), findsNothing);
    expect(find.byKey(const Key('fake.camera')), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('plain http carries a warning, https none', (tester) async {
    await pump(tester, link: _link.replaceFirst('https%3A', 'http%3A'));
    expect(inConfirm(find.byKey(const Key('pair.plainHttp'))), findsOneWidget);
  });

  testWidgets('https has no warning', (tester) async {
    await pump(tester, link: _link);
    expect(find.byKey(const Key('pair.confirm')), findsOneWidget);
    expect(find.byKey(const Key('pair.plainHttp')), findsNothing);
  });

  testWidgets('the camera closes in the background and reopens', (
    tester,
  ) async {
    await pump(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(scanner.stops, 1);
    expect(find.byKey(const Key('fake.camera')), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(scanner.starts, 2);
    expect(find.byKey(const Key('fake.camera')), findsOneWidget);
  });

  testWidgets('strings come in Bulgarian too', (tester) async {
    await pumpScreen(
      tester,
      const PairScreen(link: _link),
      locale: const Locale('bg'),
      overrides: [
        ...fakeOverrides(server, secrets: secrets, settings: settings),
        qrScannerProvider.overrideWithValue(scanner),
      ],
    );
    expect(find.text('Свързване с този сървър?'), findsOneWidget);
  });

  testWidgets('a sign-in pairing asking for a code goes on on the connect '
      'screen', (tester) async {
    pairing.codes['SIGN'] = FakePairingCode(
      tenant: 'default',
      email: 'ana@example.com',
      code: true,
    );
    await setSize(tester, phone);
    final router = GoRouter(
      initialLocation: '/pair',
      routes: [
        GoRoute(
          path: '/pair',
          builder: (_, _) =>
              PairScreen(link: _link.replaceFirst('K7QX-93PD', 'SIGN')),
        ),
        GoRoute(
          path: '/connect',
          builder: (_, s) => ConnectScreen(
            adding: true,
            flow: s.uri.queryParameters['flow'] ?? '',
          ),
        ),
        GoRoute(path: '/projects', builder: (_, _) => const Text('home')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...fakeOverrides(server, secrets: secrets, settings: settings),
          qrScannerProvider.overrideWithValue(scanner),
        ],
        child: MaterialApp.router(
          theme: buildTixTheme(Brightness.light),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pair.connect')));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      '/connect?flow=$pairingFlowKey',
    );
    expect(secrets.values, isEmpty);
    await tester.enterText(
      find.byKey(const Key('connect.code')),
      FakeTix.goodCode,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(secrets.values.keys.single, startsWith('session.'));
  });
}
