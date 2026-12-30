// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dio/dio.dart';

import 'fake_tix.dart';

/// Webhooks, external sync, retention, housekeeping, the trash listing and
/// the audit log on a [FakeTix], answered as tix answers them.
class FakeIntegrations {
  /// Installs the routes on [server].
  FakeIntegrations(this.server) {
    server.routes.add(_handle);
  }

  /// The server the routes answer on.
  final FakeTix server;

  /// Webhook endpoints, as listed: never with their secret.
  final webhooks = <Map<String, Object?>>[];

  /// The secret each endpoint was last saved with, by id.
  final secrets = <String, String>{};

  /// The delivery log, newest first.
  final deliveries = <Map<String, Object?>>[];

  /// Deliveries queued again, by id.
  final redelivered = <String>[];

  /// Endpoints sent a test event, by id.
  final pinged = <String>[];

  /// What the endpoint answers a test event with: the delivery status, the
  /// HTTP status and the error.
  ({String status, int code, String error}) pingAnswer = (
    status: 'delivered',
    code: 200,
    error: '',
  );

  /// Trashed tasks deleted for good, by ref.
  final purged = <String>[];

  /// Sync sources.
  final sources = <Map<String, Object?>>[];

  /// The credentials each source was saved with, by name.
  final credentials = <String, Map<String, Object?>>{};

  /// What a sync run answers.
  Map<String, Object?> runResult = {
    'source': 'jira-main',
    'system': 'jira',
    'created': {'task': 3},
    'updated': {'task': 1},
    'skipped': {'task': 7},
    'warnings': <String>[],
  };

  /// Sync runs asked for: the body of each.
  final runs = <Map<String, dynamic>>[];

  /// Audit entries, newest first.
  final audit = <Map<String, Object?>>[];

  /// What `GET /audit/facets` answers.
  Map<String, Object?> facets = {...defaultFacets};

  /// The facets a fresh fake answers with.
  static const Map<String, Object?> defaultFacets = {
    'kinds': [
      {
        'type': 'task',
        'label': 'Tasks',
        'noun': 'a task',
        'actions': ['task.create', 'task.update'],
      },
      {
        'type': 'session',
        'label': 'Sign-in sessions',
        'noun': 'a session',
        'actions': ['user.login'],
      },
      {
        'type': 'api_token',
        'label': 'API tokens',
        'noun': 'an API token',
        'actions': ['token.create'],
      },
      {
        'type': 'webhook',
        'label': 'Webhooks',
        'noun': 'a webhook',
        'actions': ['webhook.ping'],
      },
    ],
    'actions': [
      {
        'value': 'task.create',
        'label': 'Task created',
        'kinds': ['task'],
      },
      {
        'value': 'task.update',
        'label': 'Task updated',
        'kinds': ['task'],
      },
      {
        'value': 'user.login',
        'label': 'Signed in',
        'kinds': ['session'],
      },
      {
        'value': 'token.create',
        'label': 'Token created',
        'kinds': ['api_token'],
      },
      {
        'value': 'webhook.ping',
        'label': 'Webhook ping',
        'kinds': ['webhook'],
      },
    ],
    'vias': [
      {'value': 'web', 'label': 'Web'},
      {'value': 'ssh', 'label': 'SSH'},
      {'value': 'sync', 'label': 'Sync'},
      {'value': 'system', 'label': 'System'},
      {'value': 'import', 'label': 'Import'},
    ],
    'sources': [
      {'value': 'api', 'label': 'API'},
    ],
    'tokens': ['ci-bot'],
    'actors': [
      {'id': 'me', 'name': 'ana', 'handle': 'ana', 'kind': 'user'},
      {'id': 'a1', 'name': 'raj', 'handle': 'raj', 'kind': 'user'},
    ],
  };

  /// Whether [entry] passes the activity filter term [term], as tix reads
  /// the few keys tests use; null for a term tix refuses, with why.
  (bool, FakeResponse?) _keeps(Map<String, Object?> entry, String term) {
    final negated = term.startsWith('-');
    final body = negated ? term.substring(1) : term;
    final cut = body.indexOf(':');
    final key = cut < 0 ? '' : body.substring(0, cut);
    final value = (cut < 0 ? body : body.substring(cut + 1)).replaceAll(
      '"',
      '',
    );
    final display = entry['display'] as Map<String, Object?>?;
    final project = (display?['project'] as Map?)?['key'] as String?;
    bool hit;
    switch (key) {
      case '':
      case 'text':
        hit = '$entry'.toLowerCase().contains(value.toLowerCase());
      case 'actor':
        final id = value == 'me' ? 'me' : value.replaceFirst('@', '');
        final handle = server.actors[entry['actor_id']]?['handle'];
        hit = entry['actor_id'] == id || handle == id;
      case 'kind':
        hit = entry['subject_type'] == value;
      case 'action':
        hit = value.endsWith('*')
            ? '${entry['action']}'.startsWith(
                value.substring(0, value.length - 1),
              )
            : entry['action'] == value;
      case 'via':
        hit = (entry['via'] as Map?)?['kind'] == value;
      case 'token':
        hit = (entry['via'] as Map?)?['token_name'] == value;
      case 'project':
        if (!server.projects.any(
          (p) => '${p['key']}'.toLowerCase() == value.toLowerCase(),
        )) {
          return (
            false,
            FakeResponse(
              404,
              envelope('not_found', 'project "$value" not found'),
            ),
          );
        }
        hit = project?.toLowerCase() == value.toLowerCase();
      case 'task':
        hit = (display?['task'] as Map?)?['ref'] == value;
      case 'since':
      case 'until':
        hit = true;
      default:
        return (false, _invalid('unknown activity filter key "$key"'));
    }
    return (hit != negated, null);
  }

