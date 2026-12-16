// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/platform/attachments.dart';
import 'package:tix_mobile/src/features/account/presentation/account_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/people_app.dart';
import '../../../helpers/pictures.dart';

void main() {
  const heading = Key('account.avatar');

  PeopleRig withPicture() {
    final rig = PeopleRig();
    rig.server.actors['me']!['avatar_image'] = 'd1';
    rig.server.avatars['me'] = pngBytes;
    return rig;
  }

  List<String> pictureReads(PeopleRig rig) => [
    for (final r in rig.server.adapter.requests)
      if (r.method == 'GET' && r.uri.path.endsWith('/avatar'))
        r.headers['Authorization'] as String,
  ];

  Future<void> open(WidgetTester tester, PeopleRig rig, Size size) async {
    await rig.pump(tester, const AccountScreen(), size: size);
    await settleImages(tester);
  }

  Future<void> tapAndSettle(WidgetTester tester, Key key) async {
    await tapIn(tester, find.byKey(key));
    await settleImages(tester);
  }

  for (final MapEntry(key: width, value: size) in widths.entries) {
    group(width, () {
      testWidgets('the heading draws my picture, read with my token', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final rig = withPicture();
        await open(tester, rig, size);
        expect(drawsPicture(tester, find.byKey(heading)), isTrue);
        expect(pictureReads(rig), isNotEmpty);
        expect(pictureReads(rig), everyElement('Bearer tok'));
        expect(
          tester.getSemantics(
            find.descendant(
              of: find.byKey(heading),
              matching: find.bySemanticsLabel('Ana'),
            ),
          ),
          matchesSemantics(label: 'Ana', isImage: true),
        );
        semantics.dispose();
      });

      testWidgets('without a picture: monogram, no request, no Remove', (
        tester,
      ) async {
        final rig = PeopleRig();
        await open(tester, rig, size);
        expect(drawsPicture(tester, find.byKey(heading)), isFalse);
        expect(
          find.descendant(of: find.byKey(heading), matching: find.text('A')),
          findsOneWidget,
        );
        expect(pictureReads(rig), isEmpty);
        expect(find.byKey(const Key('avatar.choose')), findsOneWidget);
        expect(find.byKey(const Key('avatar.remove')), findsNothing);
      });

      testWidgets('a picture that cannot be read leaves the monogram', (
        tester,
      ) async {
        final rig = withPicture();
        rig.server.avatars.clear();
        await open(tester, rig, size);
        expect(pictureReads(rig), isNotEmpty);
        expect(drawsPicture(tester, find.byKey(heading)), isFalse);
        expect(
          find.descendant(of: find.byKey(heading), matching: find.text('A')),
          findsOneWidget,
        );
      });

      testWidgets('choosing a picture uploads it and draws it', (tester) async {
        final rig = PeopleRig();
        rig.files.image = PickedFile(
          name: 'me.png',
          bytes: pngBytes,
          mimeType: 'image/png',
        );
        await open(tester, rig, size);
        await tapAndSettle(tester, const Key('avatar.choose'));
        expect(rig.files.images, 1);
        final put = rig.server.adapter.requests.lastWhere(
          (r) => r.method == 'PUT',
        );
        expect(put.uri.path, '/api/v1/actors/~/avatar');
        expect(rig.server.avatarUploads.single['name'], 'me.png');
        expect(rig.server.avatarUploads.single['content_type'], 'image/png');
        expect(rig.server.avatars['me'], pngBytes);
        expect(find.text('Picture saved'), findsOneWidget);
        expect(drawsPicture(tester, find.byKey(heading)), isTrue);
        expect(find.byKey(const Key('avatar.remove')), findsOneWidget);
      });

      testWidgets('a refusal is shown with tix\'s words, nothing changes', (
        tester,
      ) async {
        final rig = PeopleRig();
        rig.server.avatarRefusal = 'a picture may be at most 1 MiB';
        rig.files.image = PickedFile(
          name: 'huge.jpg',
          bytes: pngBytes,
          mimeType: 'image/jpeg',
        );
        await open(tester, rig, size);
        await tapAndSettle(tester, const Key('avatar.choose'));
        expect(rig.server.avatarUploads, hasLength(1));
        expect(
          find.descendant(
            of: find.byKey(const Key('avatar.refusal')),
            matching: find.textContaining('at most 1 MiB'),
          ),
          findsOneWidget,
        );
        expect(drawsPicture(tester, find.byKey(heading)), isFalse);
        expect(find.byKey(const Key('avatar.remove')), findsNothing);
      });

      testWidgets('remove asks, deletes and falls back to the monogram', (
        tester,
      ) async {
        final rig = withPicture();
        await open(tester, rig, size);
        expect(drawsPicture(tester, find.byKey(heading)), isTrue);
        await tapAndSettle(tester, const Key('avatar.remove'));
        expect(find.text('Remove the picture?'), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Remove picture'),
          ),
        );
        await settleImages(tester);
        final del = rig.server.adapter.requests.lastWhere(
          (r) => r.method == 'DELETE',
        );
        expect(del.uri.path, '/api/v1/actors/~/avatar');
        expect(find.text('Picture removed'), findsOneWidget);
        expect(drawsPicture(tester, find.byKey(heading)), isFalse);
        expect(find.byKey(const Key('avatar.remove')), findsNothing);
      });
    });
  }

  testWidgets('a cancelled picker sends nothing', (tester) async {
    final rig = PeopleRig();
    await open(tester, rig, phone);
    await tapAndSettle(tester, const Key('avatar.choose'));
    expect(rig.files.images, 1);
    expect(rig.server.avatarUploads, isEmpty);
  });

  testWidgets('declining the removal keeps the picture', (tester) async {
    final rig = withPicture();
    await open(tester, rig, phone);
    await tapAndSettle(tester, const Key('avatar.remove'));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await settleImages(tester);
    expect(
      rig.server.adapter.requests.where((r) => r.method == 'DELETE'),
      isEmpty,
    );
    expect(drawsPicture(tester, find.byKey(heading)), isTrue);
  });

  testWidgets('a camera offers Take photo, which uploads the photo', (
    tester,
  ) async {
    final rig = PeopleRig();
    rig.files
      ..hasCamera = true
      ..photo = PickedFile(
        name: 'photo.jpg',
        bytes: pngBytes,
        mimeType: 'image/png',
      );
    await open(tester, rig, phone);
    await tapAndSettle(tester, const Key('avatar.photo'));
    expect(rig.files.photos, 1);
    expect(rig.server.avatarUploads.single['name'], 'photo.jpg');
  });

  testWidgets('no camera, no Take photo', (tester) async {
    final rig = PeopleRig();
    await open(tester, rig, phone);
    expect(find.byKey(const Key('avatar.photo')), findsNothing);
  });

  testWidgets('an older tix offers no Picture section', (tester) async {
    final rig = PeopleRig();
    rig.server.version = 'v0.73.0';
    await open(tester, rig, phone);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.byKey(const Key('avatar.section')), findsNothing);
  });

  testWidgets('a token pinned to a project offers no Picture section', (
    tester,
  ) async {
    final rig = PeopleRig();
    rig.people.me = {...rig.people.me, 'project_id': 'p1'};
    await open(tester, rig, phone);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.byKey(const Key('avatar.section')), findsNothing);
  });
}
