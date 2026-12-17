// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:tix_mobile/src/core/config/config.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show TaskImportInput;
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/cache/project_eviction.dart';
import 'package:tix_mobile/src/data/cache/response_cache.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/bulk.dart';
import 'package:tix_mobile/src/data/models/page.dart';
import 'package:tix_mobile/src/data/models/project.dart';
import 'package:tix_mobile/src/data/models/quick_preview.dart';
import 'package:tix_mobile/src/data/models/tag.dart';
import 'package:tix_mobile/src/data/models/task.dart';
import 'package:tix_mobile/src/data/offline/outbox.dart';
import 'package:tix_mobile/src/data/repositories/task_detail_repository.dart'
    show TaskDetailRepository;

/// Projects, tasks and the actors they name, for the active server.
///
/// Every read of a first page or a single record is kept in [_cache], and
/// each has a `cached…` twin that returns the last kept copy, for a screen
/// to draw before the server answers.
class TasksRepository {
  /// Reads through [_api], keeping copies in [_cache].
  TasksRepository(
    this._api,
    this._cache, {
    this._outbox,
    ProjectEviction? eviction,
  }) : _eviction = eviction ?? ProjectEviction(_cache);

  final TixApi _api;
  final ResponseCache _cache;
  final Outbox? _outbox;
  final ProjectEviction _eviction;
  final _actors = <String, Future<Actor>>{};

  static Page<Project> _projects(Object? json) => Page.fromJson(
    json! as Map<String, dynamic>,
    (e) => Project.fromJson(e! as Map<String, dynamic>),
  );

  static Page<Task> _tasks(Object? json) => Page.fromJson(
    json! as Map<String, dynamic>,
    (e) => Task.fromJson(e! as Map<String, dynamic>),
  );

  /// One page of projects, archived ones too when [archived]
  /// (`project.list`, `include_archived`).
  ///
  /// A first page that is the whole list drops the projects the saved list
  /// named and the server no longer shows ([forgetHidden]).
  Future<Page<Project>> projects({
    String? cursor,
    bool archived = false,
  }) async {
    final fresh = _api.project.list(
      cursor: cursor,
      limit: pageSize,
      includeArchived: archived ? true : null,
    );
    if (cursor != null) return await fresh;
    final key = archived ? 'projects/archived' : 'projects';
    final before = await _cache.stored(key, _projects);
    final page = await _cache.remember(
      key,
      fresh,
      (p) => p.toJson((e) => e.toJson()),
      decode: _projects,
    );
    if (page.nextCursor == null && before != null && !_cache.isStale(key)) {
      await forgetHidden(before.value.items, page.items, archived: archived);
    }
    return page;
  }

  /// Forgets the projects of [before] missing from the whole list [now].
  ///
  /// A list without archived projects also leaves out a project archived
  /// since, so there each missing project is read once: only one the
  /// server answers as not found is forgotten.
  Future<void> forgetHidden(
    Iterable<Project> before,
    Iterable<Project> now, {
    bool archived = false,
  }) async {
    final listed = {for (final p in now) p.key.toLowerCase()};
    final missing = {
      for (final p in before)
        if (!listed.contains(p.key.toLowerCase())) p.key,
    };
    if (missing.isEmpty) return;
    final gone = <String>{};
    for (final key in missing) {
      if (archived) {
        gone.add(key);
        continue;
      }
      try {
        await _api.project.show(key);
      } on TixException catch (e) {
        if (e.kind == TixErrorKind.notFound) gone.add(key);
      }
    }
    await _eviction.forget(gone);
  }