  /// The retention policy.
  Map<String, Object?> retention = {
    'tenant_id': 'id-default',
    'events': '720h0m0s',
    'audit_entries': '8760h0m0s',
    'webhook_deliveries': '720h0m0s',
  };

  /// Prune requests: whether each was a dry run.
  final prunes = <bool>[];

  /// The tenant's housekeeping rules, in days; null is off.
  final rules = <String, int?>{'done': null, 'cancelled': null, 'trash': null};

  /// Whether the trash is off, which pauses housekeeping.
  bool paused = false;

  /// Housekeeping runs: whether each was a dry run.
  final housekeepingRuns = <bool>[];

  var _ids = 0;

  Map<String, Object?> _page(List<Map<String, Object?>> rows, String? cursor) {
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + server.pageSize).clamp(0, rows.length);
    return {
      'items': rows.sublist(start, end),
      'next_cursor': end < rows.length ? '$end' : '',
    };
  }

  FakeResponse _invalid(String message) =>
      FakeResponse(400, envelope('invalid', message));

  Map<String, Object?> _housekeeping() => {
    'tenant': rules,
    'effective': {for (final e in rules.entries) e.key: e.value ?? 0},
    'paused': paused,
    'pending': {'done': 4, 'cancelled': 1, 'trash': 2},
  };

  FakeResponse? _handle(RequestOptions o, String path, FakeCaller caller) {
    final q = o.uri.queryParametersAll;
    String? one(String k) => o.uri.queryParameters[k];
    final body = o.data is Map<String, dynamic>
        ? o.data as Map<String, dynamic>
        : const <String, dynamic>{};
    final s = path.split('/').skip(3).toList();
    switch ((o.method, s)) {
      case ('GET', ['tasks']) when one('trashed') == 'true':
        return FakeResponse(
          200,
          _page(server.trash.values.toList(), one('cursor')),
        );
      case ('GET', ['webhooks']):
        return FakeResponse(200, {'items': webhooks});
      case ('PUT', ['webhooks']):
        final url = (body['url'] as String?) ?? '';
        if (!url.startsWith('https://')) {
          return _invalid('webhook url "$url" must use https');
        }
        final given = body['id'] as String?;
        final id = given ?? 'wh${++_ids}';
        final secret = body['secret'] as String?;
        final generated = given == null && secret == null
            ? 'whsec-generated-${_ids.toString().padLeft(4, '0')}'
            : null;
        if (secret ?? generated case final kept?) secrets[id] = kept;
        final endpoint = {
          'id': id,
          'url': url,
          'event_types': body['event_types'] ?? <String>[],
          'active': body['active'] ?? false,
          'created_at': '2026-11-01T10:00:00Z',
        };
        webhooks
          ..removeWhere((e) => e['id'] == id)
          ..add(endpoint);
        return FakeResponse(200, {...endpoint, 'secret': ?generated});
      case ('POST', ['webhooks', final id, 'ping']):
        final endpoint = webhooks.where((e) => e['id'] == id).firstOrNull;
        if (endpoint == null) {
          return FakeResponse(404, envelope('not_found', 'webhook "$id"'));
        }
        if (endpoint['active'] != true) {
          return FakeResponse(
            412,
            envelope('precondition_failed', 'webhook "$id" is inactive'),
          );
        }
        pinged.add(id);
        final delivery = {
          ...deliveryJson(
            'ping${pinged.length}',
            endpoint: id,
            status: pingAnswer.status,
            code: pingAnswer.code,
            error: pingAnswer.error,
            attempts: pingAnswer.status == 'pending' ? 0 : 1,
          ),
          'event_seq': 99,
        };
        deliveries.insert(0, delivery);
        return FakeResponse(200, delivery);
      case ('DELETE', ['tasks', final ref, 'trash']):
        if (server.trash.remove(ref) == null) {
          return server.task(ref) == null
              ? FakeResponse(404, envelope('not_found', 'task "$ref"'))
              : FakeResponse(
                  412,
                  envelope('precondition_failed', 'task "$ref" is not trashed'),
                );
        }
        purged.add(ref);
        return const FakeResponse(204);
      case ('DELETE', ['webhooks', final id]):
        if (!webhooks.any((e) => e['id'] == id)) {
          return FakeResponse(404, envelope('not_found', 'webhook "$id"'));
        }
        webhooks.removeWhere((e) => e['id'] == id);
        return const FakeResponse(204);
      case ('GET', ['webhooks', 'deliveries']):
        final rows = [
          for (final d in deliveries)
            if ((one('endpoint_id') == null ||
                    d['endpoint_id'] == one('endpoint_id')) &&
                (q['status'] == null || q['status']!.contains(d['status'])))
              d,
        ];
        return FakeResponse(200, _page(rows, one('cursor')));
      case ('POST', ['webhooks', 'deliveries', final id, 'redeliver']):
        redelivered.add(id);
        for (final d in deliveries) {
          if (d['id'] == id) d['status'] = 'pending';
        }
        return const FakeResponse(204);
      case ('GET', ['sync', 'sources']):
        return FakeResponse(200, {'items': sources});
      case ('PUT', ['sync', 'sources']):
        final config = (body['config'] as Map?) ?? const {};
        if (config['file'] != null) {
          return _invalid(
            'this server does not read a file named by a tenant; upload '
            'the document instead',
          );
        }
        final name = body['name'] as String? ?? '';
        final secret = {
          for (final k in ['token', 'user', 'password'])
            if (body[k] != null) k: body[k],
        };
        final stored = secret.isNotEmpty
            ? secret
            : (credentials[name] ?? const <String, Object?>{});
        final source = {
          'id': body['check'] == true ? '' : (body['id'] ?? 'src${++_ids}'),
          'name': name,
          'system': body['system'],
          'config': config,
          'mapping': body['mapping'] ?? '',
          'credentials': [
            for (final MapEntry(:key, :value) in stored.entries)
              {
                'name': key,
                'hint': (value! as String).length > 8
                    ? (value as String).substring(value.length - 4)
                    : '',
              },
          ],
          'resolved': {
            'mapping': {'from': body['mapping'] == null ? 'missing' : 'stored'},
            'credentials': {'from': stored.isEmpty ? 'missing' : 'stored'},
            'settings': [
              for (final MapEntry(:key, :value) in config.entries)
                {'key': key, 'from': 'stored', 'value': value},
            ],
            'missing': [
              if (body['mapping'] == null) 'a mapping document',
              if (stored.isEmpty) 'credentials',
            ],
          },
        };
        if (body['check'] == true) return FakeResponse(200, source);
        if (secret.isNotEmpty) credentials[name] = secret;
        sources
          ..removeWhere((x) => x['id'] == source['id'])
          ..add(source);
        return FakeResponse(200, source);
      case ('DELETE', ['sync', 'sources', final id]):
        sources.removeWhere((x) => x['id'] == id);
        return const FakeResponse(204);
      case ('POST', ['sync', 'run']):
        runs.add(body);
        return FakeResponse(200, {
          ...runResult,
          'dry_run': body['dry_run'] ?? false,
        });
      case ('GET', ['audit', 'facets']):
        return FakeResponse(200, facets);
      case ('GET', ['audit']) when one('filter') != null:
        final terms = one('filter')!.split(' ').where((t) => t.isNotEmpty);
        final kept = <Map<String, Object?>>[];
        for (final e in audit) {
          var keep = true;
          for (final t in terms) {
            final (hit, refused) = _keeps(e, t);
            if (refused != null) return refused;
            keep = keep && hit;
          }
          if (keep) kept.add(e);
        }
        if (audit.isEmpty) {
          for (final t in terms) {
            final (_, refused) = _keeps(const {}, t);
            if (refused != null) return refused;
          }
        }
        return FakeResponse(200, _page(kept, one('cursor')));
      case ('GET', ['audit']):
        bool any(String key, Object? value) =>
            q[key] == null || q[key]!.contains(value);
        final text = one('text')?.toLowerCase();
        final rows = [
          for (final e in audit)
            if (any('action', e['action']) &&
                any('actor_id', e['actor_id']) &&
                any('source', e['source']) &&
                any('via', (e['via'] as Map?)?['kind']) &&
                any('token', (e['via'] as Map?)?['token_name']) &&
                (one('subject_type') == null ||
                    e['subject_type'] == one('subject_type')) &&
                (text == null ||
                    '${e['action']} ${e['subject_type']} ${e['after']}'
                        .toLowerCase()
                        .contains(text)))
              e,
        ];
        return FakeResponse(200, _page(rows, one('cursor')));
      case ('GET', ['retention']):
        return FakeResponse(200, retention);
      case ('PUT', ['retention']):
        for (final k in ['events', 'audit_entries', 'webhook_deliveries']) {
          final v = body[k] as String?;
          if (v == null) continue;
          if (!RegExp(r'^\d+h$').hasMatch(v)) {
            return _invalid('retention $k "$v" is not a duration');
          }
          retention[k] = '${v}0m0s';
        }
        return FakeResponse(200, retention);
      case ('POST', ['prune']):
        final dry = body['dry_run'] == true;
        prunes.add(dry);
        return FakeResponse(200, {
          'events': 172,
          'audit_entries': 3,
          'webhook_deliveries': 0,
          'retained_for_subscribers': dry ? 0 : 5,
          'dry_run': dry,
        });
      case ('GET', ['housekeeping']):
        return FakeResponse(200, _housekeeping());
      case ('PUT', ['housekeeping']):
        for (final k in ['done', 'cancelled', 'trash']) {
          final v = body[k] as String?;
          if (v == null || v.isEmpty) continue;
          if (v == 'off') {
            rules[k] = null;
          } else {
            final days = int.tryParse(v.replaceFirst(RegExp(r'd$'), ''));
            if (days == null) return _invalid('housekeeping $k "$v"');
            rules[k] = days;
          }
        }
        return FakeResponse(200, _housekeeping());
      case ('POST', ['housekeeping', 'run']):
        final dry = body['dry_run'] == true;
        housekeepingRuns.add(dry);
        return FakeResponse(200, {
          'dry_run': dry,
          'paused': paused,
          'done': paused ? 0 : 4,
          'cancelled': paused ? 0 : 1,
          'trash': paused ? 0 : 2,
        });
    }
    return null;
  }
}

