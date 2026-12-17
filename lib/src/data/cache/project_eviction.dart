// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:tix_mobile/src/data/cache/response_cache.dart';

/// Drops what was saved about projects the reader may no longer see, so a
/// project whose access was taken away is not drawn from a saved copy.
///
/// Writes waiting to be sent are kept: they live under
/// [CacheStore.syncPrefix], which [ResponseCache.removeWhere] never touches.
class ProjectEviction {
  /// Forgets from [_cache], then tells [onForget] which projects went, for
  /// what is kept outside the cache, such as the offline selection.
  ProjectEviction(this._cache, {this.onForget});

  final ResponseCache _cache;

  /// Called with the keys of the projects just forgotten.
  final Future<void> Function(Set<String> keys)? onForget;

  /// The saved project lists, whose pages name projects by `key`.
  static const listKeys = ['projects', 'projects/archived', 'projects/starred'];

  /// Forgets the projects [keys], their tasks, and every saved view and
  /// listing, which mix projects and are cheap to read again.
  Future<void> forget(Set<String> keys) async {
    if (keys.isEmpty) return;
    final lower = {for (final k in keys) k.toLowerCase()};
    await _cache.removeWhere((key) => _belongs(key, lower));
    for (final list in listKeys) {
      await _cache.rewrite(list, (json) => _without(json, lower));
    }
    await onForget?.call(keys);
  }

  /// Forgets the saved copies of the task [ref]: itself, its comments and
  /// its subtask tree.
  Future<void> forgetTask(String ref) {
    final lower = ref.toLowerCase();
    return _cache.removeWhere((key) {
      final k = key.toLowerCase();
      return k == 'task/$lower' || k.startsWith('task/$lower/');
    });
  }

  static final _taskKey = RegExp(r'^task/(.+)-\d+(/.*)?$');

  static bool _belongs(String key, Set<String> projects) {
    final k = key.toLowerCase();
    if (k.startsWith('view/') || k.startsWith('tasks?')) return true;
    for (final p in projects) {
      if (k == 'project/$p' || k.startsWith('project/$p/')) return true;
      if (k == 'tasks/$p') return true;
    }
    final task = _taskKey.firstMatch(k);
    return task != null && projects.contains(task[1]);
  }

  static Object? _without(Object? json, Set<String> projects) {
    if (json is! Map<String, Object?>) return json;
    final items = json['items'];
    if (items is! List) return json;
    return {
      ...json,
      'items': [
        for (final p in items)
          if (p is! Map || !projects.contains('${p['key']}'.toLowerCase())) p,
      ],
    };
  }
}
