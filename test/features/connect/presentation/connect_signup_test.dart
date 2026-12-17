// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/features/connect/presentation/connect_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_tix.dart';
import '../../../helpers/stores.dart';

void main() {
  late FakeTix server;
  late MemorySecretStore secrets;
  const strong = 'a long enough password';

  setUp(() {
    server = FakeTix()..signUpOpen = true;
    secrets = MemorySecretStore();
  });

  Map<String, Object?> options({
    Map<String, Object?>? signUp = const {'role': 'viewer'},
    String passwordLogin = 'allowed',
  }) => {'password_login': passwordLogin, 'sign_up': ?signUp};

  final offer = find.byKey(const Key('connect.signUp'));
  final back = find.byKey(const Key('connect.signUpCancel'));
  final submit = find.byKey(const Key('connect.submit'));
  final email = find.byKey(const Key('connect.email'));
  final handle = find.byKey(const Key('connect.signUpHandle'));
  final password = find.byKey(const Key('connect.password'));
  final confirm = find.byKey(const Key('connect.signUpConfirm'));
  final error = find.byKey(const Key('connect.error'));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The connect screen on the sign-in method with the server typed and its
  /// options read.
  Future<ProviderContainer> signInAt(
    WidgetTester tester, {
    Size size = phone,
  }) async {
    final c = await pumpScreen(
      tester,
      const ConnectScreen(),
      size: size,
      overrides: fakeOverrides(server, secrets: secrets),
    );
    await tester.enterText(find.byKey(const Key('connect.url')), 'tix.example');
    await tap(tester, find.text('Sign in'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> fill(
    WidgetTester tester, {
    String address = 'bo@example.com',
    String pw = strong,
    String? again,
  }) async {
    await tester.enterText(email, address);
    await tester.enterText(handle, 'bo');
    await tester.enterText(password, pw);
    await tester.enterText(confirm, again ?? pw);
  }

  /// The error text [field] shows under itself, null when none.
  String? errorUnder(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).decoration?.errorText;

  group('offered only when the server says so', () {
    testWidgets('not offered when the options carry no sign_up', (
      tester,
    ) async {
      server.ssoOptions = options(signUp: null);
      await signInAt(tester);
      expect(password, findsOneWidget);
      expect(offer, findsNothing);
    });

    testWidgets('not offered by a tix without the options route', (
      tester,
    ) async {
      await signInAt(tester);
      expect(password, findsOneWidget);
      expect(offer, findsNothing);
    });

    testWidgets('not offered when the options cannot be read', (tester) async {
      server.publicRoutes.add(
        (o, path) => path == '/api/v1/auth/sso/options'
            ? FakeResponse(500, envelope('internal', 'boom'))
            : null,
      );
      await signInAt(tester);
      expect(offer, findsNothing);
    });

    testWidgets('not offered where password sign-in is off', (tester) async {
      server.ssoOptions = options(passwordLogin: 'disabled');
      await signInAt(tester);
      expect(offer, findsNothing);
    });
  });

  for (final MapEntry(key: width, value: size) in widths.entries) {
    testWidgets('$width: offered with the role, and opens its form', (
      tester,
    ) async {
      server.ssoOptions = options(
        signUp: {
          'role': 'viewer',
          'domains': ['example.org'],
        },
      );
      await signInAt(tester, size: size);
      expect(
        find.descendant(of: offer, matching: find.text('Create an account')),
        findsOneWidget,
      );
      await tap(tester, offer);
      expect(
        tester.widget<Text>(find.byKey(const Key('connect.signUpRole'))).data,
        'New accounts start as viewer.',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('connect.signUpDomains')))
            .data,
        'Only addresses at example.org are accepted.',
      );
      expect(confirm, findsOneWidget);
      expect(
        find.descendant(of: submit, matching: find.text('Create account')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('connect.remember')), findsNothing);
      expect(tester.takeException(), isNull);
      await tap(tester, back);
      expect(confirm, findsNothing);
      expect(
        find.descendant(of: submit, matching: find.text('Sign in')),
        findsOneWidget,
      );
    });

    testWidgets('$width: a created account is signed in and its session '
        'kept in secure storage', (tester) async {
      server.ssoOptions = options();
      final c = await signInAt(tester, size: size);
      await tap(tester, offer);
      await fill(tester);
      await tap(tester, submit);
      expect(server.signUps.single['handle'], 'bo');
      expect(
        c.read(sessionControllerProvider).value?.connection.email,
        'bo@example.com',
      );
      expect(secrets.values.values, contains(server.sessions.keys.single));
    });

    testWidgets('$width: a server refusal is shown under its field', (
      tester,
    ) async {
      server.ssoOptions = options();
      await signInAt(tester, size: size);
      await tap(tester, offer);
      await fill(tester, pw: 'short');
      await tap(tester, submit);
      expect(
        errorUnder(tester, password),
        'password must be at least 12 characters',
      );
      expect(errorUnder(tester, email), isNull);
      expect(error, findsNothing);
      expect(
        tester.widget<TextField>(email).controller?.text,
        'bo@example.com',
      );
      expect(server.requestsTo('/api/v1/auth/login'), isEmpty);
      expect(secrets.values, isEmpty);
    });
  }

  testWidgets('an address refusal is shown under the address', (tester) async {
    server.ssoOptions = options();
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester, address: 'not-an-address');
    await tap(tester, submit);
    expect(errorUnder(tester, email), 'email is not valid');
    expect(errorUnder(tester, password), isNull);
  });

  testWidgets('a handle refusal is shown under the handle', (tester) async {
    server
      ..ssoOptions = options()
      ..publicRoutes.add(
        (o, path) => path == '/api/v1/auth/signup'
            ? const FakeResponse(400, {
                'error': {
                  'code': 'invalid',
                  'message': 'handle may hold a-z, 0-9, dot, dash, underscore',
                  'details': {'field': 'handle'},
                },
              })
            : null,
      );
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester);
    await tap(tester, submit);
    expect(
      errorUnder(tester, handle),
      'handle may hold a-z, 0-9, dot, dash, underscore',
    );
  });

  testWidgets('a refusal naming a field the form does not draw is shown '
      'below it', (tester) async {
    server
      ..ssoOptions = options()
      ..publicRoutes.add(
        (o, path) => path == '/api/v1/auth/signup'
            ? const FakeResponse(400, {
                'error': {
                  'code': 'invalid',
                  'message': 'surface is unknown',
                  'details': {'field': 'surface'},
                },
              })
            : null,
      );
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester);
    await tap(tester, submit);
    expect(tester.widget<Text>(error).data, contains('surface is unknown'));
  });

  testWidgets('different passwords are shown under the second, and nothing '
      'is sent', (tester) async {
    server.ssoOptions = options();
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester, again: '$strong!');
    await tap(tester, submit);
    expect(errorUnder(tester, confirm), 'The two passwords do not match.');
    expect(errorUnder(tester, password), isNull);
    expect(server.signUps, isEmpty);
  });

  testWidgets('any other failure says the account could not be created, '
      'with the reason', (tester) async {
    server.ssoOptions = options();
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester);
    server.publicRoutes.add(
      (o, path) => path == '/api/v1/auth/signup'
          ? FakeResponse(
              429,
              envelope('precondition_failed', 'too many sign-ups'),
            )
          : null,
    );
    await tap(tester, submit);
    final text = tester.widget<Text>(error).data!;
    expect(text, startsWith('Could not create the account.'));
    expect(text, contains('too many sign-ups'));
    expect(secrets.values, isEmpty);
  });

  testWidgets('a network failure says the account could not be created and '
      'why', (tester) async {
    server.ssoOptions = options();
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester);
    server.publicRoutes.add(
      (o, path) => path == '/api/v1/auth/signup'
          ? throw DioException.connectionError(
              requestOptions: o,
              reason: 'offline',
            )
          : null,
    );
    await tap(tester, submit);
    final text = tester.widget<Text>(error).data!;
    expect(text, startsWith('Could not create the account.'));
    expect(text, contains('reach'));
    expect(confirm, findsOneWidget);
  });

  testWidgets('sign-up turned off since the options were read hides the '
      'option again', (tester) async {
    server.ssoOptions = options();
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester);
    server
      ..signUpOpen = false
      ..ssoOptions = options(signUp: null);
    await tap(tester, submit);
    expect(
      tester.widget<Text>(error).data,
      startsWith('Could not create the account.'),
    );
    expect(confirm, findsNothing);
    expect(offer, findsNothing);
  });

  testWidgets('a sign-up whose sign-in fails goes back to sign-in with the '
      'address kept', (tester) async {
    server
      ..ssoOptions = options()
      ..accounts['bo@example.com'] = FakeAccount(password: 'their own one');
    await signInAt(tester);
    await tap(tester, offer);
    await fill(tester, address: 'Bo@Example.com');
    await tap(tester, submit);
    expect(confirm, findsNothing);
    expect(offer, findsOneWidget);
    expect(tester.widget<TextField>(email).controller?.text, 'bo@example.com');
    final text = tester.widget<Text>(error).data!;
    expect(text, contains('The sign-up was sent'));
    expect(text, contains(FakeTix.signUpMessage));
    expect(secrets.values, isEmpty);
  });
}