/// An audit entry as tix lists it.
Map<String, Object?> auditJson(
  int seq, {
  String action = 'task.create',
  String subjectType = 'task',
  String subjectId = 'infra-1',
  String actor = 'me',
  String source = 'api',
  String via = 'web',
  String token = '',
  Object? before,
  Object? after,
  String taskId = '',
  Map<String, Object?>? display,
  String? at,
}) => {
  'seq': seq,
  'tenant_id': 'id-default',
  'actor_id': actor,
  'action': action,
  'subject_type': subjectType,
  'subject_id': subjectId,
  'source': source,
  'via': {
    'kind': via,
    if (token.isNotEmpty) 'token_name': token,
    if (token.isNotEmpty) 'token_id': 'tok-$token',
  },
  'before': ?before,
  'after': ?after,
  if (taskId.isNotEmpty) 'task_id': taskId,
  'display': ?display,
  'occurred_at': at ?? '2026-11-01T0${seq % 10}:00:00Z',
};

/// The run block tix adds to an entry's display with `fold=true`.
Map<String, Object?> runJson(
  int firstSeq,
  int lastSeq,
  String summary, {
  int? count,
}) => {
  'count': count ?? lastSeq - firstSeq + 1,
  'first_seq': firstSeq,
  'last_seq': lastSeq,
  'summary': summary,
};