  /// Every project, kept under the first page's key as one page with no
  /// cursor, so the project list opened offline holds all of them.
  Future<List<Project>> allProjects() async {
    final before = await _cache.stored('projects', _projects);
    final all = <Project>[];
    String? cursor;
    do {
      final page = await _api.project.list(cursor: cursor, limit: pageSize);
      all.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    await _cache.keep(
      'projects',
      Page(items: all),
      (p) => p.toJson((e) => e.toJson()),
    );
    if (before != null) await forgetHidden(before.value.items, all);
    return all;
  }

  /// The first page of projects as last read, null when never read.
  Future<Page<Project>?> cachedProjects({bool archived = false}) =>
      _cache.peek(archived ? 'projects/archived' : 'projects', _projects);

  /// One page of the tasks in [project].
  Future<Page<Task>> tasks(String project, {String? cursor}) {
    final fresh = _api.task.list(
      project: [project],
      cursor: cursor,
      limit: pageSize,
    );
    if (cursor != null) return fresh;
    return _goneOnNotFound(
      _cache.remember(
        'tasks/$project',
        fresh,
        (p) => p.toJson((e) => e.toJson()),
        decode: _tasks,
      ),
      () => _eviction.forget({project}),
      project: project,
    );
  }

  static Future<T> _goneOnNotFound<T>(
    Future<T> read,
    Future<void> Function() forget, {
    String? project,
    String? task,
  }) async {
    try {
      return await read;
    } on TixException catch (e) {
      if (e.kind != TixErrorKind.notFound) rethrow;
      await forget();
      throw e.about(project: project, task: task);
    }
  }

  /// The first page of [project]'s tasks as last read, null when never read.
  Future<Page<Task>?> cachedTasks(String project) =>
      _cache.peek('tasks/$project', _tasks);

  /// How many of project [key]'s tasks are in an unfinished category.
  Future<int> projectOpenCount(String key) async =>
      (await _api.stats.read(project: key)).open;

  /// The task [ref], with the writes still waiting for it drawn on top. A
  /// draft made offline answers from the outbox; a draft already sent, from
  /// the task it became.
  Future<Task> task(String ref) async {
    final outbox = _outbox;
    final real = outbox?.realRef(ref) ?? ref;
    if (outbox != null && isDraftRef(real)) {
      return outbox.draft(real) ??
          (throw const TixException(TixErrorKind.notFound));
    }
    final task = await _goneOnNotFound(
      _cache.remember(
        'task/$real',
        _api.task.show(real),
        (t) => t.toJson(),
        decode: _task,
      ),
      () => _eviction.forgetTask(real),
      task: real,
    );
    return outbox?.overlay(task) ?? task;
  }

  /// The task [ref] as last read, null when never read.
  Future<Task?> cachedTask(String ref) async {
    final outbox = _outbox;
    final real = outbox?.realRef(ref) ?? ref;
    if (outbox != null && isDraftRef(real)) return outbox.draft(real);
    final task = await _cache.peek('task/$real', _task);
    return task == null ? null : outbox?.overlay(task) ?? task;
  }

  static Task _task(Object? json) =>
      Task.fromJson(json! as Map<String, dynamic>);

  /// The actor [id], fetched once per repository. While the server cannot
  /// be reached it comes from the kept actor list, when that names it.
  Future<Actor> actor(String id) => _actors[id] ??= _fetchActor(id);

  Future<Actor> _fetchActor(String id) async {
    try {
      return await _api.actor.show(id);
    } on TixException catch (e) {
      _actors.removeWhere((key, _) => key == id);
      if (!ResponseCache.isUnreachable(e)) rethrow;
      final kept = await _cache.stored(
        TaskDetailRepository.actorsKey,
        TaskDetailRepository.decodeActors,
      );
      final actor = kept?.value.where((a) => a.id == id).firstOrNull;
      if (actor == null) rethrow;
      return actor;
    } catch (_) {
      _actors.removeWhere((key, _) => key == id);
      rethrow;
    }
  }

  /// Creates a task in [project] from a quick-add [line], which the server
  /// parses: `Fix login !high #auth @raj due:fri`.
  /// Offline, it waits in the outbox and answers with a draft.
  Future<Task> quickAdd(String project, String line) =>
      create(CreateTaskRequest(title: line, projectRef: project, parse: true));

  /// Creates a task from [request] as it stands, or queues it as a draft
  /// when the server cannot be reached.
  Future<Task> create(CreateTaskRequest request) {
    final outbox = _outbox;
    if (outbox == null) return _api.task.create(request);
    return outbox.create(
      request.toJson(),
      online: (key) => _api.task.create(request, idempotencyKey: key),
    );
  }

  /// [page] with the writes waiting in the outbox drawn on its tasks.
  Page<Task> withQueued(Page<Task> page) {
    final outbox = _outbox;
    if (outbox == null) return page;
    return Page(
      items: [for (final t in page.items) outbox.overlay(t)],
      nextCursor: page.nextCursor,
    );
  }

  /// The tasks created offline in [project] and not yet sent.
  List<Task> drafts(String project) =>
      _outbox?.drafts(key: project) ?? const [];

  /// Every tag in the tenant.
  Future<List<Tag>> tags() async => (await _api.tag.list()).items;

  /// The tenant's actors, at most [max] of them.
  Future<List<Actor>> actors({int max = 2000}) async {
    final all = <Actor>[];
    String? cursor;
    do {
      final page = await _api.actor.list(cursor: cursor, limit: 500);
      all.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null && all.length < max);
    return all;
  }

  /// What the server would make of the quick-add [line] in [project], from
  /// a dry run of tix's import of a bare title and the line, which writes
  /// nothing.
  Future<QuickPreview> preview(String project, String line) async {
    final result = await _api.task.import(
      project,
      TaskImportInput(
        content: '$_plainTitle\n$line',
        format: 'lines',
        dryRun: true,
        preview: 2,
      ),
    );
    final rows = result.preview;
    if (rows.length < 2) throw StateError('dry run returned ${rows.length}');
    return QuickPreview(line: rows[1], plain: rows[0]);
  }

  static const _plainTitle = 'x';
}
