// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart';
import 'package:tix_mobile/src/features/connect/application/pairing_flow.dart';

import '../../../helpers/app.dart';
import '../../../helpers/container.dart';
import '../../../helpers/fake_pairing.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

const _link =
    'tix://pair?v=1&server=https%3A%2F%2Ftix.example&tenant=default'
    '&code=K7QX-93PD';

Matcher _failedWith(TixErrorKind kind) => isA<PairFailed>().having(
  (s) => (s.error as TixException).kind,
  'kind',
  kind,
);

void main() {
  late FakeTix server;
  late FakePairing pairing;
  late MemorySecretStore secrets;
  late MemoryKeyValueStore settings;

  setUp(() {
    server = FakeTix();
    pairing = FakePairing.on(server);
    secrets = MemorySecretStore();
    settings = MemoryKeyValueStore();
    pairing.codes['K7QX-93PD'] = FakePairingCode(tenant: 'default');
  });

  (ProviderContainer, PairingFlowProvider) open([String initial = '']) {
    final c = makeContainer(
      fakeOverrides(server, secrets: secrets, settings: settings),
    );
    final p = pairingFlowProvider(initial);
    c.listen(p, (_, _) {});
    return (c, p);
  }

  test('starts scanning', () {
    final (c, p) = open();
    expect(c.read(p), isA<PairScan>());
  });

  test('a link read asks first and sends nothing', () {
    final (c, p) = open();
    c.read(p.notifier).read(_link);
    final step = c.read(p);
    expect(step, isA<PairConfirm>());
    expect((step as PairConfirm).link.baseUrl, 'https://tix.example');
    expect(step.link.tenant, 'default');
    expect(server.requests, isEmpty);
  });

  test('a link given up front is confirmed, not redeemed', () {
    final (c, p) = open(_link);
    expect(c.read(p), isA<PairConfirm>());
    expect(server.requests, isEmpty);
    expect(pairing.minted, isEmpty);
  });

  test('garbage fails without a request', () {
    final (c, p) = open();
    c.read(p.notifier).read('hello');
    expect(c.read(p), _failedWith(TixErrorKind.badPairingLink));
    expect(server.requests, isEmpty);
  });

  test('a newer version fails without a request', () {
    final (c, p) = open();
    c.read(p.notifier).read(_link.replaceFirst('v=1', 'v=2'));
    expect(c.read(p), _failedWith(TixErrorKind.pairingVersion));
    expect(server.requests, isEmpty);
  });

  test('confirming saves the token in secure storage only', () async {
    final (c, p) = open(_link);
    await c.read(p.notifier).confirm();
    expect(c.read(p), isA<PairDone>());
    expect(pairing.minted, ['paired-1']);
    final session = c.read(sessionControllerProvider).value!;
    expect(session.instance.baseUrl, 'https://tix.example');
    expect(session.connection.kind, ConnectionKind.token);
    expect(secrets.values, {'token.${session.connection.id}': 'paired-1'});
    for (final value in settings.values.values) {
      expect(value, isNot(contains('paired-1')));
      expect(value, isNot(contains('K7QX-93PD')));
    }
  });

  test('a saved server gains a connection, not a second instance', () async {
    final stores = signInStores(server);
    final c = makeContainer(
      fakeOverrides(server, settings: stores.settings, secrets: stores.secrets),
    );
    final before = await c.read(sessionControllerProvider.future);
    final p = pairingFlowProvider(
      _link.replaceFirst(
        'https%3A%2F%2Ftix.example',
        Uri.encodeComponent(before!.instance.baseUrl),
      ),
    );
    c.listen(p, (_, _) {});
    await c.read(p.notifier).confirm();
    expect(c.read(p), isA<PairDone>());
    final repo = c.read(instancesRepositoryProvider);
    expect(repo.instances(), hasLength(1));
    expect(
      repo.connectionsOf(before.instance.id).map((c) => c.kind),
      unorderedEquals([ConnectionKind.signIn, ConnectionKind.token]),
    );
  });

  test('a used code is refused with the server words', () async {
    pairing.codes['K7QX-93PD']!.used = true;
    final (c, p) = open(_link);
    await c.read(p.notifier).confirm();
    final step = c.read(p);
    expect(step, _failedWith(TixErrorKind.pairingRefused));
    expect(
      ((step as PairFailed).error as TixException).message,
      'invalid credentials',
    );
    expect(secrets.values, isEmpty);
    expect(c.read(sessionControllerProvider).value, isNull);
  });

  test('an unknown code is refused', () async {
    final (c, p) = open(_link.replaceFirst('K7QX-93PD', 'NOPE'));
    await c.read(p.notifier).confirm();
    expect(c.read(p), _failedWith(TixErrorKind.pairingRefused));
  });

  test('429 is rate limited', () async {
    pairing.throttled = true;
    final (c, p) = open(_link);
    await c.read(p.notifier).confirm();
    expect(c.read(p), _failedWith(TixErrorKind.rateLimited));
  });

  test('a tix without the route says pairing is unsupported', () async {
    pairing.missing = true;
    final (c, p) = open(_link);
    await c.read(p.notifier).confirm();
    expect(c.read(p), _failedWith(TixErrorKind.pairingUnsupported));
  });

  test('a tix before pairing says so and sends no code', () async {
    server.version = 'v0.74.2';
    final (c, p) = open(_link);
    await c.read(p.notifier).confirm();
    expect(c.read(p), _failedWith(TixErrorKind.pairingUnsupported));
    expect(pairing.tenants, isEmpty);
    expect(pairing.codes['K7QX-93PD']!.used, isFalse);
  });

  test('restart forgets the link and scans again', () {
    final (c, p) = open(_link);
    c.read(p.notifier).restart();
    expect(c.read(p), isA<PairScan>());
  });

  test('a second read while confirming is ignored', () {
    final (c, p) = open(_link);
    c.read(p.notifier).read('hello');
    expect(c.read(p), isA<PairConfirm>());
  });

  test('the code is redeemed in the tenant the link names', () async {
    final (c, p) = open(_link);
    await c.read(p.notifier).confirm();
    expect(pairing.tenants, ['default']);
  });

  test('a link for another tenant is refused by the server', () async {
    final (c, p) = open(_link.replaceFirst('tenant=default', 'tenant=other'));
    await c.read(p.notifier).confirm();
    expect(c.read(p), _failedWith(TixErrorKind.pairingRefused));
    expect(pairing.tenants, ['other']);
  });

  test('a sign-in pairing saves a session for its tenant', () async {
    server.accounts['ana@example.com'] = FakeAccount(
      password: 'pw',
      tenants: ['default', 'other'],
    );
    pairing.codes['SIGN'] = FakePairingCode(
      tenant: 'default',
      email: 'ana@example.com',
    );
    final (c, p) = open(_link.replaceFirst('K7QX-93PD', 'SIGN'));
    await c.read(p.notifier).confirm();
    expect(c.read(p), isA<PairDone>());
    final session = c.read(sessionControllerProvider).value!;
    expect(session.connection.kind, ConnectionKind.signIn);
    expect(session.connection.tenantKey, 'default');
    expect(session.connection.email, 'ana@example.com');
    expect(secrets.values.keys.single, 'session.${session.connection.id}');
  });

  test(
    'a sign-in pairing asking for a code goes on in the connect flow',
    () async {
      pairing.codes['SIGN'] = FakePairingCode(
        tenant: 'default',
        email: 'ana@example.com',
        code: true,
      );
      final (c, p) = open(_link.replaceFirst('K7QX-93PD', 'SIGN'));
      await c.read(p.notifier).confirm();
      expect(c.read(p), isA<PairSignIn>());
      expect(secrets.values, isEmpty);
      final flow = connectFlowProvider(pairingFlowKey);
      c.listen(flow, (_, _) {});
      expect(c.read(flow), isA<ConnectCode>());
      await c.read(flow.notifier).code(FakeTix.goodCode);
      expect(c.read(flow), isA<ConnectDone>());
      expect(
        c.read(sessionControllerProvider).value!.connection.kind,
        ConnectionKind.signIn,
      );
    },
  );
}
