// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart';

import '../../../helpers/app.dart';
import '../../../helpers/container.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

void main() {
  late FakeTix server;
  late MemorySecretStore secrets;
  const email = 'bo@example.com';
  const strong = 'a long enough password';

  setUp(() {
    server = FakeTix()..signUpOpen = true;
    secrets = MemorySecretStore();
  });

  (ProviderContainer, ConnectFlow) open() {
    final c = makeContainer(fakeOverrides(server, secrets: secrets));
    final p = connectFlowProvider('signup');
    c.listen(p, (_, _) {});
    return (c, c.read(p.notifier));
  }

  Future<void> signUp(
    ConnectFlow flow, {
    String address = email,
    String password = strong,
    String? confirm,
  }) => flow.signUp(
    url: 'tix.example',
    email: address,
    password: password,
    confirm: confirm ?? password,
    handle: 'bo',
    displayName: 'Bo',
  );

  List<Map<String, dynamic>> logins() => [
    for (final r in server.requestsTo('/api/v1/auth/login'))
      r.data as Map<String, dynamic>,
  ];

  Matcher kind(TixErrorKind k) =>
      throwsA(isA<TixException>().having((e) => e.kind, 'kind', k));

  test('creates the account, then signs in with it and keeps the session '
      'in secure storage only', () async {
    final (c, flow) = open();
    await signUp(flow, address: ' Bo@Example.com ');
    expect(server.signUps.single['email'], 'Bo@Example.com');
    expect(logins().single, {
      'email': email,
      'password': strong,
      'surface': 'cli',
    });
    expect(c.read(connectFlowProvider('signup')), isA<ConnectDone>());
    final active = c.read(sessionControllerProvider).value;
    expect(active?.connection.email, email);
    expect(secrets.values.values, contains(server.sessions.keys.single));
    expect(active.toString(), isNot(contains(strong)));
  });

  test('the sign-in that follows takes its challenges', () async {
    server.mustEnrol.add(email);
    final (c, flow) = open();
    await signUp(flow);
    expect(c.read(connectFlowProvider('signup')), isA<ConnectEnrol>());
    expect(c.read(sessionControllerProvider).value, isNull);
    expect(secrets.values, isEmpty);
  });

  test('two different passwords are refused before anything is sent', () async {
    final (_, flow) = open();
    await expectLater(
      signUp(flow, confirm: '$strong!'),
      kind(TixErrorKind.passwordMismatch),
    );
    expect(server.requests, isEmpty);
  });

  test('a field refusal stops before signing in', () async {
    final (c, flow) = open();
    await expectLater(
      signUp(flow, password: 'short'),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.invalid)
            .having((e) => e.details['field'], 'field', 'password'),
      ),
    );
    expect(logins(), isEmpty);
    expect(c.read(connectFlowProvider('signup')), isA<ConnectForm>());
  });

  test(
    'sign-up turned off is could not create, and nothing is stored',
    () async {
      server.signUpOpen = false;
      final (c, flow) = open();
      await expectLater(signUp(flow), kind(TixErrorKind.signUpFailed));
      expect(logins(), isEmpty);
      expect(c.read(sessionControllerProvider).value, isNull);
      expect(secrets.values, isEmpty);
    },
  );

  test('a taken address is answered as usual, and the failed sign-in that '
      'follows carries the message and the address', () async {
    server.accounts[email] = FakeAccount(password: 'their own one');
    final (c, flow) = open();
    await expectLater(
      signUp(flow),
      throwsA(
        isA<TixException>()
            .having((e) => e.kind, 'kind', TixErrorKind.signedUpNotSignedIn)
            .having((e) => e.message, 'message', FakeTix.signUpMessage)
            .having((e) => e.details['email'], 'email', email)
            .having(
              (e) => (e.cause! as TixException).kind,
              'cause',
              TixErrorKind.badCredentials,
            ),
      ),
    );
    expect(server.accounts[email]!.password, 'their own one');
    expect(c.read(sessionControllerProvider).value, isNull);
    expect(secrets.values, isEmpty);
  });
}
