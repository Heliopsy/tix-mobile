// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/offline/outbox.dart';
import 'package:tix_mobile/src/data/models/dependency.dart';
import 'package:tix_mobile/src/features/shell/presentation/home_shell.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_tix.dart';

/// Replay that reports what the test hands it, and sends nothing.
class _Replays extends OutboxSync {
  @override
  ReplayStatus build() => const ReplayStatus();

  void report(ReplayReport r) => state = ReplayStatus(last: r);
}

void main() {
  testWidgets('a replayed move to done says what it still waits on', (
    tester,
  ) async {
    final server = FakeTix();
    final stores = signedInStores();
    final c = await pumpScreen(
      tester,
      const Scaffold(body: SyncBadgeButton()),
      overrides: [
        ...fakeOverrides(
          server,
          settings: stores.settings,
          secrets: stores.secrets,
        ),
        outboxSyncProvider.overrideWith(_Replays.new),
      ],
    );
    (c.read(outboxSyncProvider.notifier) as _Replays).report(
      const ReplayReport(
        stillWaiting: [
          StillWaiting(
            ref: 'infra-1',
            status: 'done',
            open: [OpenDependency(ref: 'infra-2', status: 'todo')],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(
          'infra-1 is done but still waits on infra-2 (todo)',
        ),
      ),
      findsOneWidget,
    );
  });
}
