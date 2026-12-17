// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/models/sso.dart';
import 'package:tix_mobile/src/data/repositories/auth_repository.dart';

import '../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;
  late AuthRepository auth;
  const base = 'https://tix.example';
  const strong = 'a long enough password';

  setUp(() {
    server = FakeTix()..signUpOpen = true;
    auth = AuthRepository(server.factory);
  });

  Matcher kind(TixErrorKind k) =>
      throwsA(isA<TixException>().having((e) => e.kind, 'kind', k));

  group('sign-in options', () {
    test('carry no sign-up when the server sends none', () async {
      server.ssoOptions = {'password_login': 'allowed'};
      expect((await auth.signInOptions(base)).signUpOffered, isNull);
    });

    test('carry the role and domains the server sends', () async {
      server.ssoOptions = {
        'password_login': 'allowed',
        'sign_up': {
          'role': 'member',
          'domains': ['example.org'],
        },
      };
      final offer = (await auth.signInOptions(base)).signUpOffered;
      expect(offer?.role, Role.member);
      expect(offer?.domains, ['example.org']);
    });

    test('offer no sign-up where passwords are off', () async {
      server.ssoOptions = {
        'password_login': 'disabled',
        'sign_up': {'role': 'viewer'},
      };
      expect((await auth.signInOptions(base)).signUpOffered, isNull);
    });

    test('offer no sign-up from a tix without the options route', () async {
      expect((await auth.signInOptions(base)).signUpOffered, isNull);
    });
  });

  test('sends the fields, trimmed, and leaves out empty ones', () async {
    final receipt = await auth.signUp(
      base,
      email: ' Bo@Example.com ',
      password: strong,
      handle: '  ',
      displayName: ' Bo ',
    );
    expect(server.signUps.single, {
      'email': 'Bo@Example.com',
      'password': strong,
      'display_name': 'Bo',
    });
    expect(receipt.email, 'bo@example.com');
    expect(receipt.message, FakeTix.signUpMessage);
  });

  test('refuses an empty address or password before calling', () async {
    await expectLater(
      auth.signUp(base, email: ' ', password: strong),
      kind(TixErrorKind.emailRequired),
    );
    await expectLater(
      auth.signUp(base, email: 'bo@example.com', password: ''),
      kind(TixErrorKind.passwordRequired),
    );
    expect(server.requests, isEmpty);
  });

  test('keeps a refusal that names a field as it is', () async {
    await expectLater(
      auth.signUp(base, email: 'bo@example.com', password: 'short'),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.invalid)
            .having((e) => e.details['field'], 'field', 'password'),
      ),
    );
  });

  test('wraps a refusal without a field as could not create', () async {
    server.override = FakeResponse(400, envelope('invalid', 'bad body'));
    await expectLater(
      auth.signUp(base, email: 'bo@example.com', password: strong),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.signUpFailed)
            .having((e) => e.message, 'message', 'bad body'),
      ),
    );
  });

  test('wraps not found, throttling and a network failure alike', () async {
    server.signUpOpen = false;
    await expectLater(
      auth.signUp(base, email: 'bo@example.com', password: strong),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.signUpFailed)
            .having(
              (e) => (e.cause! as TixException).kind,
              'cause',
              TixErrorKind.notFound,
            ),
      ),
    );
    server
      ..signUpOpen = true
      ..override = FakeResponse(
        429,
        envelope('precondition_failed', 'too many sign-ups'),
      );
    await expectLater(
      auth.signUp(base, email: 'bo@example.com', password: strong),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.signUpFailed)
            .having((e) => e.status, 'status', 429)
            .having((e) => e.message, 'message', 'too many sign-ups'),
      ),
    );
    server
      ..override = null
      ..offline = true;
    await expectLater(
      auth.signUp(base, email: 'bo@example.com', password: strong),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.signUpFailed)
            .having(
              (e) => (e.cause! as TixException).kind,
              'cause',
              TixErrorKind.network,
            ),
      ),
    );
  });
}
