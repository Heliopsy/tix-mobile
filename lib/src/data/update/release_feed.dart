// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:tix_mobile/src/core/storage/stores.dart';
import 'package:tix_mobile/src/data/update/release.dart';

/// Why an update could not be checked, verified or installed.
enum UpdateErrorKind {
  /// The release source could not be reached.
  network,

  /// GitHub is limiting requests from this network until
  /// [UpdateException.retryAt].
  rateLimited,

  /// GitHub answered with an unexpected HTTP status,
  /// [UpdateException.status].
  http,

  /// The release has no archive for this system.
  noAsset,

  /// No key is pinned, the release has no signature, or the signature or a
  /// checksum does not match.
  unverified,

  /// The archive could not be unpacked or the install could not be swapped.
  install,
}

/// A failed update step.
class UpdateException implements Exception {
  /// A failure of [kind], with [detail] for the log.
  const UpdateException(
    this.kind, [
    this.detail = '',
    this.retryAt,
    this.status,
  ]);

  /// What went wrong.
  final UpdateErrorKind kind;

  /// What the step saw, for the log only.
  final String detail;

  /// When a rate-limited check may be tried again.
  final DateTime? retryAt;

  /// The HTTP status of an [UpdateErrorKind.http] failure.
  final int? status;

  @override
  String toString() => 'UpdateException(${kind.name}): $detail';
}

/// Whether [url] is an HTTPS download from GitHub: a release asset on
/// `github.com` or the `*.githubusercontent.com` host it redirects to.
bool trustedReleaseUrl(Uri url) =>
    url.scheme == 'https' &&
    (url.host == 'github.com' || url.host.endsWith('.githubusercontent.com'));

/// Where releases are published.
abstract interface class ReleaseFeed {
  /// The latest published release, null when there is none.
  Future<Release?> latest();

  /// The whole of a small file such as `SHA256SUMS`.
  Future<List<int>> bytes(Uri url);

  /// Downloads [url] into [to], reporting the share received so far.
  Future<void> download(
    Uri url,
    File to, {
    void Function(double progress)? onProgress,
  });
}

/// [ReleaseFeed] over GitHub's REST API for one repository. It marshals and
/// nothing else: which release counts and whether it can be trusted is
/// decided by the caller.
///
/// The unauthenticated API allows 60 requests an hour per IP address, shared
/// by everything on the network. With a [cache], the feed asks with the ETag
/// of the last answer, which GitHub does not count when it answers 304, and
/// stops asking until the reset time once GitHub says the limit is spent.
class GitHubReleaseFeed implements ReleaseFeed {
  /// Reads releases of [repo] (`owner/name`), remembering the last answer
  /// and any rate limit in [cache], with [now] as the clock.
  GitHubReleaseFeed({
    this.repo = 'heliopsy/tix-mobile',
    Dio? dio,
    this.cache,
    this.now = DateTime.now,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(minutes: 5),
               headers: {'User-Agent': 'tix-mobile'},
             ),
           );

  /// The repository, `owner/name`.
  final String repo;

  /// Where the last answer, its ETag and any rate limit are kept.
  final KeyValueStore? cache;

  /// The clock.
  final DateTime Function() now;

  final Dio _dio;

  static const _etagKey = 'update.github.etag';
  static const _releaseKey = 'update.github.release';
  static const _retryAtKey = 'update.github.retryAt';

  /// How long to wait when GitHub limits requests without saying until
  /// when, as its documentation asks.
  static const fallbackRetry = Duration(minutes: 1);

