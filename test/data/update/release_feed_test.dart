// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/update/release.dart';
import 'package:tix_mobile/src/data/update/release_feed.dart';

import '../../helpers/fake_tix.dart';
import '../../helpers/stores.dart';

const Map<String, Object?> _release = {
  'tag_name': 'v0.30.0',
  'html_url': 'https://github.com/heliopsy/tix-mobile/releases/tag/v0.30.0',
  'draft': false,
  'prerelease': false,
  'body': 'long release notes that the cache does not need',
  'assets': [
    {
      'name': 'tix-mobile-0.30.0-linux-x64.tar.gz',
      'browser_download_url': 'https://github.com/heliopsy/tix-mobile/releases/download/v0.30.0/tix-mobile-0.30.0-linux-x64.tar.gz',
      'size': 1234,
      'uploader': {'login': 'release-bot'},
    },
  ],
};

Matcher _fails(UpdateErrorKind kind) =>
    throwsA(isA<UpdateException>().having((e) => e.kind, 'kind', kind));

void main() {
  late MemoryKeyValueStore cache;
  var now = DateTime.utc(2026, 12, 18, 12);

  setUp(() {
    cache = MemoryKeyValueStore();
    now = DateTime.utc(2026, 12, 18, 12);
  });

  GitHubReleaseFeed feed(FakeAdapter adapter) => GitHubReleaseFeed(
    dio: Dio()..httpClientAdapter = adapter,
    cache: cache,
    now: () => now,
  );

  test('reads the latest release and remembers its ETag', () async {
    final adapter = FakeAdapter(
      (_) => const FakeResponse(200, _release, 'application/json', {
        'etag': 'W/"abc"',
      }),
    );
    final r = await feed(adapter).latest();
    expect(r!.version, const ReleaseVersion(0, 30, 0));
    expect(adapter.requests.single.headers['If-None-Match'], isNull);
    expect(cache.values['update.github.etag'], 'W/"abc"');
    expect(cache.values['update.github.release'], isNot(contains('uploader')));
  });

  test('asks with the ETag and reuses the release on 304', () async {
    var calls = 0;
    final adapter = FakeAdapter(
      (_) => calls++ == 0
          ? const FakeResponse(200, _release, 'application/json', {
              'etag': 'W/"abc"',
            })
          : const FakeResponse(304, ''),
    );
    final f = feed(adapter);
    await f.latest();
    final again = await f.latest();
    expect(adapter.requests.last.headers['If-None-Match'], 'W/"abc"');
    expect(again!.version, const ReleaseVersion(0, 30, 0));
    expect(again.assets.single.name, 'tix-mobile-0.30.0-linux-x64.tar.gz');
    expect(again.assets.single.size, 1234);
  });

  test('a 403 with no requests left is a rate limit until the reset', () async {
    final reset = DateTime.utc(2026, 12, 18, 12, 40);
    final adapter = FakeAdapter(
      (_) => FakeResponse(
        403,
        {'message': 'API rate limit exceeded'},
        'application/json',
        {
          'x-ratelimit-remaining': '0',
          'x-ratelimit-reset': '${reset.millisecondsSinceEpoch ~/ 1000}',
        },
      ),
    );
    await expectLater(
      feed(adapter).latest(),
      throwsA(
        isA<UpdateException>()
            .having((e) => e.kind, 'kind', UpdateErrorKind.rateLimited)
            .having((e) => e.retryAt, 'retryAt', reset),
      ),
    );
  });

  test('a 429 with Retry-After is a rate limit for that long', () async {
    final adapter = FakeAdapter(
      (_) => const FakeResponse(429, '', 'text/plain', {'retry-after': '90'}),
    );
    await expectLater(
      feed(adapter).latest(),
      throwsA(
        isA<UpdateException>().having(
          (e) => e.retryAt,
          'retryAt',
          now.add(const Duration(seconds: 90)),
        ),
      ),
    );
  });

  test('backs off until the reset, then asks again', () async {
    var limited = true;
    final adapter = FakeAdapter(
      (_) => limited
          ? const FakeResponse(429, '', 'text/plain', {'retry-after': '600'})
          : const FakeResponse(200, _release, 'application/json', {
              'etag': 'W/"abc"',
            }),
    );
    final f = feed(adapter);
    await expectLater(f.latest(), _fails(UpdateErrorKind.rateLimited));
    now = now.add(const Duration(minutes: 5));
    await expectLater(f.latest(), _fails(UpdateErrorKind.rateLimited));
    expect(adapter.requests, hasLength(1));
    limited = false;
    now = now.add(const Duration(minutes: 6));
    expect(await f.latest(), isNotNull);
    expect(adapter.requests, hasLength(2));
    expect(cache.values['update.github.retryAt'], isNull);
  });

  test('a 403 that is not a rate limit is an HTTP error', () async {
    final adapter = FakeAdapter(
      (_) => const FakeResponse(403, {'message': 'Forbidden'}),
    );
    await expectLater(
      feed(adapter).latest(),
      throwsA(
        isA<UpdateException>()
            .having((e) => e.kind, 'kind', UpdateErrorKind.http)
            .having((e) => e.status, 'status', 403),
      ),
    );
  });

  test('a server error is an HTTP error, not a network one', () async {
    final adapter = FakeAdapter((_) => const FakeResponse(502, 'bad gateway'));
    await expectLater(feed(adapter).latest(), _fails(UpdateErrorKind.http));
  });

  test('no release yet is null and forgets the cache', () async {
    cache.values['update.github.etag'] = 'W/"old"';
    cache.values['update.github.release'] = '{}';
    final adapter = FakeAdapter((_) => const FakeResponse(404, {}));
    expect(await feed(adapter).latest(), isNull);
    expect(cache.values, isEmpty);
  });

  test('an unreachable GitHub is a network failure', () async {
    final adapter = FakeAdapter(
      (o) => throw DioException.connectionError(
        requestOptions: o,
        reason: 'offline',
      ),
    );
    await expectLater(feed(adapter).latest(), _fails(UpdateErrorKind.network));
  });
}
