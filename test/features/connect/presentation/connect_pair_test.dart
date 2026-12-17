// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/app.dart';
import 'package:tix_mobile/src/core/config/config.dart';
import 'package:tix_mobile/src/core/platform/deep_links.dart';
import 'package:tix_mobile/src/core/platform/qr_scanner.dart';
import 'package:tix_mobile/src/core/platform/share_intake.dart';
import 'package:tix_mobile/src/features/connect/presentation/connect_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_pairing.dart';
import '../../../helpers/fake_qr.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

void main() {
  const shares = MethodChannel('tix/share-pair-test');
  const links = MethodChannel('tix/links-pair-test');
  const link = 'tix://pair?v=1&server=tix.example&tenant=default&code=K7QX';
  late FakeTix server;
  Map<String, String>? shared;
  String? launched;
  late DeepLinkIntake intake;

  TestDefaultBinaryMessenger messenger() =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    server = FakeTix();
    shared = null;
    launched = null;
    messenger()
      ..setMockMethodCallHandler(shares, (call) async {
        final s = shared;
        shared = null;
        return s;
      })
      ..setMockMethodCallHandler(links, (call) async {
        final l = launched;
        launched = null;
        return l;
      });
    intake = DeepLinkIntake(links);
    addTearDown(() {
      intake.dispose();
      messenger()
        ..setMockMethodCallHandler(shares, null)
        ..setMockMethodCallHandler(links, null);
    });
  });

  Future<ProviderContainer> pump(
    WidgetTester tester,
    ConnectScreen screen, {
    Size size = phone,
    bool settle = true,
  }) => pumpScreen(
    tester,
    screen,
    size: size,
    settle: settle,
    overrides: [
      ...fakeOverrides(server),
      shareIntakeProvider.overrideWithValue(ShareIntake(shares)),
      deepLinkIntakeProvider.overrideWithValue(intake),
    ],
  );

  for (final (name, size) in [('compact', phone), ('expanded', desktop)]) {
    testWidgets('$name: first run offers Scan QR code', (tester) async {
      await pump(tester, const ConnectScreen(), size: size);
      final scan = find.byKey(const Key('connect.scanQr'));
      expect(
        find.descendant(of: scan, matching: find.text('Scan QR code')),
        findsOneWidget,
      );
      await tester.ensureVisible(scan);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(find.text('route:/pair'), findsOneWidget);
    });
  }

  testWidgets('adding another server offers it too', (tester) async {
    await pump(tester, const ConnectScreen(adding: true));
    expect(find.byKey(const Key('connect.scanQr')), findsOneWidget);
  });

  testWidgets('signing in again to a saved connection does not', (
    tester,
  ) async {
    final stores = signInStores(server);
    await pumpScreen(
      tester,
      const ConnectScreen(connectionId: 's1'),
      overrides: [
        ...fakeOverrides(
          server,
          settings: stores.settings,
          secrets: stores.secrets,
        ),
        shareIntakeProvider.overrideWithValue(ShareIntake(shares)),
        deepLinkIntakeProvider.overrideWithValue(intake),
      ],
    );
    expect(find.byKey(const Key('connect.scanQr')), findsNothing);
  });

  testWidgets('a shared pairing link opens the pairing screen', (tester) async {
    shared = {'text': link, 'subject': ''};
    await pump(tester, const ConnectScreen(), settle: false);
    await tester.pumpAndSettle();
    expect(find.text('route:/pair'), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('the link that launched the app is taken while signed out', (
    tester,
  ) async {
    launched = link;
    final got = <Uri>[];
    intake.pairings.listen(got.add);
    await pump(tester, const ConnectScreen());
    await tester.pumpAndSettle();
    expect(got, [Uri.parse(link)]);
    expect(server.requests, isEmpty);
  });

  group('a tix:// pairing link from outside the app', () {
    const camera =
        'tix://pair?v=1&server=https%3A%2F%2Ftix.example&tenant=default'
        '&code=K7QX-93PD';
    late FakePairing pairing;

    setUp(() {
      pairing = FakePairing.on(server);
      pairing.codes['K7QX-93PD'] = FakePairingCode(tenant: 'default');
    });

    Finder inConfirm(Finder f) =>
        find.descendant(of: find.byKey(const Key('pair.confirm')), matching: f);

    Future<void> pumpApp(
      WidgetTester tester, {
      ({MemoryKeyValueStore settings, MemorySecretStore secrets})? stores,
    }) async {
      await setSize(tester, phone);
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            ...fakeOverrides(
              server,
              settings: stores?.settings,
              secrets: stores?.secrets,
            ),
            shareIntakeProvider.overrideWithValue(ShareIntake(shares)),
            deepLinkIntakeProvider.overrideWithValue(intake),
            qrScannerProvider.overrideWithValue(FakeQrScanner()),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> opened(WidgetTester tester) async {
      await messenger().handlePlatformMessage(
        links.name,
        links.codec.encodeMethodCall(const MethodCall('opened')),
        (_) {},
      );
      await tester.pumpAndSettle();
    }

    void expectConfirmOnly(WidgetTester tester) {
      expect(server.requestsTo('/api/v1/auth/pair'), isEmpty);
      expect(pairing.codes['K7QX-93PD']!.used, isFalse);
      expect(
        tester.widget<Text>(inConfirm(find.byKey(const Key('pair.server')))),
        isA<Text>().having((t) => t.data, 'data', 'https://tix.example'),
      );
      expect(
        tester.widget<Text>(inConfirm(find.byKey(const Key('pair.tenant')))),
        isA<Text>().having((t) => t.data, 'data', 'default'),
      );
    }

    testWidgets('that launched the app asks to confirm and sends nothing', (
      tester,
    ) async {
      launched = camera;
      await pumpApp(tester);
      expectConfirmOnly(tester);
      await tester.tap(inConfirm(find.byKey(const Key('pair.connect'))));
      await tester.pumpAndSettle();
      expect(pairing.minted, ['paired-1']);
    });

    testWidgets('opened while signed in asks to confirm and sends nothing', (
      tester,
    ) async {
      await pumpApp(tester, stores: signedInStores());
      expect(find.byKey(const Key('pair.confirm')), findsNothing);
      launched = camera;
      await opened(tester);
      expectConfirmOnly(tester);
      await tester.tap(inConfirm(find.byKey(const Key('pair.cancel'))));
      await tester.pumpAndSettle();
      expect(server.requestsTo('/api/v1/auth/pair'), isEmpty);
      expect(pairing.minted, isEmpty);
    });
  });
}
