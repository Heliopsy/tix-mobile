// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/foundation.dart';
import 'package:tix_mobile/src/core/config/server_url.dart';

/// App locations.
abstract final class Routes {
  /// The component gallery, routed only in debug and profile builds or
  /// with `--dart-define=TIX_GALLERY=true`.
  static const gallery = '/gallery';

  /// Whether [gallery] is routed in this build.
  static const bool galleryEnabled =
      kDebugMode || kProfileMode || bool.fromEnvironment('TIX_GALLERY');

  /// Shown while the saved session loads.
  static const splash = '/';

  /// Shown while the app moves to another context.
  static const switching = '/switching';

  /// Add the first instance.
  static const connect = '/connect';

  /// Connect with a QR code, signed in or not; a pairing link to confirm
  /// travels as the route's extra, never in the location.
  static const pair = '/pair';

  /// Add one more instance while signed in to another.
  static const addServer = '/connect?add=1';

  /// Every project.
  static const projects = '/projects';

  /// Every task, as a list, a board or lanes.
  static const tasks = '/tasks';

  /// The task screen opened on the saved filter [nameOrId].
  static String tasksFiltered(String nameOrId) =>
      Uri(path: tasks, queryParameters: {'filter': nameOrId}).toString();

  /// Task templates.
  static const templates = '/templates';

  /// The reader's open assigned work by deadline.
  static const myWork = '/mine';

  /// The caller's inbox.
  static const inbox = '/inbox';

  /// Notifications on this device, inbox kinds and personal channels.
  static const notificationSettings = '/settings/notifications';

  /// The personal notification channel [id].
  static String channel(String id) =>
      '$notificationSettings/channels/${Uri.encodeComponent(id)}';

  /// Every management area the credential can use.
  static const manage = '/manage';

  /// The tenant's workflows.
  static const workflows = '/manage/workflows';

  /// The installation's status report.
  static const manageStatus = '/manage/status';

  /// Bundles out of and into the tenant.
  static const manageBundles = '/manage/bundles';

  /// A snapshot imported into the tenant.
  static const manageSnapshot = '/manage/import';

  /// The projects whose custom fields can be managed.
  static const fieldProjects = '/manage/fields';

  /// Everything a person can set, on this device and on the server.
  static const settings = '/settings';

  /// The saved instances and their connections.
  static const instances = '/settings/instances';

  /// The reader's saved filters, kept with their account.
  static const savedFilters = '/settings/filters';

  /// What the app is, its versions, links and the bug report.
  static const about = '/settings/about';

  /// The tenant's webhook endpoints and delivery log.
  static const webhooks = '/manage/webhooks';

  /// The tenant's external sync sources and runs.
  static const sync = '/manage/sync';

  /// How long the tenant keeps its logs.
  static const retention = '/manage/retention';

  /// The tenant's housekeeping rules.
  static const housekeeping = '/manage/housekeeping';

  /// The tenant's trash.
  static const trash = '/manage/trash';

  /// Where the audit log used to be, under Manage; redirects to [activity].
  static const audit = '/manage/audit';

  /// Activity: the tenant's audit feed, every change newest first, as the
  /// web names it.
  static const activity = '/activity';

  /// Activity narrowed by the activity filter expression [filter]; [from]
  /// names the project the reader came from, which Activity offers as a
  /// quick filter.
  static String activityFiltered(String filter, {String from = ''}) {
    final params = {
      if (filter.isNotEmpty) 'filter': filter,
      if (from.isNotEmpty) 'from': from,
    };
    if (params.isEmpty) return activity;
    return Uri(path: activity, queryParameters: params).toString();
  }

  /// Live events: the tenant's raw event stream as it happens, listed
  /// under Manage.
  static const events = '/events';

  /// Where the raw event stream used to be; redirects to [events].
  static const legacyWatch = '/watch';

  /// Throughput, lead time, where the work is and who moved it, as the web's
  /// Statistics screen.
  static const stats = '/stats';

  /// A person or agent of the tenant, by id or handle.
  static String actor(String idOrHandle) =>
      '/actors/${Uri.encodeComponent(idOrHandle)}';

  /// The active server's version, whether it is up to date, how to upgrade
  /// it and what changed, as the web's Release screen.
  static const serverRelease = '/settings/release';

  /// The commands that connect a CLI, an MCP client or an agent to the
  /// active server, as the web's Connect an agent screen.
  static const connectAgent = '/settings/connect-agent';

  /// What stays available offline, its storage and sync.
  static const offline = '/settings/offline';

  /// Conflicts, changes waiting to sync, and the history of settled ones.
  static const conflicts = '/settings/conflicts';

  /// The query parameters that open the connect screen beside a session.
  static const connectParams = {
    'add',
    'instance',
    'connection',
    'url',
    'invite',
    'flow',
  };

