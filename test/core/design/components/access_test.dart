// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';

import '../../../helpers/design.dart';

void main() {
  testWidgets('public is quiet unless asked for', (tester) async {
    await pumpComponent(
      tester,
      const Column(
        children: [
          LevelMark(AccessLevel.public),
          LevelMark(AccessLevel.confidential),
        ],
      ),
    );
    expect(find.byKey(const Key('mark.level.public')), findsNothing);
    expect(find.text('confidential'), findsOneWidget);
    expect(find.bySemanticsLabel('Access level: confidential'), findsOneWidget);

    await pumpComponent(
      tester,
      const LevelMark(AccessLevel.public, showPublic: true),
    );
    expect(find.byKey(const Key('mark.level.public')), findsOneWidget);
  });

  testWidgets('restricted is filled with ink, the others outlined', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const Column(
        children: [
          LevelMark(AccessLevel.internal),
          LevelMark(AccessLevel.restricted),
        ],
      ),
    );
    const t = TixTokens.light;
    Color? fill(String level) =>
        (tester
                    .widget<Container>(find.byKey(Key('mark.level.$level')))
                    .decoration!
                as BoxDecoration)
            .color;
    expect(fill('restricted'), t.ink);
    expect(fill('internal'), Colors.transparent);
  });

  testWidgets('a refusing factor is drawn in danger and read in full', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const FactorRow(
        name: 'ceiling',
        outcome: TixFactorOutcome.refuses,
        summary: 'internal on ops',
        source: 'the member role default',
      ),
    );
    expect(
      tester.widget<Text>(find.text('ceiling')).style!.color,
      TixTokens.light.danger,
    );
    expect(
      find.bySemanticsLabel(
        'ceiling, refuses, internal on ops, from the member role default',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a refusal says what would change it, when the server does', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const RefusalBlock(factor: 'grant', summary: 'no grant on ops'),
    );
    expect(find.text('Refused by grant'), findsOneWidget);
    expect(find.byKey(const Key('explain.fix')), findsNothing);
  });
}
