// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/platform/attachments.dart';
import 'package:tix_mobile/src/features/people/presentation/actor_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/attachments.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/pictures.dart';

void main() {
  late FakeTix server;
  late FakeAttachments files;

  setUp(() {
    server = FakeTix();
    files = FakeAttachments();
    server.routes.add((o, path, _) {
      if (o.method != 'GET') return null;
      switch (path) {
        case '/api/v1/actors/raj' || '/api/v1/actors/a1':
          return FakeResponse(200, server.actors['a1']);
        case '/api/v1/actors/me':
          return FakeResponse(200, server.actors['me']);
        case '/api/v1/tokens':
          return const FakeResponse(200, {
            'items': [
              {
                'id': 't1',
                'actor_id': 'a1',
                'name': 'ci',
                'scopes': ['task:read'],
              },
            ],
          });
        case '/api/v1/ssh-keys':
          return const FakeResponse(200, {
            'items': [
              {'id': 'k1', 'label': 'laptop', 'fingerprint': 'SHA256:abc'},
            ],
          });
        case '/api/v1/audit':
          return const FakeResponse(200, {
            'items': [
              {
                'seq': 7,
                'action': 'task.update',
                'actor_id': 'a1',
                'subject_type': 'task',
                'subject_id': 'infra-1',
              },
            ],
          });
      }
      return null;
    });
  });

  Future<void> reveal(WidgetTester tester, Finder target) =>
      tester.scrollUntilVisible(
        target,
        300,
        scrollable: find
            .descendant(
              of: find.byType(ListView).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );

  Future<void> pump(
    WidgetTester tester, {
    String actor = 'raj',
    Size size = phone,
  }) {
    final stores = signedInStores();
    return pumpScreen(
      tester,
      ActorScreen(actorRef: actor),
      size: size,
      overrides: [
        ...fakeOverrides(
          server,
          settings: stores.settings,
          secrets: stores.secrets,
        ),
        files.asOverride,
      ],
    );
  }

  for (final MapEntry(key: width, value: size) in widths.entries) {
    testWidgets('$width: who it is, its tasks, credentials and activity', (
      tester,
    ) async {
      await pump(tester, size: size);
      expect(find.byKey(const Key('actor.handle')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('actor.id')),
          matching: find.text('a1'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('actor.self')), findsNothing);
      expect(find.byKey(const Key('actor.task.infra-1')), findsOneWidget);
      await reveal(tester, find.byKey(const Key('actor.audit.7')));
      expect(find.byKey(const Key('actor.token.t1')), findsOneWidget);
      expect(find.byKey(const Key('actor.key.k1')), findsOneWidget);
      expect(
        server.requestsTo('/api/v1/audit').last.uri.queryParameters,
        containsPair('limit', '20'),
      );
      expect(server.requestsTo('/api/v1/tokens').single.uri.queryParameters, {
        'actor_id': 'a1',
      });
    });
  }

  testWidgets('without token:admin or audit:read nothing of either is asked', (
    tester,
  ) async {
    server.identity = {
      'scopes': ['task:read'],
    };
    await pump(tester);
    await reveal(tester, find.byKey(const Key('actor.recent.denied')));
    expect(find.byKey(const Key('actor.tokens')), findsNothing);
    expect(find.byKey(const Key('actor.keys')), findsNothing);
    expect(server.requestsTo('/api/v1/tokens'), isEmpty);
    expect(server.requestsTo('/api/v1/ssh-keys'), isEmpty);
    expect(server.requestsTo('/api/v1/audit'), isEmpty);
  });

  testWidgets('the reader is told it is them', (tester) async {
    await pump(tester, actor: 'me');
    expect(find.byKey(const Key('actor.self')), findsOneWidget);
    await tester.tap(find.byKey(const Key('actor.profile')));
    await tester.pumpAndSettle();
    expect(find.text('route:/settings/account'), findsOneWidget);
  });

  testWidgets('an unknown actor shows the error with Retry', (tester) async {
    server.failures['GET /api/v1/actors/raj'] = FakeResponse(
      404,
      envelope('not_found', 'actor "raj"'),
    );
    await pump(tester);
    expect(find.byType(ErrorState), findsOneWidget);
  });

  group('pictures', () {
    setUp(() {
      server.actors['bot'] = {'id': 'bot', 'handle': 'atlas', 'kind': 'agent'};
    });

    testWidgets('an actor with a picture wears it', (tester) async {
      server.actors['a1']!['avatar_image'] = 'd1';
      server.avatars['a1'] = pngBytes;
      await pump(tester);
      await settleImages(tester);
      expect(
        drawsPicture(tester, find.byKey(const Key('actor.avatar'))),
        isTrue,
      );
    });

    testWidgets('an agent without a picture keeps its glyph', (tester) async {
      await pump(tester, actor: 'bot');
      await settleImages(tester);
      final avatar = find.byKey(const Key('actor.avatar'));
      expect(drawsPicture(tester, avatar), isFalse);
      expect(
        find.descendant(
          of: avatar,
          matching: find.byIcon(Icons.smart_toy_outlined),
        ),
        findsOneWidget,
      );
    });

    for (final MapEntry(key: width, value: size) in widths.entries) {
      testWidgets('$width: an admin gives an agent a picture', (tester) async {
        server.identity = {
          'scopes': ['user:admin', 'task:read'],
        };
        files.image = PickedFile(
          name: 'logo.webp',
          bytes: pngBytes,
          mimeType: 'image/webp',
        );
        await pump(tester, actor: 'bot', size: size);
        final choose = find.byKey(const Key('avatar.choose'));
        await tester.ensureVisible(choose);
        await tester.pumpAndSettle();
        await tester.tap(choose);
        await settleImages(tester);
        final put = server.adapter.requests.lastWhere((r) => r.method == 'PUT');
        expect(put.uri.path, '/api/v1/actors/bot/avatar');
        expect(server.avatarUploads.single['content_type'], 'image/webp');
        expect(server.avatars['bot'], pngBytes);
        expect(
          drawsPicture(tester, find.byKey(const Key('actor.avatar'))),
          isTrue,
        );
      });
    }

    testWidgets('a member sees no picture controls for somebody else', (
      tester,
    ) async {
      server.identity = {
        'scopes': ['task:read', 'task:write'],
      };
      await pump(tester, actor: 'bot');
      expect(find.byKey(const Key('actor.avatar')), findsOneWidget);
      expect(find.byKey(const Key('avatar.section')), findsNothing);
      expect(find.byKey(const Key('avatar.choose')), findsNothing);
    });

    testWidgets('a member changes their own picture from their actor screen', (
      tester,
    ) async {
      server.identity = {
        'scopes': ['task:read'],
      };
      await pump(tester, actor: 'me');
      expect(find.byKey(const Key('avatar.section')), findsOneWidget);
    });
  });

  group('visibility', () {
    final sent = <Map<String, dynamic>>[];

    setUp(() {
      sent.clear();
      server.actors['bot'] = {
        'id': 'bot',
        'handle': 'atlas',
        'kind': 'agent',
        'owner_id': 'me',
        'visibility': 'claimable',
      };
      server.routes.add((o, path, _) {
        if (o.method == 'GET' && path == '/api/v1/actors/bot') {
          return FakeResponse(200, server.actors['bot']);
        }
        if (o.method == 'PUT' && path == '/api/v1/actors/bot/visibility') {
          final body = o.data as Map<String, dynamic>;
          sent.add(body);
          server.actors['bot']!['visibility'] = body['visibility'];
          return FakeResponse(200, server.actors['bot']);
        }
        return null;
      });
    });

    testWidgets('is not drawn while agent-visibility is off', (tester) async {
      await pump(tester, actor: 'bot');
      expect(find.byKey(const Key('actor.visibility')), findsNothing);
    });

    testWidgets('its owner sets it', (tester) async {
      server.identity = {
        'scopes': ['*'],
        'features': ['agent-visibility'],
      };
      await pump(tester, actor: 'bot');
      await reveal(tester, find.byKey(const Key('actor.visibility')));
      await tester.tap(find.text('assigned only'));
      await tester.pumpAndSettle();
      expect(sent, [
        {'visibility': 'assigned'},
      ]);
      expect(find.text('Visibility saved'), findsOneWidget);
    });

    testWidgets('anybody else reads it', (tester) async {
      server.identity = {
        'scopes': ['*'],
        'features': ['agent-visibility'],
      };
      server.actors['bot']!['owner_id'] = 'a1';
      await pump(tester, actor: 'bot');
      await reveal(tester, find.byKey(const Key('actor.visibility')));
      expect(
        find.descendant(
          of: find.byKey(const Key('actor.visibility.value')),
          matching: find.text('claimable only'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('actor.visibility.choices')), findsNothing);
    });
  });
}
