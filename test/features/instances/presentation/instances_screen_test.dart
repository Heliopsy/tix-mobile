// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/session/local.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/local/in_place.dart';
import 'package:tix_mobile/src/data/local/local_engine.dart';
import 'package:tix_mobile/src/features/instances/presentation/instances_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_local_access.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

void main() {
  late FakeTix server;
  late ({MemoryKeyValueStore settings, MemorySecretStore secrets}) stores;

  setUp(() {
    server = FakeTix()..tenants['acme'] = (name: 'Acme', host: '');
    stores = signInStores(server, tenants: ['default', 'acme']);
    final connections =
        jsonDecode(stores.settings.values['connections']!) as List<dynamic>;
    final instances =
        jsonDecode(stores.settings.values['instances']!) as List<dynamic>..add({
          'id': 'i2',
          'name': 'Laptop',
          'kind': 'local',
          'db_path': '/home/ana/tix.db',
          'created_at': '2026-11-01T00:00:00.000Z',
        });
    connections
      ..add({
        'id': 't1',
        'instance_id': 'i1',
        'kind': 'token',
        'label': 'CI bot',
        'handle': 'ci',
        'tenant_key': 'acme',
        'tenant_name': 'Acme',
        'created_at': '2026-11-01T00:00:00.000Z',
      })
      ..add({
        'id': 'l1',
        'instance_id': 'i2',
        'kind': 'token',
        'tenant_key': 'default',
        'created_at': '2026-11-01T00:00:00.000Z',
      });
    stores.settings.values['instances'] = jsonEncode(instances);
    stores.settings.values['connections'] = jsonEncode(connections);
    stores.secrets.values['token.t1'] = 'tok-acme';
    stores.secrets.values['token.l1'] = 'local';
    server.tokens['tok-acme'] = 'acme';
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    Size size = phone,
    FakeFilePicking? files,
    LocalTixEngine? engine,
    FakeLocalFileAccess? access,
  }) => pumpScreen(
    tester,
    const InstancesScreen(),
    size: size,
    overrides: fakeOverrides(
      server,
      settings: stores.settings,
      secrets: stores.secrets,
      files: files,
      engine: engine,
      access: access,
    ),
  );

  void useInPlace() {
    final instances =
        jsonDecode(stores.settings.values['instances']!) as List<dynamic>;
    (instances.last as Map<String, dynamic>)['in_place'] = true;
    stores.settings.values['instances'] = jsonEncode(instances);
  }

  Finder inEngine(String id, Finder f) =>
      find.descendant(of: find.byKey(Key('instances.engine.$id')), matching: f);

  Finder inConnection(String id, Finder f) => find.descendant(
    of: find.byKey(Key('instances.connection.$id')),
    matching: f,
  );

  Future<void> menu(WidgetTester tester, String key, String item) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: width, value: size) in widths.entries) {
    testWidgets('$width: every instance with its connections', (tester) async {
      await pump(tester, size: size);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('https://tix.example'), findsOneWidget);
      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('/home/ana/tix.db'), findsOneWidget);
      expect(
        inConnection('s1', find.text('Default · ana@example.com · Switchable')),
        findsOneWidget,
      );
      expect(
        inConnection('s1', find.byIcon(Icons.check_circle)),
        findsOneWidget,
      );
      expect(
        inConnection('t1', find.text('Acme · @ci · Token · Pinned')),
        findsOneWidget,
      );
      expect(inConnection('t1', find.text('CI bot')), findsOneWidget);
      expect(inConnection('t1', find.byIcon(Icons.key)), findsOneWidget);
    });
  }

  testWidgets('no instances says so', (tester) async {
    await pumpScreen(
      tester,
      const InstancesScreen(),
      overrides: fakeOverrides(server),
    );
    expect(find.text('No instances yet.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('instances.add')));
    await tester.pumpAndSettle();
    expect(find.text('route:/connect?add=1'), findsOneWidget);
  });

  testWidgets('tapping a connection makes it active', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('instances.connection.t1')));
    await tester.pumpAndSettle();
    expect(c.read(sessionControllerProvider).value!.connection.id, 't1');
    expect(inConnection('t1', find.byIcon(Icons.check_circle)), findsOneWidget);
    await menu(tester, 'instances.connection.s1.menu', 'Use');
    expect(c.read(sessionControllerProvider).value!.connection.id, 's1');
  });

  testWidgets('a sign-in can be pinned and made switchable again', (
    tester,
  ) async {
    final c = await pump(tester);
    await menu(tester, 'instances.connection.s1.menu', 'Pin to current tenant');
    expect(c.read(sessionControllerProvider).value!.connection.pinned, isTrue);
    expect(inConnection('s1', find.textContaining('Pinned')), findsOneWidget);
    await menu(tester, 'instances.connection.s1.menu', 'Make switchable');
    expect(c.read(sessionControllerProvider).value!.connection.pinned, isFalse);
  });

  testWidgets('a token offers no pin and no sign-in', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('instances.connection.t1.menu')));
    await tester.pumpAndSettle();
    expect(find.text('Sign in again'), findsNothing);
    expect(find.text('Pin to current tenant'), findsNothing);
    expect(find.text('Remove connection'), findsOneWidget);
  });

  group('a refused connection', () {
    void refuse(String id) {
      final connections =
          jsonDecode(stores.settings.values['connections']!) as List<dynamic>;
      for (final c in connections.cast<Map<String, dynamic>>()) {
        if (c['id'] == id) c['refused_at'] = '2026-11-20T00:00:00.000Z';
      }
      stores.settings.values['connections'] = jsonEncode(connections);
    }

    void addSignedOut() {
      final connections =
          jsonDecode(stores.settings.values['connections']!) as List<dynamic>
            ..add({
              'id': 's2',
              'instance_id': 'i1',
              'kind': 'sign_in',
              'email': 'bo@example.com',
              'tenant_key': 'default',
              'created_at': '2026-11-01T00:00:00.000Z',
            });
      stores.settings.values['connections'] = jsonEncode(connections);
    }

    Finder mark(String id) => inConnection(id, find.byKey(Key('refused.$id')));

    testWidgets('a refused token says so, with a label', (tester) async {
      refuse('t1');
      final semantics = tester.ensureSemantics();
      await pump(tester);
      expect(inConnection('t1', find.text('Token refused')), findsOneWidget);
      expect(
        inConnection('t1', find.byIcon(Icons.warning_amber_rounded)),
        findsOneWidget,
      );
      expect(
        tester
            .getSemantics(find.byKey(const Key('instances.connection.t1')))
            .label,
        contains('Needs attention: Token refused'),
      );
      semantics.dispose();
    });

    testWidgets('a sign-in the server signed out says so', (tester) async {
      addSignedOut();
      await pump(tester);
      expect(
        inConnection('s2', find.text('Signed out, sign in again')),
        findsOneWidget,
      );
      expect(mark('s2'), findsOneWidget);
    });

    testWidgets('a healthy connection has no mark', (tester) async {
      refuse('t1');
      addSignedOut();
      await pump(tester);
      expect(mark('s1'), findsNothing);
      expect(mark('l1'), findsNothing);
      expect(
        inConnection('s1', find.byIcon(Icons.warning_amber_rounded)),
        findsNothing,
      );
      expect(inConnection('s1', find.textContaining('refused')), findsNothing);
    });

    testWidgets('a tap opens reconnect instead of switching', (tester) async {
      refuse('t1');
      final c = await pump(tester);
      await tester.tap(find.byKey(const Key('instances.connection.t1')));
      await tester.pumpAndSettle();
      expect(find.text('route:/connect?connection=t1'), findsOneWidget);
      expect(c.read(sessionControllerProvider).value!.connection.id, 's1');
    });

    testWidgets('its menu offers sign in again', (tester) async {
      refuse('t1');
      await pump(tester);
      await menu(tester, 'instances.connection.t1.menu', 'Sign in again');
      expect(find.text('route:/connect?connection=t1'), findsOneWidget);
    });

    testWidgets('the mark goes once a new token is saved', (tester) async {
      refuse('t1');
      final c = await pump(tester);
      expect(mark('t1'), findsOneWidget);
      server.tokens['fresh'] = 'acme';
      final saving = c
          .read(sessionControllerProvider.notifier)
          .connect(url: '', token: 'fresh', replacing: 't1');
      await tester.pumpAndSettle();
      await saving;
      await tester.pumpAndSettle();
      expect(c.read(sessionControllerProvider).value!.connection.id, 't1');
      expect(find.byKey(const Key('instances.connection.t1')), findsOneWidget);
      expect(mark('t1'), findsNothing);
      expect(inConnection('t1', find.text('Token refused')), findsNothing);
    });
  });

  testWidgets('sign in again and add a connection lead to connect', (
    tester,
  ) async {
    await pump(tester);
    await menu(tester, 'instances.connection.s1.menu', 'Sign in again');
    expect(find.text('route:/connect?connection=s1'), findsOneWidget);
  });

  testWidgets('add a connection, or a tenant for a local one', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('instances.instance.i2.menu')));
    await tester.pumpAndSettle();
    expect(find.text('Open a tenant'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await menu(tester, 'instances.instance.i1.menu', 'Add a connection');
    expect(find.text('route:/connect?instance=i1'), findsOneWidget);
  });

  testWidgets('a copy kept in the app says so and can be exported', (
    tester,
  ) async {
    final files = FakeFilePicking(desktop: false);
    await pump(tester, files: files);
    expect(
      find.descendant(
        of: find.byKey(const Key('instances.instance.i2')),
        matching: find.text('Copy kept in the app · /home/ana/tix.db'),
      ),
      findsOneWidget,
    );
    await menu(tester, 'instances.instance.i2.menu', 'Export database…');
    expect(files.exports, ['/home/ana/tix.db']);
    expect(find.text('Database exported.'), findsOneWidget);
  });

  testWidgets('a file used in place offers no export', (tester) async {
    final files = FakeFilePicking();
    await pump(tester, files: files);
    expect(find.text('/home/ana/tix.db'), findsOneWidget);
    await tester.tap(find.byKey(const Key('instances.instance.i2.menu')));
    await tester.pumpAndSettle();
    expect(find.text('Export database…'), findsNothing);
  });

  testWidgets('a local engine shows its state and stops', (tester) async {
    final engine = InMemoryLocalTixEngine(existing: ['/home/ana/tix.db']);
    final c = await pump(tester, engine: engine);
    expect(inEngine('i2', find.text('Stopped')), findsOneWidget);
    expect(find.byKey(const Key('instances.engine.i2.stop')), findsNothing);
    final instance = c.read(instancesRepositoryProvider).instance('i2')!;
    final h = await c.read(localEnginesProvider).ensure(instance);
    await tester.pumpAndSettle();
    expect(
      inEngine('i2', find.text('Running at ${Uri.parse(h.baseUrl).authority}')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('instances.engine.i2.stop')));
    await tester.pumpAndSettle();
    expect(engine.running, isEmpty);
    expect(
      inEngine('i2', find.text('Stopped, starts again when needed')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('instances.engine.i2.stop')), findsNothing);
  });

  testWidgets('a file used in place says so, offers no export on a phone, '
      'and names conflict copies', (tester) async {
    useInPlace();
    final engine = InMemoryLocalTixEngine(existing: ['/home/ana/tix.db']);
    final access = FakeLocalFileAccess()
      ..found = const SyncFindings(conflicts: ['tix (1).db']);
    final c = await pump(
      tester,
      engine: engine,
      access: access,
      files: FakeFilePicking(desktop: false),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('instances.instance.i2')),
        matching: find.text('Used in place · /home/ana/tix.db'),
      ),
      findsOneWidget,
    );
    final instance = c.read(instancesRepositoryProvider).instance('i2')!;
    await c.read(localEnginesProvider).ensure(instance);
    await tester.pumpAndSettle();
    expect(inEngine('i2', find.textContaining('tix (1).db')), findsOneWidget);
    await tester.tap(find.byKey(const Key('instances.instance.i2.menu')));
    await tester.pumpAndSettle();
    expect(find.text('Export database…'), findsNothing);
  });

  testWidgets('a cancelled export says nothing', (tester) async {
    final files = FakeFilePicking(desktop: false, exported: false);
    await pump(tester, files: files);
    await menu(tester, 'instances.instance.i2.menu', 'Export database…');
    expect(files.exports, ['/home/ana/tix.db']);
    expect(find.text('Database exported.'), findsNothing);
  });

  testWidgets('removing a connection asks first', (tester) async {
    await pump(tester);
    await menu(tester, 'instances.connection.t1.menu', 'Remove connection');
    expect(find.textContaining('This forgets CI bot'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(stores.secrets.values.containsKey('token.t1'), isTrue);
    await menu(tester, 'instances.connection.t1.menu', 'Remove connection');
    await tester.tap(find.byKey(const Key('confirm.ok')));
    await tester.pumpAndSettle();
    expect(stores.secrets.values.containsKey('token.t1'), isFalse);
    expect(find.byKey(const Key('instances.connection.t1')), findsNothing);
  });

  testWidgets('removing an instance forgets all its connections', (
    tester,
  ) async {
    final c = await pump(tester);
    final session = stores.secrets.values['session.s1']!;
    await menu(tester, 'instances.instance.i1.menu', 'Remove instance');
    expect(find.textContaining('This forgets Work'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm.ok')));
    await tester.pumpAndSettle();
    expect(find.text('Work'), findsNothing);
    expect(stores.secrets.values.keys, ['token.l1']);
    expect(server.sessions.containsKey(session), isFalse);
    expect(c.read(sessionControllerProvider).value!.instance.id, 'i2');
  });

  group('rename', () {
    Finder inInstance(String id, Finder f) => find.descendant(
      of: find.byKey(Key('instances.instance.$id')),
      matching: f,
    );

    String field(WidgetTester tester) => tester
        .widget<TextField>(find.byKey(const Key('rename.name')))
        .controller!
        .text;

    bool saveEnabled(WidgetTester tester) =>
        tester
            .widget<TixButton>(find.byKey(const Key('rename.save')))
            .onPressed !=
        null;

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const Key('rename.name')), text);
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('rename.save')));
      await tester.pumpAndSettle();
    }

    for (final MapEntry(key: width, value: size) in widths.entries) {
      testWidgets('$width: the active server takes its new name', (
        tester,
      ) async {
        final c = await pump(tester, size: size);
        await menu(tester, 'instances.instance.i1.menu', 'Rename');
        expect(find.text('Rename instance'), findsOneWidget);
        expect(field(tester), 'Work');
        await type(tester, '  Office  ');
        await save(tester);
        expect(find.byKey(const Key('rename.name')), findsNothing);
        expect(inInstance('i1', find.text('Office')), findsOneWidget);
        expect(inInstance('i1', find.text('Work')), findsNothing);
        final session = c.read(sessionControllerProvider).value!;
        expect(session.instance.name, 'Office');
        expect(session.connection.id, 's1');
        expect(
          jsonDecode(stores.settings.values['instances']!),
          contains(containsPair('name', 'Office')),
        );
      });

      testWidgets('$width: clearing a label shows the handle', (tester) async {
        await pump(tester, size: size);
        await menu(tester, 'instances.connection.t1.menu', 'Rename');
        expect(find.text('Rename connection'), findsOneWidget);
        expect(field(tester), 'CI bot');
        expect(find.text('Leave it empty to show @ci.'), findsOneWidget);
        await type(tester, '');
        expect(saveEnabled(tester), isTrue);
        await save(tester);
        expect(inConnection('t1', find.text('@ci')), findsOneWidget);
        expect(inConnection('t1', find.text('CI bot')), findsNothing);
      });
    }

    testWidgets('a local server may take a remote one\'s name', (tester) async {
      await pump(tester);
      await menu(tester, 'instances.instance.i2.menu', 'Rename');
      expect(field(tester), 'Laptop');
      await type(tester, 'Work');
      await save(tester);
      expect(inInstance('i1', find.text('Work')), findsOneWidget);
      expect(inInstance('i2', find.text('Work')), findsOneWidget);
    });

    testWidgets('an empty name cannot be saved', (tester) async {
      final c = await pump(tester);
      await menu(tester, 'instances.instance.i1.menu', 'Rename');
      await type(tester, '   ');
      expect(find.text('Enter a name.'), findsOneWidget);
      expect(saveEnabled(tester), isFalse);
      await tester.tap(find.byKey(const Key('rename.cancel')));
      await tester.pumpAndSettle();
      expect(inInstance('i1', find.text('Work')), findsOneWidget);
      expect(c.read(sessionControllerProvider).value!.instance.name, 'Work');
    });

    testWidgets('a sign-in can be labelled', (tester) async {
      await pump(tester);
      await menu(tester, 'instances.connection.s1.menu', 'Rename');
      expect(field(tester), '');
      await type(tester, 'Personal');
      await save(tester);
      expect(inConnection('s1', find.text('Personal')), findsOneWidget);
    });

    testWidgets('the palette renames each instance', (tester) async {
      final c = await pump(tester, size: desktop);
      final rename = [
        for (final cmd in c.read(commandRegistryProvider).commands)
          if (cmd.id.startsWith('instances.rename.')) cmd,
      ];
      expect(rename.map((cmd) => cmd.label), ['Rename Work', 'Rename Laptop']);
      rename.last.run();
      await tester.pumpAndSettle();
      expect(field(tester), 'Laptop');
    });

    testWidgets('the sheet fits at twice the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester);
      await menu(tester, 'instances.connection.t1.menu', 'Rename');
      await type(tester, 'x' * 81);
      expect(find.text('Use at most 80 characters.'), findsOneWidget);
      expect(saveEnabled(tester), isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
