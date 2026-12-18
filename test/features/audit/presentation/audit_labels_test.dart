// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/features/audit/presentation/audit_labels.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final bg = lookupAppLocalizations(const Locale('bg'));

  test('an action reads as words, an unknown one as recorded', () {
    for (final (action, want) in [
      ('task.update', 'Task updated'),
      ('task.created', 'Task created'),
      ('task.transition', 'Task status changed'),
      ('token.create', 'API token created'),
      ('member.add', 'Membership added'),
      ('user_invite.revoke', 'Invite revoked'),
      ('user.login', 'User signed in'),
      ('retention.update', null),
      ('task.frobnicate', null),
      ('user.totp.clear', null),
      ('', null),
    ]) {
      expect(auditActionLabel(en, action), want, reason: action);
    }
    expect(auditActionLabel(bg, 'task.delete'), 'Задача: изтриване');
  });

  test('every kind of record and surface has words', () {
    expect(auditKindLabel(en, 'api_token'), 'API token');
    expect(auditKindLabel(en, 'sync_source'), 'Sync source');
    expect(auditKindLabel(en, 'user_invite'), 'Invite');
    expect(auditKindLabel(en, 'invite'), 'invite');
    expect(auditKindLabel(en, 'gizmo'), 'gizmo');
    expect(auditSourceLabel(en, Source.tui), 'Terminal UI');
    for (final l10n in [en, bg]) {
      for (final s in Source.values) {
        expect(auditSourceLabel(l10n, s), isNot(l10n.auditSourceName('')));
      }
    }
  });

  test('a record shows its task reference, else a short id', () {
    expect(
      auditRecordLabel(
        const AuditEntry(
          subjectId: '01JBQ4ZK8F3T9W2E5R7Y6U1I0P',
          before: {'ref': 'infra-3'},
        ),
      ),
      'infra-3',
    );
    expect(
      auditRecordLabel(
        const AuditEntry(subjectId: '01JBQ4ZK8F3T9W2E5R7Y6U1I0P'),
      ),
      '01JBQ4ZK…',
    );
    expect(auditRecordLabel(const AuditEntry(subjectId: 'infra-1')), 'infra-1');
  });
}
