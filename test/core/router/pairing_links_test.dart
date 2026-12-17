// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/platform/deep_links.dart';
import 'package:tix_mobile/src/core/router/pairing_links.dart';
import 'package:tix_mobile/src/core/router/routes.dart';

void main() {
  const channel = MethodChannel('tix/links-pairing-test');
  final link = Uri.parse('tix://pair?v=1&server=tix.example&tenant=t&code=c');

  Future<(GoRouter, DeepLinkIntake, ValueNotifier<AsyncValue<Object?>>)> pump(
    WidgetTester tester, {
    AsyncValue<Object?> session = const AsyncData(null),
    Uri? held,
  }) async {
    final intake = DeepLinkIntake(channel);
    addTearDown(intake.dispose);
    if (held != null) intake.deliver(held);
    final state = ValueNotifier<AsyncValue<Object?>>(session);
    addTearDown(state.dispose);
    final router = GoRouter(
      initialLocation: Routes.connect,
      routes: [
        GoRoute(path: Routes.connect, builder: (_, _) => const Text('connect')),
        GoRoute(path: Routes.pair, builder: (_, s) => Text('pair:${s.extra}')),
      ],
    );
    addTearDown(router.dispose);
    final links = PairingLinks(intake, router, state);
    addTearDown(links.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    return (router, intake, state);
  }

  testWidgets('a pairing link opens the pairing screen with it', (
    tester,
  ) async {
    final (router, intake, _) = await pump(tester);
    intake.deliver(link);
    await tester.pumpAndSettle();
    expect(find.text('pair:$link'), findsOneWidget);
    expect(router.canPop(), isTrue);
  });

  testWidgets('a link held before the router existed is shown', (tester) async {
    await pump(tester, held: link);
    await tester.pumpAndSettle();
    expect(find.text('pair:$link'), findsOneWidget);
  });

  testWidgets('a link waits until the saved session has loaded', (
    tester,
  ) async {
    final (_, intake, state) = await pump(
      tester,
      session: const AsyncLoading(),
    );
    intake.deliver(link);
    await tester.pumpAndSettle();
    expect(find.text('pair:$link'), findsNothing);
    state.value = const AsyncData(null);
    await tester.pumpAndSettle();
    expect(find.text('pair:$link'), findsOneWidget);
  });

  testWidgets('other links are left to the signed-in host', (tester) async {
    final (_, intake, _) = await pump(tester);
    intake.deliver(Uri.parse('tix://inbox'));
    await tester.pumpAndSettle();
    expect(find.text('connect'), findsOneWidget);
    expect(intake.take(), Uri.parse('tix://inbox'));
  });
}
