// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/repositories/avatar_repository.dart';

import '../../helpers/fake_tix.dart';
import '../../helpers/pictures.dart';

void main() {
  late FakeTix server;
  late AvatarRepository repo;

  List<RequestOptions> pictureReads() => [
    for (final r in server.adapter.requests)
      if (r.method == 'GET' && r.uri.path.endsWith('/avatar')) r,
  ];

  setUp(() {
    server = FakeTix();
    server.actors['a1']!['avatar_image'] = 'd1';
    server.avatars['a1'] = pngBytes;
    repo = AvatarRepository(
      server.factory('https://tix.example', const BearerCredential('tok')),
    );
  });

  test('reads a picture with the connection token and no tag', () async {
    final bytes = await repo.image('a1');
    expect(bytes, pngBytes);
    final read = pictureReads().single;
    expect(read.uri.path, '/api/v1/actors/a1/avatar');
    expect(read.headers['Authorization'], 'Bearer tok');
    expect(read.headers.containsKey('If-None-Match'), isFalse);
  });

  test('an unchanged picture is asked for by its tag and kept', () async {
    final first = await repo.image('a1');
    final again = await repo.image('a1');
    final reads = pictureReads();
    expect(reads, hasLength(2));
    expect(reads.last.headers['If-None-Match'], '"d1"');
    expect(identical(again, first), isTrue);
  });

  test('a changed picture is read again in full', () async {
    await repo.image('a1');
    final other = base64Decode(base64Encode(pngBytes.reversed.toList()));
    server.actors['a1']!['avatar_image'] = 'd2';
    server.avatars['a1'] = other;
    expect(await repo.image('a1'), other);
  });

  test('a missing picture is a typed not found', () async {
    await expectLater(
      repo.image('me'),
      throwsA(
        isA<TixException>().having(
          (e) => e.kind,
          'kind',
          TixErrorKind.notFound,
        ),
      ),
    );
  });

  test(
    'setting sends the file as tix takes it and returns the actor',
    () async {
      final actor = await repo.set(
        '~',
        name: 'me.png',
        contentType: 'image/png',
        data: base64Encode(pngBytes),
      );
      final put = server.adapter.requests.last;
      expect(put.method, 'PUT');
      expect(put.uri.path, '/api/v1/actors/~/avatar');
      expect(server.avatarUploads.single, {
        'name': 'me.png',
        'content_type': 'image/png',
        'data': base64Encode(pngBytes),
      });
      expect(actor.avatarImage, isNotEmpty);
      expect(server.avatars['me'], pngBytes);
    },
  );

  test('a refusal is tix\'s invalid with its message', () async {
    server.avatarRefusal = 'a picture may be at most 1 MiB';
    await expectLater(
      repo.set('~', name: 'big.png', contentType: 'image/png', data: 'AAAA'),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.invalid)
            .having((e) => e.message, 'message', contains('1 MiB')),
      ),
    );
  });

  test('removing sends DELETE to the actor\'s picture', () async {
    await repo.remove('a1');
    final del = server.adapter.requests.last;
    expect(del.method, 'DELETE');
    expect(del.uri.path, '/api/v1/actors/a1/avatar');
    expect(server.avatars.containsKey('a1'), isFalse);
  });
}