  @override
  Future<Release?> latest() async {
    final store = cache;
    final at = now();
    final retryAt = DateTime.tryParse(store?.read(_retryAtKey) ?? '');
    if (retryAt != null && at.isBefore(retryAt)) {
      throw UpdateException(
        UpdateErrorKind.rateLimited,
        'backing off until $retryAt',
        retryAt,
      );
    }
    final etag = store?.read(_etagKey);
    final cached = _storedRelease();
    final Response<String> r;
    try {
      r = await _dio.get<String>(
        'https://api.github.com/repos/$repo/releases/latest',
        options: Options(
          headers: {
            'Accept': 'application/vnd.github+json',
            'X-GitHub-Api-Version': '2022-11-28',
            if (etag != null && cached != null) 'If-None-Match': etag,
          },
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw UpdateException(UpdateErrorKind.network, e.message ?? '$e');
    }
    final status = r.statusCode ?? 0;
    if (status == 304 && cached != null) {
      return Release.fromJson(cached);
    }
    if (rateLimitedUntil(status, r.headers, at) case final until?) {
      await store?.write(_retryAtKey, until.toUtc().toIso8601String());
      throw UpdateException(
        UpdateErrorKind.rateLimited,
        'HTTP $status, limited until $until',
        until,
      );
    }
    if (status == 404) {
      await _forget();
      return null;
    }
    final data = status == 200 ? _json(r.data) : null;
    if (data == null) {
      throw UpdateException(
        UpdateErrorKind.http,
        'HTTP $status from the releases API',
        null,
        status,
      );
    }
    await _remember(r.headers.value('etag'), data);
    return Release.fromJson(data);
  }

  Map<String, Object?>? _storedRelease() => _json(cache?.read(_releaseKey));

  static Map<String, Object?>? _json(String? text) {
    if (text == null || text.isEmpty) return null;
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _remember(String? etag, Map<String, Object?> data) async {
    final store = cache;
    if (store == null) return;
    await store.delete(_retryAtKey);
    if (etag == null) {
      await _forget();
      return;
    }
    await store.write(_releaseKey, jsonEncode(releaseCacheJson(data)));
    await store.write(_etagKey, etag);
  }

  Future<void> _forget() async {
    await cache?.delete(_etagKey);
    await cache?.delete(_releaseKey);
    await cache?.delete(_retryAtKey);
  }

  static void _landed(Response<Object?> r) {
    if (!trustedReleaseUrl(r.realUri)) {
      throw UpdateException(
        UpdateErrorKind.unverified,
        'redirected to ${r.realUri}, not a GitHub HTTPS download',
      );
    }
  }

  @override
  Future<List<int>> bytes(Uri url) async {
    try {
      final r = await _dio.getUri<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      _landed(r);
      return r.data ?? const [];
    } on DioException catch (e) {
      throw UpdateException(UpdateErrorKind.network, e.message ?? '$e');
    }
  }

  @override
  Future<void> download(
    Uri url,
    File to, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final r = await _dio.downloadUri(
        url,
        to.path,
        onReceiveProgress: (got, total) {
          if (total > 0) onProgress?.call(got / total);
        },
      );
      _landed(r);
    } on DioException catch (e) {
      throw UpdateException(UpdateErrorKind.network, e.message ?? '$e');
    }
  }
}

/// When GitHub's answer of [status] with [headers], received at [now], says
/// requests are limited until; null when it is not a rate limit. A 429, or a
/// 403 with no requests remaining or a `Retry-After`, is one.
DateTime? rateLimitedUntil(int status, Headers headers, DateTime now) {
  if (status != 403 && status != 429) return null;
  final retryAfter = int.tryParse(headers.value('retry-after') ?? '');
  final remaining = headers.value('x-ratelimit-remaining');
  final reset = int.tryParse(headers.value('x-ratelimit-reset') ?? '');
  if (status == 403 && retryAfter == null && remaining != '0') return null;
  if (retryAfter != null) return now.add(Duration(seconds: retryAfter));
  if (remaining == '0' && reset != null) {
    final at = DateTime.fromMillisecondsSinceEpoch(reset * 1000, isUtc: true);
    if (at.isAfter(now)) return at;
  }
  return now.add(GitHubReleaseFeed.fallbackRetry);
}

/// The part of GitHub's release JSON that [Release.fromJson] reads, small
/// enough to keep in preferences.
Map<String, Object?> releaseCacheJson(Map<String, Object?> json) => {
  'tag_name': json['tag_name'],
  'html_url': json['html_url'],
  'draft': json['draft'],
  'prerelease': json['prerelease'],
  'assets': [
    for (final a in (json['assets'] as List<Object?>?) ?? const [])
      if (a is Map<String, Object?>)
        {
          'name': a['name'],
          'browser_download_url': a['browser_download_url'],
          'size': a['size'],
        },
  ],
};
