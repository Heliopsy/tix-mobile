// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:tix_mobile/src/core/config/config.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/cache/response_cache.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/data/models/page.dart';

export 'package:tix_mobile/src/data/models/integrations.dart';

/// An endpoint just saved, with the signing secret tix generated for it
/// when the person left the field blank. The secret is shown once and kept
/// nowhere.
typedef SavedWebhook = ({WebhookEndpoint endpoint, String? generatedSecret});

/// Webhook endpoints and their delivery log, and external sync sources.
///
/// Only the endpoint list is cached: it never carries a secret. Sync
/// sources are not, since they carry credential hints and mapping
/// documents, and deliveries change too fast to be worth it.
class IntegrationsRepository {
  /// Reads and writes through [_api], keeping copies in [_cache].
  IntegrationsRepository(this._api, this._cache);

  final TixApi _api;
  final ResponseCache _cache;

  static const _webhooksKey = 'webhooks';

  /// The audit subject and action a finished sync run is recorded under,
  /// as tix's own sync runs screen reads them.
  static const syncSubject = 'sync_source';

  /// See [syncSubject].
  static const syncRunAction = 'sync.run';

  static List<WebhookEndpoint> _endpoints(Object? json) => [
    for (final e in json! as List<Object?>)
      WebhookEndpoint.fromJson(e! as Map<String, dynamic>),
  ];

  /// Every endpoint of the tenant (`webhook.list`).
  Future<List<WebhookEndpoint>> webhooks() => _cache.remember(
    _webhooksKey,
    _api.webhook.list().then((p) => p.items),
    (v) => [for (final e in v) e.toJson()],
  );

  /// The endpoints as last read, null when never read.
  Future<List<WebhookEndpoint>?> cachedWebhooks() =>
      _cache.peek(_webhooksKey, _endpoints);

  /// Registers an endpoint, or updates [id] (`webhook.put`).
  ///
  /// A blank [secret] is not sent: tix generates one for a new endpoint and
  /// returns it this once, and keeps the stored one on an update. The
  /// returned secret goes back to the caller to show, and nowhere else.
  Future<SavedWebhook> saveWebhook({
    required String url,
    required List<String> eventTypes,
    required bool active,
    String? id,
    String secret = '',
  }) async {
    final creating = id == null || id.isEmpty;
    final issued = await _api.webhook.put(
      WebhookInput(
        id: creating ? null : id,
        url: url,
        eventTypes: eventTypes,
        active: active,
        secret: secret.isEmpty ? null : secret,
      ),
    );
    final endpoint = WebhookEndpoint(
      id: issued.id,
      tenantId: issued.tenantId,
      url: issued.url,
      eventTypes: issued.eventTypes,
      active: issued.active,
      createdAt: issued.createdAt,
    );
    final generated = issued.secret;
    return (
      endpoint: endpoint,
      generatedSecret: generated.isEmpty ? null : generated,
    );
  }

  /// Sends endpoint [id] a signed test event and answers the delivery tix
  /// queued for it, already attempted when the server drains inline
  /// (`webhook.ping`).
  Future<WebhookDelivery> ping(String id) => _api.webhook.ping(id);

  /// Removes endpoint [id] and its pending deliveries (`webhook.delete`).
  Future<void> deleteWebhook(String id) => _api.webhook.delete(id);

  /// One page of the delivery log, newest first, for one endpoint or all,
  /// in the given statuses or any (`webhook.deliveries`).
  Future<Page<WebhookDelivery>> deliveries({
    String? cursor,
    String? endpointId,
    Set<DeliveryStatus> statuses = const {},
  }) => _api.webhook.deliveries(
    cursor: cursor,
    limit: pageSize,
    direction: 'desc',
    endpointId: endpointId,
    status: statuses.isEmpty ? null : [for (final s in statuses) s.value],
  );

  /// Queues delivery [id] for another attempt (`webhook.redeliver`).
  Future<void> redeliver(String id) => _api.webhook.redeliver(id);

  /// Every sync source with what a run would use (`sync.source.list`).
  Future<List<SyncSource>> syncSources() =>
      _api.sync.sourceList().then((p) => p.items);

  /// Saves a source, or with `check` set validates it and saves nothing
  /// (`sync.source.put`).
  Future<SyncSource> saveSyncSource(SyncSourceInput input) =>
      _api.sync.sourcePut(input);

  /// Removes source [id] and its cursor (`sync.source.delete`).
  Future<void> deleteSyncSource(String id) => _api.sync.sourceDelete(id);

  /// Runs source [id] now, or previews it with [dryRun] (`sync.run`).
  Future<SyncResult> runSync(
    String id, {
    bool dryRun = false,
    bool full = false,
  }) => _api.sync.run(
    RunSyncInput(
      sourceId: id,
      dryRun: dryRun ? true : null,
      full: full ? true : null,
    ),
  );

  /// One page of finished sync runs, newest first (`audit.list`).
  Future<Page<AuditEntry>> syncRuns({String? cursor}) => _api.audit.list(
    cursor: cursor,
    limit: pageSize,
    sort: 'seq',
    direction: 'desc',
    subjectType: const [syncSubject],
    action: const [syncRunAction],
  );
}