/// The display block tix adds to an audit entry with `display=true`.
Map<String, Object?> displayJson(
  String summary, {
  String actorId = 'me',
  String actorName = 'ana',
  String subjectLabel = '',
  String taskRef = '',
  String taskId = '',
  String projectKey = '',
  String verb = 'create',
  Map<String, Object?>? run,
}) => {
  'summary': summary,
  'run': ?run,
  'verb': verb,
  'subject_label': subjectLabel,
  if (taskRef.isNotEmpty) 'subject_ref': taskRef,
  if (taskRef.isNotEmpty)
    'task': {
      'id': taskId.isEmpty ? taskRef : taskId,
      'ref': taskRef,
      'title': 'A task',
    },
  if (projectKey.isNotEmpty)
    'project': {
      'id': 'p-$projectKey',
      'key': projectKey,
      'name': projectKey,
      'color': 'blue',
    },
  if (actorId.isNotEmpty)
    'actor': {
      'id': actorId,
      'name': actorName,
      'handle': actorName,
      'kind': 'user',
    },
};

/// A webhook delivery as tix lists it.
Map<String, Object?> deliveryJson(
  String id, {
  String endpoint = 'wh1',
  String status = 'delivered',
  int attempts = 1,
  int code = 200,
  String error = '',
}) => {
  'id': id,
  'endpoint_id': endpoint,
  'event_seq': 40,
  'status': status,
  'attempts': attempts,
  'last_status_code': code,
  'last_error': error,
  'created_at': '2026-11-01T09:00:00Z',
  'next_attempt_at': '2026-11-01T09:05:00Z',
};
