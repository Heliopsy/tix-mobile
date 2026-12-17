// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/features/instances/presentation/rename_sheet.dart';

import '../../../helpers/app.dart';
import '../../../helpers/design.dart';

void main() {
  Future<Future<String?> Function()> open(
    WidgetTester tester,
    Future<String?> Function(BuildContext) show, {
    Size size = phone,
  }) async {
    late Future<String?> result;
    await pumpComponent(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => result = show(context),
          child: const Text('open'),
        ),
      ),
      size: size,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  Future<void> submit(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('rename.name')), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: width, value: size) in widths.entries) {
    testWidgets('$width: Enter answers the trimmed name', (tester) async {
      final result = await open(
        tester,
        (context) => showRenameInstanceSheet(context, current: 'Work'),
        size: size,
      );
      await submit(tester, '  Office ');
      expect(find.byType(RenameSheet), findsNothing);
      expect(await result(), 'Office');
    });
  }

  testWidgets('Enter on an empty name keeps the sheet open', (tester) async {
    await open(
      tester,
      (context) => showRenameInstanceSheet(context, current: 'Work'),
    );
    await submit(tester, ' ');
    expect(find.byType(RenameSheet), findsOneWidget);
    expect(find.text('Enter a name.'), findsOneWidget);
  });

  testWidgets('a label may be emptied', (tester) async {
    final result = await open(
      tester,
      (context) => showRelabelConnectionSheet(
        context,
        current: 'CI bot',
        fallback: '@ci',
      ),
    );
    await submit(tester, '');
    expect(await result(), '');
  });

  testWidgets('a name at the limit is accepted, one past it is not', (
    tester,
  ) async {
    await open(
      tester,
      (context) => showRenameInstanceSheet(context, current: 'Work'),
    );
    await tester.enterText(find.byKey(const Key('rename.name')), 'x' * 80);
    await tester.pump();
    expect(
      tester.widget<TixButton>(find.byKey(const Key('rename.save'))).onPressed,
      isNotNull,
    );
    await tester.enterText(find.byKey(const Key('rename.name')), 'x' * 81);
    await tester.pump();
    expect(
      tester.widget<TixButton>(find.byKey(const Key('rename.save'))).onPressed,
      isNull,
    );
  });
}
