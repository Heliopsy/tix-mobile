// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/features/shell/presentation/context_switcher.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

void main() {
  late FakeTix server;
  late ({MemoryKeyValueStore settings, MemorySecretStore secrets}) stores;

  setUp(() {
    server = FakeTix()
      ..tenants['acme'] = (name: 'Acme', host: '')
      ..tenants['own'] = (name: 'Own', host: 'own.example');
    stores = signInStores(server, tenants: ['default', 'acme', 'own']);
    final instances =
        jsonDecode(stores.settings.values['instances']!) as List<dynamic>;
    final connections =
        jsonDecode(stores.settings.values['connections']!) as List<dynamic>;
    instances.add({
      'id': 'i2',
      'name': 'Home',
      'kind': 'remote',
      'base_url': 'https://home.example',
      'created_at': '2026-11-01T00:00:00.000Z',
    });
    connections.add({
      'id': 't2',
      'instance_id': 'i2',
      'kind': 'token',
      'handle': 'ana',
      'tenant_key': 'default',
      'tenant_name': 'Default',
      'created_at': '2026-11-01T00:00:00.000Z',
    });
    stores.settings.values['instances'] = jsonEncode(instances);
    stores.settings.values['connections'] = jsonEncode(connections);
    stores.settings.values['context.recent'] = jsonEncode([
      {'connection_id': 's1', 'tenant_key': 'default'},
      {'connection_id': 't2', 'tenant_key': 'default'},
    ]);
    stores.secrets.values['token.t2'] = 'tok';
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    Widget button = const ContextSwitcherButton(),
    Size size = phone,
  }) => pumpScreen(
    tester,
    Scaffold(body: const SizedBox.expand(), bottomNavigationBar: button),
    size: size,
    overrides: fakeOverrides(
      server,
      settings: stores.settings,
      secrets: stores.secrets,
    ),
  );

  Future<void> open(WidgetTester tester) async {
    final title = find.byKey(const Key('switcher.title'));
    await tester.tap(
      title.evaluate().isEmpty ? find.byKey(const Key('switcher.open')) : title,
    );
    await tester.pumpAndSettle();
  }

  Finder inSheet(Finder f) =>
      find.descendant(of: find.byKey(const Key('switcher.sheet')), matching: f);

  testWidgets('shows Instance › Tenant and the handle', (tester) async {
    await pump(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('switcher.title'))).data,
      'Work › Default',
    );
    expect(find.text('@ana'), findsOneWidget);
  });

  testWidgets('lists recent contexts first, then every instance', (
    tester,
  ) async {
    await pump(tester);
    await open(tester);
    expect(inSheet(find.text('Recent')), findsOneWidget);
    expect(find.byKey(const Key('switcher.recent.s1.default')), findsOneWidget);
    expect(find.byKey(const Key('switcher.recent.t2.default')), findsOneWidget);
    expect(find.byKey(const Key('switcher.entry.s1.acme')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('switcher.recent.s1.default')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('switcher.entry.s1.own')),
        matching: find.text('Served at own.example'),
      ),
      findsOneWidget,
    );
    final recentY = tester
        .getTopLeft(find.byKey(const Key('switcher.recent.t2.default')))
        .dy;
    final groupY = tester
        .getTopLeft(find.byKey(const Key('switcher.entry.s1.acme')))
        .dy;
    expect(recentY, lessThan(groupY));
  });

  testWidgets('picking a recent context switches to it', (tester) async {
    final c = await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.recent.t2.default')));
    await tester.pumpAndSettle();
    expect(c.read(sessionControllerProvider).value!.connection.id, 't2');
    expect(
      tester.widget<Text>(find.byKey(const Key('switcher.title'))).data,
      'Home › Default',
    );
  });

  testWidgets('a refused connection is marked and opens reconnect', (
    tester,
  ) async {
    final connections =
        jsonDecode(stores.settings.values['connections']!) as List<dynamic>;
    (connections.last as Map<String, dynamic>)['refused_at'] =
        '2026-11-20T00:00:00.000Z';
    stores.settings.values['connections'] = jsonEncode(connections);
    final c = await pump(tester);
    await open(tester);
    Finder inEntry(String key, Finder f) =>
        find.descendant(of: find.byKey(Key(key)), matching: f);
    expect(
      inEntry('switcher.entry.t2.default', find.text('Token refused')),
      findsOneWidget,
    );
    expect(
      inEntry('switcher.entry.t2.default', find.byKey(const Key('refused.t2'))),
      findsOneWidget,
    );
    expect(
      inEntry(
        'switcher.recent.s1.default',
        find.byKey(const Key('refused.s1')),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('switcher.entry.t2.default')));
    await tester.pumpAndSettle();
    expect(find.text('route:/connect?connection=t2'), findsOneWidget);
    expect(c.read(sessionControllerProvider).value!.connection.id, 's1');
  });

  testWidgets('picking another tenant switches the session', (tester) async {
    final c = await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.entry.s1.acme')));
    await tester.pumpAndSettle();
    expect(
      c.read(sessionControllerProvider).value!.connection.tenantKey,
      'acme',
    );
    expect(server.requestsTo('/auth/switch'), hasLength(1));
    expect(
      tester.widget<Text>(find.byKey(const Key('switcher.title'))).data,
      'Work › Acme',
    );
  });

  testWidgets('a switch that needs a code asks for one', (tester) async {
    server.switchNeedsCode.add('acme');
    final c = await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.entry.s1.acme')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('code.field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('code.field')),
      FakeTix.goodCode,
    );
    await tester.tap(find.byKey(const Key('code.ok')));
    await tester.pumpAndSettle();
    expect(
      c.read(sessionControllerProvider).value!.connection.tenantKey,
      'acme',
    );
  });

  testWidgets('cancelling the code stays put', (tester) async {
    server.switchNeedsCode.add('acme');
    final c = await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.entry.s1.acme')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      c.read(sessionControllerProvider).value!.connection.tenantKey,
      'default',
    );
  });

  testWidgets('a failed switch is reported', (tester) async {
    await pump(tester);
    await open(tester);
    server.override = FakeResponse(403, envelope('forbidden', 'no'));
    await tester.tap(find.byKey(const Key('switcher.entry.s1.acme')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(
          'Your role, or this token, does not allow that here.',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a tenant at its own address opens add-instance', (tester) async {
    await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.entry.s1.own')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'route:/connect?url=https%3A%2F%2Fown.example&email=ana%40example.com',
      ),
      findsOneWidget,
    );
    expect(server.requestsTo('/auth/switch'), isEmpty);
  });

  testWidgets('manage and add lead to their screens', (tester) async {
    await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.manage')));
    await tester.pumpAndSettle();
    expect(find.text('route:/settings/instances'), findsOneWidget);
  });

  testWidgets('opens from the bottom edge on a phone', (tester) async {
    await pump(tester);
    await open(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('opens as a dialog in a wide window', (tester) async {
    await pump(
      tester,
      size: desktop,
      button: const ContextSwitcherButton(rail: true, extended: true),
    );
    await open(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byKey(const Key('switcher.sheet')),
      ),
      findsOneWidget,
    );
    await tester.tap(inSheet(find.byKey(const Key('switcher.entry.s1.acme'))));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('add leads to connect', (tester) async {
    await pump(tester);
    await open(tester);
    await tester.tap(find.byKey(const Key('switcher.add')));
    await tester.pumpAndSettle();
    expect(find.text('route:/connect?add=1'), findsOneWidget);
  });

  testWidgets('a narrow rail shows the tenant under the icon', (tester) async {
    await pump(
      tester,
      size: const Size(700, 800),
      button: const ContextSwitcherButton(rail: true),
    );
    expect(find.byType(Tooltip), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    await open(tester);
    expect(find.byKey(const Key('switcher.sheet')), findsOneWidget);
  });

  testWidgets('a wide rail shows the full title', (tester) async {
    await pump(
      tester,
      size: desktop,
      button: const ContextSwitcherButton(rail: true, extended: true),
    );
    expect(find.byKey(const Key('switcher.title')), findsOneWidget);
  });

  testWidgets('signed out it draws nothing', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(bottomNavigationBar: ContextSwitcherButton()),
      overrides: fakeOverrides(server),
    );
    expect(find.byKey(const Key('switcher.open')), findsNothing);
  });

  group('tenant icons', () {
    final png = Uint8List.fromList(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9Q'
        'DwADhgGAWjR9awAAAABJRU5ErkJggg==',
      ),
    );

    Finder inEntry(String key, Finder f) =>
        find.descendant(of: find.byKey(Key(key)), matching: f);

    bool asked(String path) => server.requests.any((r) => r.uri.path == path);

    testWidgets('rows wear each tenant icon, the rest their monogram', (
      tester,
    ) async {
      server.tenantIcons['acme'] = {'icon_name': 'rocket'};
      await pump(tester);
      await open(tester);
      expect(
        inEntry(
          'switcher.entry.s1.acme',
          find.byIcon(Icons.rocket_launch_outlined),
        ),
        findsOneWidget,
      );
      expect(inEntry('switcher.entry.s1.own', find.text('OW')), findsOneWidget);
      expect(find.byKey(const Key('switcher.mark')), findsNothing);
    });

    testWidgets('the button wears the active tenant icon', (tester) async {
      server.tenantIcons['default'] = {'icon': '🚀'};
      await pump(tester);
      expect(
        find.descendant(
          of: find.byKey(const Key('switcher.mark')),
          matching: find.text('🚀'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an image is read with the active session only', (
      tester,
    ) async {
      server
        ..tenantIcons['acme'] = {'icon_image': 'd1'}
        ..tenantIconImages['acme'] = png;
      final connections =
          jsonDecode(stores.settings.values['connections']!) as List<dynamic>;
      (connections.last as Map<String, dynamic>)['tenant_icon'] = {
        'icon_image': 'd2',
      };
      stores.settings.values['connections'] = jsonEncode(connections);
      await pump(tester);
      await open(tester);
      expect(asked('/api/v1/tenants/acme/icon'), isTrue);
      expect(
        inEntry('switcher.entry.s1.acme', find.byType(Image)),
        findsOneWidget,
      );
      expect(
        inEntry('switcher.entry.t2.default', find.text('DE')),
        findsOneWidget,
        reason: 'another connection keeps its monogram',
      );
      expect(asked('/api/v1/tenants/default/icon'), isFalse);
    });
  });
}
