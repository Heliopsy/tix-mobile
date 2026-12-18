// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';

const _kindAliases = {
  'token': 'api_token',
  'member': 'membership',
  'field': 'field_def',
  'user_invite': 'invite',
};

const _verbs = {
  'create': 'created',
  'created': 'created',
  'update': 'updated',
  'updated': 'updated',
  'delete': 'deleted',
  'deleted': 'deleted',
  'add': 'added',
  'added': 'added',
  'remove': 'removed',
  'edit': 'edited',
  'put': 'saved',
  'save': 'saved',
  'move': 'moved',
  'transition': 'statusChanged',
  'transitioned': 'statusChanged',
  'claim': 'claimed',
  'claimed': 'claimed',
  'release': 'released',
  'released': 'released',
  'reclaim': 'reclaimed',
  'reclaimed': 'reclaimed',
  'lease_expire': 'leaseExpired',
  'lease_expired': 'leaseExpired',
  'archive': 'archived',
  'restore': 'restored',
  'purge': 'purged',
  'star': 'starred',
  'starred': 'starred',
  'unstar': 'unstarred',
  'unstarred': 'unstarred',
  'snooze': 'snoozed',
  'snoozed': 'snoozed',
  'unsnooze': 'woken',
  'unsnoozed': 'woken',
  'wake': 'woken',
  'woke': 'woken',
  'react': 'reacted',
  'reacted': 'reacted',
  'unreact': 'unreacted',
  'unreacted': 'unreacted',
  'login': 'signedIn',
  'logout': 'signedOut',
  'signup': 'signedUp',
  'signed_up': 'signedUp',
  'password_change': 'passwordChanged',
  'password_changed': 'passwordChanged',
  'revoke': 'revoked',
  'rotate': 'rotated',
  'grant': 'granted',
  'ungrant': 'ungranted',
  'restrict': 'restricted',
  'access_changed': 'accessChanged',
  'delivered': 'delivered',
  'redeliver': 'redelivered',
  'redelivered': 'redelivered',
  'ping': 'tested',
  'copy': 'copied',
  'import': 'imported',
  'export': 'exported',
  'approve': 'approved',
  'accept': 'accepted',
  'ended': 'ended',
  'end': 'ended',
  'migrate': 'migrated',
};

/// The kind of record [kind] names, such as "API token" for `api_token`;
/// the wire value for a kind the app does not know yet.
String auditKindLabel(AppLocalizations l10n, String kind) =>
    AuditQuery.subjectKinds.contains(kind) ? l10n.auditKindName(kind) : kind;

/// The surface [source] in words, such as "Terminal UI" for `tui`.
String auditSourceLabel(AppLocalizations l10n, Source source) =>
    l10n.auditSourceName(source.value);

/// The action [action] in words, such as "Task updated" for `task.update`;
/// null when the app has no words for it, so the caller shows it as tix
/// recorded it.
String? auditActionLabel(AppLocalizations l10n, String action) {
  final parts = action.split('.');
  if (parts.length != 2) return null;
  final kind = _kindAliases[parts.first] ?? parts.first;
  final verb = _verbs[parts.last];
  if (verb == null || !AuditQuery.subjectKinds.contains(kind)) return null;
  return l10n.auditActionPhrase(l10n.auditKindName(kind), l10n.auditVerb(verb));
}

/// The record [entry] changed, short enough for a row: the task reference
/// its snapshot carries, else its id, cut when it is long.
String auditRecordLabel(AuditEntry entry) {
  for (final snapshot in [entry.after, entry.before]) {
    if (snapshot case {'ref': final String ref} when ref.isNotEmpty) {
      return ref;
    }
  }
  return auditShortId(entry.subjectId);
}

/// [id] cut to its first eight characters when it is long, as a row shows a
/// record or actor tix names by a generated id.
String auditShortId(String id) =>
    id.length > 12 ? '${id.substring(0, 8)}…' : id;
