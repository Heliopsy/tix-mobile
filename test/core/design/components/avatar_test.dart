// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';

import '../../../helpers/design.dart';
import '../../../helpers/pictures.dart';

void main() {
  Finder rawImageIn(Finder avatar) =>
      find.descendant(of: avatar, matching: find.byType(RawImage));

  Future<void> decode(WidgetTester tester, ImageProvider image) async {
    await tester.runAsync(
      () => precacheImage(image, tester.element(find.byType(Scaffold))),
    );
    await tester.pump();
  }

  testWidgets('a picture is drawn round, at the avatar size', (tester) async {
    final image = MemoryImage(pngBytes);
    await pumpComponent(
      tester,
      Center(
        child: TixAvatar(
          key: const Key('ada'),
          label: 'Ada Lovelace',
          size: 48,
          image: image,
        ),
      ),
    );
    await decode(tester, image);
    final avatar = find.byKey(const Key('ada'));
    final raw = tester.widget<RawImage>(rawImageIn(avatar));
    expect(raw.image, isNotNull);
    expect(
      find.descendant(of: avatar, matching: find.byType(ClipOval)),
      findsOneWidget,
    );
    expect(tester.getSize(avatar), const Size(48, 48));
  });

  testWidgets('a drawn picture reads as an image named for the person', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final image = MemoryImage(pngBytes);
    await pumpComponent(
      tester,
      Center(
        child: TixAvatar(label: 'Ada Lovelace', image: image),
      ),
    );
    await decode(tester, image);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Ada Lovelace')),
      matchesSemantics(label: 'Ada Lovelace', isImage: true),
    );
    expect(find.bySemanticsLabel('AL'), findsNothing);
    semantics.dispose();
  });

  testWidgets('without a picture the monogram shows and nothing is read', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const Center(
        child: TixAvatar(key: Key('ada'), label: 'Ada Lovelace'),
      ),
    );
    final avatar = find.byKey(const Key('ada'));
    expect(
      find.descendant(of: avatar, matching: find.text('AL')),
      findsOneWidget,
    );
    expect(rawImageIn(avatar), findsNothing);
    expect(find.bySemanticsLabel('Ada Lovelace'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a picture that does not decode leaves the monogram bare', (
    tester,
  ) async {
    final image = MemoryImage(notAnImage);
    await pumpComponent(
      tester,
      Center(
        child: TixAvatar(
          key: const Key('ada'),
          label: 'Ada Lovelace',
          image: image,
        ),
      ),
    );
    await tester.runAsync(() async {
      final element = tester.element(find.byType(Scaffold));
      await precacheImage(image, element, onError: (_, _) {});
    });
    await tester.pump();
    final avatar = find.byKey(const Key('ada'));
    expect(rawImageIn(avatar), findsNothing);
    expect(
      find.descendant(of: avatar, matching: find.text('AL')),
      findsOneWidget,
    );
  });
}
