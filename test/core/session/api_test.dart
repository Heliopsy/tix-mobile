// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/session/api.dart';
import 'package:tix_mobile/src/core/storage/providers.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/repositories/settings_repository.dart';

import '../../helpers/container.dart';
import '../../helpers/fake_tix.dart';
import '../../helpers/stores.dart';

void main() {
  late FakeTix server;
  late MemoryKeyValueStore store;
  late TixApi api;

  String? sentLanguage() =>
      server.requests.last.headers['Accept-Language'] as String?;

  setUp(() {
    server = FakeTix();
    store = MemoryKeyValueStore();
    final c = makeContainer([
      keyValueStoreProvider.overrideWithValue(store),
      tixClientFactoryProvider.overrideWithValue(server.factory),
    ]);
    api = c.read(tixApiFactoryProvider)(
      'https://tix.example',
      const BearerCredential('tok'),
    );
  });

  test('requests ask for the language picked in settings', () async {
    await SettingsRepository(store).setLanguageCode('bg');
    await api.identity.whoami();
    expect(sentLanguage(), 'bg');
  });

  test('a built client follows a later switch of language', () async {
    await SettingsRepository(store).setLanguageCode('de');
    await api.identity.whoami();
    expect(sentLanguage(), 'de');

    await SettingsRepository(store).setLanguageCode('fr');
    await api.identity.whoami();
    expect(sentLanguage(), 'fr');
  });

  test('with no choice, requests ask for the system language', () async {
    await api.identity.whoami();
    expect(
      sentLanguage(),
      appLanguage(null, PlatformDispatcher.instance.locales),
    );
  });

  test('a client without a credential asks for the language too', () async {
    await SettingsRepository(store).setLanguageCode('bg');
    final c = makeContainer([
      keyValueStoreProvider.overrideWithValue(store),
      tixClientFactoryProvider.overrideWithValue(server.factory),
    ]);
    await c
        .read(tixApiFactoryProvider)('https://tix.example', null)
        .server
        .health();
    expect(sentLanguage(), 'bg');
  });

  group('appLanguage', () {
    test('the choice wins over the system', () {
      expect(appLanguage('bg', const [Locale('de')]), 'bg');
    });

    test('the first system language the app speaks', () {
      expect(appLanguage(null, const [Locale('es'), Locale('fr', 'CA')]), 'fr');
    });

    test('English when the app speaks none of them', () {
      expect(appLanguage(null, const [Locale('es')]), 'en');
      expect(appLanguage('xx', const [Locale('de')]), 'en');
    });
  });
}