  /// The connect screen going on with the connect flow [flow] under way,
  /// such as a pairing's sign-in asking for a second factor.
  static String continueFlow(String flow) =>
      Uri(path: connect, queryParameters: {'flow': flow}).toString();

  /// Add a connection to the saved instance [id].
  static String addConnection(String id) =>
      Uri(path: connect, queryParameters: {'instance': id}).toString();

  /// Sign in again for the connection [id], keeping it.
  static String reconnect(String id) =>
      Uri(path: connect, queryParameters: {'connection': id}).toString();

  /// Add the remote instance at [url], with a sign-in for [email].
  static String addInstanceAt(String url, {String email = ''}) => Uri(
    path: connect,
    queryParameters: {
      'url': normalizeServerUrl(url) ?? url.trim(),
      if (email.isNotEmpty) 'email': email,
    },
  ).toString();

  /// The caller's profile, tenants and account history.
  static const account = '/settings/account';

  /// The caller's calendar feed.
  static const calendar = '/settings/calendar';

  /// Setting up Reminders, DAVx5 or Thunderbird over CalDAV.
  static const otherApps = '/settings/other-apps';

  /// The caller's own API tokens.
  static const myTokens = '/settings/tokens';

  /// The tenant's users, roles and invites.
  static const users = '/manage/users';

  /// The account [id] of the tenant.
  static String user(String id) => '$users/${Uri.encodeComponent(id)}';

  /// Every API token of the tenant.
  static const tokens = '/manage/tokens';

  /// Exports and imports.
  static const transfer = '/manage/transfer';

  /// The export screen opened on [project], filtered by [query].
  static String exportTasks(String project, {String query = ''}) => Uri(
    path: transfer,
    queryParameters: {'project': project, if (query.isNotEmpty) 'q': query},
  ).toString();

  /// The import wizard, on [project] when given.
  static String importTasks([String project = '']) => project.isEmpty
      ? '$transfer/import'
      : Uri(
          path: '$transfer/import',
          queryParameters: {'project': project},
        ).toString();

  /// Accept the invite [link], adding its server when it is new.
  static String acceptInvite(String link) =>
      Uri(path: connect, queryParameters: {'invite': link}).toString();

  /// The tasks of the project [key].
  static String project(String key) => '/projects/${Uri.encodeComponent(key)}';

  /// The settings of the project [key].
  static String projectSettings(String key) => '${project(key)}/settings';

  /// Import and export, opened on the project [key].
  static String projectTransfer(String key) => '${project(key)}/transfer';

  /// The custom fields of the project [key].
  static String projectFields(String key) => '${project(key)}/fields';

  /// Who may use the project [key].
  static String projectAccess(String key) => '${project(key)}/access';

  /// The workflow [key], in its editor.
  static String workflow(String key) =>
      '$workflows/${Uri.encodeComponent(key)}';

  /// The task [ref] in the project [key].
  static String task(String key, String ref) =>
      '${project(key)}/tasks/${Uri.encodeComponent(ref)}';

  /// The dependency graph around the task [ref] in the project [key].
  static String taskGraph(String key, String ref) => '${task(key, ref)}/graph';

  // Wave 3: tenant and server administration, and the person's security.

  /// The signed-in person's second factor and SSH keys.
  static const security = '/settings/security';

  /// The active tenant's settings.
  static const manageTenant = '/manage/tenant';

  /// The hostnames of the active tenant.
  static const manageDomains = '/manage/domains';

  /// The server's version and the tenant's live connections.
  static const manageServer = '/manage/server';

  /// Every tenant, for a global admin.
  static const manageTenants = '/manage/tenants';

  /// The global admins.
  static const manageGlobalAdmins = '/manage/global-admins';

  /// The tenant [key], for a global admin.
  static String manageTenantDetail(String key) =>
      '$manageTenants/${Uri.encodeComponent(key)}';

  /// The settings of tenant [key].
  static String manageTenantSettings(String key) =>
      '${manageTenantDetail(key)}/settings';

  /// The users of tenant [key].
  static String manageTenantUsers(String key) =>
      '${manageTenantDetail(key)}/users';

  /// The log of the account [email].
  static String accountLog(String email) =>
      '/manage/accounts/${Uri.encodeComponent(email)}/log';
}

/// The screens the app can open on.
enum StartScreen {
  /// Every project, the default.
  projects(Routes.projects),

  /// Every task.
  tasks(Routes.tasks),

  /// The reader's assigned work.
  myWork(Routes.myWork),

  /// The inbox.
  inbox(Routes.inbox);

  StartScreen(this.route);

  /// Where it is.
  final String route;

  /// The screen named [name], or [projects] for none or an unknown name.
  static StartScreen named(String? name) =>
      values.firstWhere((s) => s.name == name, orElse: () => projects);
}
