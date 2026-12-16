// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/session/project_rights.dart';

import '../../helpers/container.dart';
import '../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;

  void roleIn(String key, String? role) {
    final p = server.projects.firstWhere((p) => p['key'] == key);
    if (role == null) {
      p.remove('your_role');
    } else {
      p['your_role'] = role;
    }
  }

  setUp(() {
    server = FakeTix()..identity = {'role': 'member', 'scopes': <String>[]};
  });

  test("the project's role decides", () async {
    roleIn('infra', 'viewer');
    roleIn('web', 'manager');
    final c = await signedInContainer(server);
    final infra = await c.read(projectRightsProvider('infra').future);
    final web = await c.read(projectRightsProvider('web').future);
    expect(infra.role, ProjectRole.viewer);
    expect(infra.canWrite, isFalse);
    expect(web.canManage, isTrue);
  });

  test('a server without roles leaves it to the tenant role', () async {
    final c = await signedInContainer(server);
    final r = await c.read(projectRightsProvider('infra').future);
    expect(r.role, isNull);
    expect(r.canWrite, isTrue);
    expect(r.canManage, isFalse);
  });

  test('a project answered as not found gives nothing', () async {
    final c = await signedInContainer(server);
    final r = await c.read(projectRightsProvider('gone').future);
    expect(r, ProjectRights.none);
  });

  test('a server out of reach leaves it to the tenant role', () async {
    final c = await signedInContainer(server);
    await c.read(projectRightsProvider('web').future);
    c.invalidate(projectRightsProvider('infra'));
    server.failing['/api/v1/projects/infra'] = FakeResponse(
      503,
      envelope('upstream', 'down'),
    );
    final r = await c.read(projectRightsProvider('infra').future);
    expect(r.role, isNull);
    expect(r.canWrite, isTrue);
  });

  test('drawn at once from the tenant role until the role is read', () async {
    roleIn('infra', 'viewer');
    final c = await signedInContainer(server);
    final sub = c.listen(projectRightsNowProvider('infra'), (_, _) {});
    addTearDown(sub.close);
    await c.read(projectRightsProvider('infra').future);
    expect(c.read(projectRightsNowProvider('infra')).canWrite, isFalse);
  });

  test('when neither the role nor the access can be read, the server '
      'decides', () async {
    server.offline = true;
    final c = await signedInContainer(server);
    final sub = c.listen(projectRightsNowProvider('infra'), (_, _) {});
    addTearDown(sub.close);
    await expectLater(
      c.read(projectRightsProvider('infra').future),
      throwsA(anything),
    );
    final now = c.read(projectRightsNowProvider('infra'));
    expect(now.role, isNull);
    expect(now.canDelete, isTrue);
    expect(now.canManage, isTrue);
  });
}
