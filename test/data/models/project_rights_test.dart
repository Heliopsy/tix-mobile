// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/models/access.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/project.dart';
import 'package:tix_mobile/src/data/models/project_rights.dart';

void main() {
  ProjectRights role(ProjectRole r) => ProjectRights.ofRole(r);

  group('each role holds what tix gives it', () {
    test('none holds nothing', () {
      final none = role(ProjectRole.none);
      expect(none.canRead, isFalse);
      expect(none.canWrite, isFalse);
      expect(none.viewOnly, isFalse);
      expect(none, ProjectRights.none);
    });

    test('a viewer only reads', () {
      final v = role(ProjectRole.viewer);
      expect(v.canRead, isTrue);
      expect(v.viewOnly, isTrue);
      for (final can in [
        v.canWrite,
        v.canTransition,
        v.canClaim,
        v.canComment,
        v.canAttach,
        v.canDelete,
        v.canImport,
        v.canManage,
        v.canReclaim,
      ]) {
        expect(can, isFalse);
      }
    });

    test('a member edits, moves, claims and comments, and does not delete', () {
      final m = role(ProjectRole.member);
      expect(m.canWrite, isTrue);
      expect(m.canTransition, isTrue);
      expect(m.canClaim, isTrue);
      expect(m.canComment, isTrue);
      expect(m.canAttach, isTrue);
      expect(m.has('export'), isTrue);
      expect(m.viewOnly, isFalse);
      expect(m.canDelete, isFalse);
      expect(m.canImport, isFalse);
      expect(m.canManage, isFalse);
    });

    test('a maintainer also deletes and imports, and does not manage', () {
      final m = role(ProjectRole.maintainer);
      expect(m.canDelete, isTrue);
      expect(m.canImport, isTrue);
      expect(m.canManage, isFalse);
      expect(m.canReclaim, isFalse);
    });

    test('a manager may do everything in the project', () {
      final m = role(ProjectRole.manager);
      expect(m.canManage, isTrue);
      expect(m.canReclaim, isTrue);
      expect(m.has('task:approve'), isTrue);
      expect(m.canDelete, isTrue);
    });

    test('each role holds every scope of the one before it', () {
      for (var i = 1; i < ProjectRole.values.length; i++) {
        final lower = ProjectRights.roleScopes[ProjectRole.values[i - 1]]!;
        final higher = ProjectRights.roleScopes[ProjectRole.values[i]]!;
        expect(higher.containsAll(lower), isTrue);
        expect(higher.length, greaterThan(lower.length));
      }
    });
  });

  group('of a project', () {
    const member = Access(Actor(role: Role.member));

    test("the server's role decides over the tenant role", () {
      const p = Project(key: 'infra', yourRole: 'viewer');
      final r = ProjectRights.of(p, member);
      expect(r.role, ProjectRole.viewer);
      expect(r.canWrite, isFalse);
    });

    test('a grant raises a tenant viewer', () {
      const viewer = Access(Actor(role: Role.viewer));
      const p = Project(key: 'infra', yourRole: 'manager');
      expect(ProjectRights.of(p, viewer).canManage, isTrue);
    });

    test('a role this app does not know leaves it to the tenant role', () {
      const p = Project(key: 'infra', yourRole: 'owner');
      expect(ProjectRights.of(p, member).role, isNull);
      expect(ProjectRights.of(p, member).canWrite, isTrue);
    });

    test('a grant names its role, none when unknown', () {
      expect(
        const ProjectGrant(subject: 'raj', role: 'Maintainer').projectRole,
        ProjectRole.maintainer,
      );
      expect(
        const ProjectGrant(subject: 'raj', role: 'owner').projectRole,
        ProjectRole.none,
      );
    });

    test('without a role from the server, the tenant role decides', () {
      const p = Project(key: 'infra');
      final r = ProjectRights.of(p, member);
      expect(r.role, isNull);
      expect(r.canWrite, isTrue);
      expect(r.canDelete, isFalse);
      expect(r.canManage, isFalse);
    });

    test('a tenant admin without a role from the server manages', () {
      const admin = Access(Actor(role: Role.admin));
      expect(ProjectRights.of(null, admin).canManage, isTrue);
      expect(ProjectRights.of(null, admin).canDelete, isTrue);
    });

    test('nothing known gives nothing', () {
      expect(ProjectRights.of(null, Access.none).canRead, isFalse);
    });
  });

  test('a grant to a group is told from one to a person', () {
    expect(
      const ProjectGrant(subject: 'group:Ops', group: 'Ops').toGroup,
      isTrue,
    );
    expect(const ProjectGrant(subject: 'GROUP:ops').toGroup, isTrue);
    expect(const ProjectGrant(subject: 'raj', actorId: 'a1').toGroup, isFalse);
  });
}
