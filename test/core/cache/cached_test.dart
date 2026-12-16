// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/cache/cached.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';

import '../../helpers/eventually.dart';

void main() {
  late List<String> saved;
  late Object? Function() answer;
  late int builds;

  final provider = FutureProvider.autoDispose<String>((ref) {
    builds++;
    final hit = saved.isEmpty ? null : saved.removeAt(0);
    return cachedFirst(
      ref: ref,
      cached: Future.syncValue(hit),
      fresh: () async {
        final a = answer();
        if (a is Exception) throw a;
        return a! as String;
      },
      onFresh: (_) {},
    );
  });

  setUp(() {
    saved = ['saved'];
    builds = 0;
  });

  test('not found after a saved copy rebuilds into the error', () async {
    answer = () => const TixException(TixErrorKind.notFound);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    expect(await container.read(provider.future), 'saved');
    await eventually(() => container.read(provider).hasError);
    expect(
      container.read(provider).error,
      isA<TixException>().having((e) => e.kind, 'kind', TixErrorKind.notFound),
    );
    expect(builds, 2);
  });

  test('an unreachable server keeps the saved copy', () async {
    answer = () => const TixException(TixErrorKind.network);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    expect(await container.read(provider.future), 'saved');
    await pumpEventQueue();
    expect(container.read(provider).value, 'saved');
    expect(builds, 1);
  });
}
