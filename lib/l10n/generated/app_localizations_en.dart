// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'tix';

  @override
  String get connectTitle => 'Connect to tix';

  @override
  String get connectAddTitle => 'Add an instance';

  @override
  String get connectIntro =>
      'Connect to a tix server with an API token or by signing in, or open a tix database on this device.';

  @override
  String get serverUrlLabel => 'Server address';

  @override
  String get serverUrlHint => 'https://tix.example.com';

  @override
  String get tokenLabel => 'API token';

  @override
  String get tokenHelp =>
      'Create one with tix token create, or under Tokens in the web app.';

  @override
  String get tokenTenantNote =>
      'A token opens the tenant it was made in. To add another tenant on this server, make a token there and paste it here.';

  @override
  String get contextNameLabel => 'Name (optional)';

  @override
  String get contextNameHelp => 'Shown in the switcher.';

  @override
  String helpAbout(String topic) {
    return 'Help: $topic';
  }

  @override
  String get helpServerBody =>
      'A tix server is the computer your team\'s tix runs on. Its address is the one you open tix with in a web browser, such as https://tix.example.com.\n\nDon\'t know it? Ask whoever runs tix for you. You can leave out https:// and the slash at the end.';

  @override
  String get helpKindTitle => 'Server or this device';

  @override
  String get helpKindBody =>
      'Server: connect to a tix someone runs for you or your team, and work on the same tasks as everyone else there.\n\nThis device: tix runs inside this app, on a database kept on this device. No server and no account needed, and nothing is shared with anyone.';

  @override
  String get helpMethodTitle => 'How to connect';

  @override
  String get helpMethodSignIn =>
      'Sign in: use the email and password you sign in to tix on the web with.';

  @override
  String get helpMethodToken =>
      'Token: paste an API token instead of a password. It stays connected until it is revoked, so it suits a device you keep.';

  @override
  String get helpMethodInvite =>
      'Invite: got an invite email? Paste its link and the server is filled in for you.';

  @override
  String get helpTokenBody =>
      'An API token is a long code that lets this app in without your password.\n\nCreate one on the API tokens page of tix on the web, or run tix token create wherever the tix command works. Copy it when it is shown: you only see it once.';

  @override
  String get helpEmailBody =>
      'The email address of your tix account, the one you sign in to tix on the web with.';

  @override
  String get helpPasswordBody =>
      'Your tix password, the same one as on the web. Forgotten it? Whoever runs your tix can reset it.';

  @override
  String get helpInviteBody =>
      'When someone invites you to tix, you get an email with a link. Paste that link here, or share it to tix from your mail app.\n\nThe server\'s address comes with the link, so you don\'t need to type it.';

  @override
  String get helpNameBody =>
      'A name for this connection, seen only in this app. Handy when you use more than one server or account. Leave it empty to use the server\'s address.';

  @override
  String get helpRememberBody =>
      'Signed in this way, the server keeps your session for longer, so you are asked for your password less often. How long is up to whoever runs your tix.\n\nTurn it off on a device other people use. Signing out ends the session either way.';

  @override
  String get helpTenantTitle => 'Tenants';

  @override
  String get helpTenantBody =>
      'One tix can hold several separate workspaces, called tenants, for example one per company or team. Each has its own projects and people.\n\nPick the one to open. You can add the others later.';

  @override
  String get connectButton => 'Connect';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get projectsEmpty => 'No projects yet.';

  @override
  String get tasksEmpty => 'No tasks in this project.';

  @override
  String get taskTitle => 'Task';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldAssignee => 'Assignee';

  @override
  String get fieldDue => 'Due';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldDescription => 'Description';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get noDueDate => 'No due date';

  @override
  String get noDescription => 'No description.';

  @override
  String priorityLabel(String priority) {
    String _temp0 = intl.Intl.selectLogic(priority, {
      '1': 'Highest',
      '2': 'High',
      '3': 'Normal',
      '4': 'Low',
      '5': 'Lowest',
      'other': 'None',
    });
    return '$_temp0';
  }

  @override
  String get quickAddTitle => 'Quick add';

  @override
  String get quickAddHint => 'Fix login !high #auth @raj due:fri +web ^web-3';

  @override
  String get quickAddHelp => '!priority  #tag  @assignee  due:date  ^parent';

  @override
  String get quickAddButton => 'Add';

  @override
  String get cancel => 'Cancel';

  @override
  String taskCreated(String ref) {
    return 'Created $ref';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get themeLabel => 'Colour scheme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get signOut => 'Sign out';

  @override
  String signOutBody(String server) {
    return 'This forgets this connection to $server on this device.';
  }

  @override
  String signedInAs(String handle) {
    return 'Signed in as $handle';
  }

  @override
  String get retry => 'Retry';

  @override
  String get loadMoreFailed => 'Couldn\'t load more.';

  @override
  String errorInvalid(String message) {
    return 'The server refused that: $message';
  }

  @override
  String get errorUnauthenticated =>
      'The server did not accept this connection. Check the token, or sign in again.';

  @override
  String get errorForbidden =>
      'Your role, or this token, does not allow that here.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorConflict =>
      'Someone changed this at the same time. Reload and try again.';

  @override
  String errorPrecondition(String message) {
    return 'That can\'t be done right now: $message';
  }

  @override
  String get errorServer => 'The server had a problem. Try again later.';

  @override
  String get errorNetwork =>
      'Couldn\'t reach the server. Check the address and your connection.';

  @override
  String get errorTimeout => 'The server took too long to answer.';

  @override
  String get errorNotTix => 'That address doesn\'t answer like a tix server.';

  @override
  String get errorBadUrl =>
      'Enter a server address, such as https://tix.example.com.';

  @override
  String get errorTokenRequired => 'Enter an API token.';

  @override
  String get errorUnknown => 'Something went wrong.';

  @override
  String errorRequestId(String id) {
    return 'Request $id.';
  }

  @override
  String get instanceRemote => 'Server';

  @override
  String get instanceLocal => 'This device';

  @override
  String get localUnavailableNote =>
      'Databases on this device need the tix engine built into the app, and this build was made without it.';

  @override
  String get methodToken => 'Token';

  @override
  String get methodSignIn => 'Sign in';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInHelp =>
      'A session lasts as long as the server allows, longer with Stay signed in. Use a token for a device that should stay connected for good.';

  @override
  String get staySignedIn => 'Stay signed in';

  @override
  String get staySignedInHelp =>
      'Keeps this device signed in for longer, where the server offers it. Turn it off on a shared device.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get localIntro =>
      'Create a new tix database or open one you already have.';

  @override
  String get dbNameLabel => 'Database name';

  @override
  String get dbNameHelp => 'Created in this app\'s documents folder.';

  @override
  String get localDefaultName => 'Local';

  @override
  String get localNewFile => 'New database…';

  @override
  String get localCreate => 'Create database';

  @override
  String get localOpenFile => 'Open a database file…';

  @override
  String get localListTenants => 'Show tenants';

  @override
  String get codeIntro =>
      'This account has a second factor. Enter the code from your authenticator app.';

  @override
  String get codeLabel => 'Code';

  @override
  String get codeHelp => 'Six digits, or one of your recovery codes.';

  @override
  String get verifyButton => 'Verify';

  @override
  String get chooseTenantIntro =>
      'You belong to more than one tenant here. Which one should this connection open?';

  @override
  String get pinLabel => 'Pin to this tenant';

  @override
  String get pinOnHelp =>
      'The connection stays in this tenant. Add another connection for another tenant.';

  @override
  String get pinOffHelp => 'Switch between your tenants from the switcher.';

  @override
  String get openButton => 'Open';

  @override
  String get localTenantsIntro => 'Open a tenant of this database.';

  @override
  String get newTenantTitle => 'New tenant';

  @override
  String get tenantKeyLabel => 'Key';

  @override
  String get tenantNameLabel => 'Name';

  @override
  String get createTenantButton => 'Create and open';

  @override
  String servedAt(String host) {
    return 'Served at $host';
  }

  @override
  String get addAsInstance => 'Add';

  @override
  String get instancesTitle => 'Instances';

  @override
  String get addInstance => 'Add an instance';

  @override
  String get instancesEmpty => 'No instances yet.';

  @override
  String get removeInstance => 'Remove instance';

  @override
  String removeInstanceBody(String name) {
    return 'This forgets $name and every connection to it on this device. Nothing on the server changes.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get removeConnection => 'Remove connection';

  @override
  String removeConnectionBody(String name) {
    return 'This forgets $name on this device.';
  }

  @override
  String get openTenant => 'Open a tenant';

  @override
  String get addConnection => 'Add a connection';

  @override
  String get useConnection => 'Use';

  @override
  String get makeSwitchable => 'Make switchable';

  @override
  String get pin => 'Pin to current tenant';

  @override
  String get signInAgain => 'Sign in again';

  @override
  String get switchable => 'Switchable';

  @override
  String get pinned => 'Pinned';

  @override
  String get switchContext => 'Switch instance or tenant';

  @override
  String get recentContexts => 'Recent';

  @override
  String get manageInstances => 'Manage instances';

  @override
  String instanceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instances',
      one: '1 instance',
      zero: 'No instances',
    );
    return '$_temp0';
  }

  @override
  String get errorBadCredentials =>
      'That email and password were not accepted.';

  @override
  String get errorEmailRequired => 'Enter your email.';

  @override
  String get errorPasswordRequired => 'Enter your password.';

  @override
  String get errorCodeRequired => 'Enter the code from your authenticator app.';

  @override
  String get errorSecondFactorSetup =>
      'This account must set up a second factor first. Sign in once in the browser to do that.';

  @override
  String get errorNewPasswordRequired => 'Enter a new password.';

  @override
  String get errorPasswordMismatch => 'The two passwords do not match.';

  @override
  String get passwordChangeTitle => 'Choose a new password';

  @override
  String get passwordChangeIntro =>
      'Your administrator asked you to replace your password before you go on.';

  @override
  String passwordChangeAs(String email) {
    return 'Signing in as $email';
  }

  @override
  String get newPasswordHelp =>
      'At least 12 characters, and not the one you have now.';

  @override
  String get newPasswordAgainLabel => 'New password again';

  @override
  String get passwordChangeSubmit => 'Save and sign in';

  @override
  String get helpNewPasswordBody =>
      'Your account was set up, or reset, with a password someone else knows, so tix asks you to choose your own before you go on.\n\nThe server decides what it accepts: at least 12 characters, and not the password you signed in with. The new one works everywhere you sign in to tix, the web included, from now on.';

  @override
  String get enrolTitle => 'Set up a second factor';

  @override
  String get enrolIntro =>
      'This tenant asks for a second factor and this account holds none yet. Add the key below to an authenticator app, then enter the code it shows.';

  @override
  String get enrolCodeHelp =>
      'Six digits, from the app you just added the key to.';

  @override
  String get helpSecondFactorBody =>
      'A second factor is a time-based code from an authenticator app, asked for after your password. It changes every 30 seconds.\n\nAdd the key to an app such as Aegis, 2FAS, Google Authenticator or your password manager, or open it there straight from this device. Keep the key private: anyone holding it can make your codes.';

  @override
  String get signInCodesIntro =>
      'You are signed in. Keep these codes somewhere safe: each one signs you in once if you lose the authenticator, and they are not shown again.';

  @override
  String get helpRecoveryCodesBody =>
      'Each code signs you in once in place of the authenticator\'s code. tix keeps only a fingerprint of them, so nothing can show them again.\n\nCopy them to a password manager or somewhere offline. If you lose them, make a new set on the Security screen.';

  @override
  String get errorTenantRequired => 'Enter a key for the tenant.';

  @override
  String get errorEngineUnavailable =>
      'Databases on this device are not available: this build was made without the tix engine.';

  @override
  String get localIntroImport =>
      'Create a new tix database or import one. The app works on its own copy, kept inside the app; export it to take your changes elsewhere.';

  @override
  String get localOpenInPlace =>
      'The file stays where it is, and changes are saved straight to it.';

  @override
  String get localImportFile => 'Import a database file…';

  @override
  String get exportDatabase => 'Export database…';

  @override
  String get databaseExported => 'Database exported.';

  @override
  String get localCopyNote => 'Copy kept in the app';

  @override
  String get back => 'Back';

  @override
  String get undo => 'Undo';

  @override
  String get close => 'Close';

  @override
  String get loading => 'Loading';

  @override
  String get moreInfo => 'More information';

  @override
  String get dueOverdue => 'overdue';

  @override
  String get dueToday => 'due today';

  @override
  String dueOn(String date) {
    return 'due $date';
  }

  @override
  String snoozedUntil(String date) {
    return 'snoozed until $date';
  }

  @override
  String get blockedByOther => 'Waiting on another task';

  @override
  String get starred => 'Starred';

  @override
  String get star => 'Star';

  @override
  String get unstar => 'Unstar';

  @override
  String get complete => 'Complete';

  @override
  String get reopen => 'Reopen';

  @override
  String get markDone => 'Mark done';

  @override
  String get snooze => 'Snooze';

  @override
  String get assign => 'Assign';

  @override
  String get filterHint => 'Filter, for example status:todo tag:ops';

  @override
  String get shortcutsTitle => 'Keyboard shortcuts';

  @override
  String get showShortcuts => 'Show keyboard shortcuts';

  @override
  String get openCommandPalette => 'Open the command palette';

  @override
  String get commandSearchHint => 'Type a command';

  @override
  String get commandNone => 'No command matches.';

  @override
  String get goProjects => 'Go to projects';

  @override
  String get goSettings => 'Go to settings';

  @override
  String get goInstances => 'Go to instances';

  @override
  String get commandsNavigate => 'Navigate';

  @override
  String get commandsTasks => 'Tasks';

  @override
  String get newTask => 'New task';

  @override
  String get refresh => 'Refresh';

  @override
  String get projectsEmptyBody =>
      'Create one with New project, in the browser or with tix project add.';

  @override
  String get tasksEmptyBody =>
      'Add a task with one line: a title, then !high, #tag, @handle or due:fri.';

  @override
  String get instancesEmptyBody =>
      'Add the tix server you work on, or a database on this device.';

  @override
  String projectsSubtitle(String tenant) {
    return 'Every project in $tenant';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get accountLabel => 'Account';

  @override
  String get galleryTitle => 'Components';

  @override
  String taskDetailActionsFor(String ref) {
    return 'Actions for $ref';
  }

  @override
  String get taskDetailActorSearch => 'Search by name or handle';

  @override
  String get taskDetailAdd => 'Add';

  @override
  String get taskDetailAddDependency => 'Add dependency';

  @override
  String get taskDetailAddSubtask => 'Add subtask';

  @override
  String get taskDetailAddTag => 'Add tag';

  @override
  String get taskDetailArtifactFile => 'file';

  @override
  String get taskDetailArtifactLog => 'log';

  @override
  String get taskDetailArtifactMetric => 'metric';

  @override
  String get taskDetailArtifactResult => 'result';

  @override
  String get taskDetailArtifacts => 'Artifacts';

  @override
  String get taskDetailArtifactSave => 'Save';

  @override
  String get taskDetailArtifactShow => 'Show';

  @override
  String get taskDetailArtifactUnreadable =>
      'This artifact\'s content cannot be read.';

  @override
  String get taskDetailAssigneeTitle => 'Assign';

  @override
  String taskDetailAttached(String name) {
    return 'Attached $name.';
  }

  @override
  String get taskDetailAttachFile => 'Attach file';

  @override
  String get taskDetailBlocked => 'Waiting on a task that is not finished.';

  @override
  String taskDetailChecklist(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get taskDetailClear => 'Clear';

  @override
  String get taskDetailCommands => 'Task';

  @override
  String get taskDetailCommentActions => 'Comment actions';

  @override
  String get taskDetailCommentAdded => 'Comment added.';

  @override
  String get taskDetailCommentDelete => 'Delete comment';

  @override
  String get taskDetailCommentDeleteBody =>
      'It disappears for everyone. This cannot be undone here.';

  @override
  String get taskDetailCommentDeleted => 'Comment deleted.';

  @override
  String get taskDetailCommentDeleteTitle => 'Delete this comment?';

  @override
  String get taskDetailCommentEdit => 'Edit comment';

  @override
  String get taskDetailCommentHint => 'Markdown works. @ names someone.';

  @override
  String get taskDetailCommentLabel => 'Comment';

  @override
  String get taskDetailComments => 'Comments';

  @override
  String get taskDetailCommentSend => 'Comment';

  @override
  String taskDetailCopied(String ref) {
    return 'Copied as $ref.';
  }

  @override
  String get taskDetailCopiedFrom => 'Copied from';

  @override
  String get taskDetailCopyAction => 'Copy';

  @override
  String get taskDetailCopyComments => 'Copy its comments';

  @override
  String get taskDetailCopyDependencies => 'Copy its dependencies';

  @override
  String get taskDetailCopyKeepStatus => 'Keep its status';

  @override
  String get taskDetailCopyLink => 'Link the copy to this task';

  @override
  String get taskDetailCopyNewTitle => 'Title of the copy';

  @override
  String get taskDetailCopyProject => 'Project';

  @override
  String get taskDetailCopyRef => 'Copy reference';

  @override
  String get taskDetailCopySubtasks => 'Copy its subtasks';

  @override
  String taskDetailCopyTitle(String ref) {
    return 'Copy $ref';
  }

  @override
  String get taskDetailCopyTo => 'Copy to…';

  @override
  String get taskMoveToProject => 'Move to project…';

  @override
  String taskMoveToProjectTitle(String ref) {
    return 'Move $ref to another project';
  }

  @override
  String taskMoveToProjectBody(String ref, String project) {
    return '$ref takes the next number in $project, and $ref keeps leading to it. Comments, history, links, tags and the assignee go with it. It keeps its status when $project\'s workflow has one of that name, else it starts in the first status. Custom fields $project does not define are left behind.';
  }

  @override
  String get taskMoveToProjectPick => 'Pick the project it moves to.';

  @override
  String get taskMoveToProjectAction => 'Move';

  @override
  String get taskMoveToProjectNone =>
      'There is no other project to move this to.';

  @override
  String taskMovedToProject(String from, String to) {
    return '$from is now $to.';
  }

  @override
  String get taskMovedToProjectStatus =>
      'It starts in the project\'s first status.';

  @override
  String taskMovedToProjectDropped(String fields) {
    return 'Left behind: $fields.';
  }

  @override
  String get taskMoveUnsupported =>
      'This server cannot move tasks to another project.';

  @override
  String get taskMoveKeywords => 'move project transfer relocate';

  @override
  String bulkMoveProjectTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count tasks to another project',
      one: 'Move 1 task to another project',
    );
    return '$_temp0';
  }

  @override
  String bulkMoveProjectBody(String project) {
    return 'Each task takes the next number in $project, and its old reference keeps leading to it. A status $project\'s workflow lacks starts over in its first status, and custom fields $project does not define are left behind. There is no Undo.';
  }

  @override
  String taskDetailCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailCreated => 'Created';

  @override
  String get taskDetailCurrent => 'Current';

  @override
  String get taskDetailDelete => 'Delete';

  @override
  String taskDetailDeleted(String ref) {
    return 'Deleted $ref.';
  }

  @override
  String get taskDetailDeleteForGood => 'Delete permanently';

  @override
  String get taskDetailDeletePermanentBody =>
      'It is removed for good, with its comments and history.';

  @override
  String taskDetailDeleteSubtasksBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count subtasks are deleted with it.',
      one: 'Its subtask is deleted with it.',
    );
    return '$_temp0';
  }

  @override
  String taskDetailDeleteTitle(String ref) {
    return 'Delete $ref?';
  }

  @override
  String get taskDetailDeleteTrashBody =>
      'It goes to the trash and can be restored.';

  @override
  String get taskDetailDependencies => 'Waiting on';

  @override
  String get taskDetailDependenciesInfo =>
      'This task waits until each task listed here reaches a finished state.';

  @override
  String taskDetailDependencyAdded(String ref) {
    return 'Now waiting on $ref.';
  }

  @override
  String taskDetailDependencyRemoved(String ref) {
    return 'No longer waiting on $ref.';
  }

  @override
  String get taskDetailDependsOn => 'Depends on';

  @override
  String get taskDetailDependsOnHint => 'A reference, for example infra-2';

  @override
  String get taskDetailDescriptionHint =>
      'Markdown. - [ ] makes a checklist item.';

  @override
  String get taskDetailDueClear => 'No due date';

  @override
  String get taskDetailDueNextWeek => 'Next week';

  @override
  String get taskDetailDueTitle => 'Due date';

  @override
  String get taskDetailDueToday => 'Today';

  @override
  String get taskDetailDueTomorrow => 'Tomorrow';

  @override
  String get taskDetailEdit => 'Edit';

  @override
  String get taskDetailEditDescription => 'Edit description';

  @override
  String get taskDetailEdited => 'edited';

  @override
  String taskDetailEditField(String name) {
    return 'Change $name';
  }

  @override
  String get taskDetailFileTooBig => 'Files over 1 MiB cannot be attached.';

  @override
  String get taskDetailHistory => 'History';

  @override
  String taskDetailHistoryChanged(String fields) {
    return 'changed $fields';
  }

  @override
  String get taskDetailHistoryCreated => 'created the task';

  @override
  String get taskDetailHistoryDeleted => 'deleted the task';

  @override
  String get taskDetailHistoryMore => 'Show older';

  @override
  String taskDetailHistoryMoved(String from, String to) {
    return 'moved it from $from to $to';
  }

  @override
  String get taskDetailHistoryRestored => 'restored the task';

  @override
  String get taskDetailJsonHelp =>
      'A JSON value: a number, a string in quotes, a list or an object';

  @override
  String get taskDetailMove => 'Move';

  @override
  String get taskDetailMoveComment => 'Comment';

  @override
  String get taskDetailMoveCommentHelp =>
      'This move needs a comment saying why.';

  @override
  String taskDetailMoved(String ref, String status) {
    return 'Moved $ref to $status.';
  }

  @override
  String get taskDetailMoveFrom => 'From';

  @override
  String get taskDetailMoveNeedsComment => 'Needs a comment';

  @override
  String taskDetailMoveStopped(String state, String reason) {
    return 'Stopped before $state: $reason';
  }

  @override
  String get taskDetailMoveTitle => 'Move';

  @override
  String taskDetailMoveTo(String state) {
    return 'Move to $state';
  }

  @override
  String taskDetailMoveVia(String states) {
    return 'via $states';
  }

  @override
  String get taskDetailNo => 'No';

  @override
  String get taskDetailNoArtifacts => 'No artifacts.';

  @override
  String get taskDetailNoComments => 'No comments yet.';

  @override
  String get taskDetailNoDependencies => 'Waiting on nothing.';

  @override
  String get taskDetailNoHistory => 'No history.';

  @override
  String get taskDetailNoMoves => 'The workflow allows no move from here.';

  @override
  String get taskDetailNoRepeat => 'Does not repeat';

  @override
  String get taskDetailNoSubtasks => 'No subtasks.';

  @override
  String get taskDetailOpen => 'Open';

  @override
  String get taskDetailParent => 'Subtask of';

  @override
  String get taskDetailPickDate => 'Pick a date…';

  @override
  String get taskDetailPickDateTime => 'Pick a date and time…';

  @override
  String get taskDetailPreview => 'Preview';

  @override
  String get taskDetailPriorityTitle => 'Priority';

  @override
  String get taskDetailProject => 'Project';

  @override
  String get taskDetailRefCopied => 'Reference copied.';

  @override
  String taskDetailRemoveDependency(String ref) {
    return 'Stop waiting on $ref';
  }

  @override
  String taskDetailRemoveTag(String tag) {
    return 'Remove $tag';
  }

  @override
  String get taskDetailRename => 'Rename';

  @override
  String get taskDetailRepeat => 'Repeats';

  @override
  String get taskDetailRepeatHelp =>
      'every day, every 2 weeks on mon,thu, every month on day 31, 3 days after done';

  @override
  String get taskDetailRepeatHint => 'every week';

  @override
  String get taskDetailRepeatInfo =>
      'Finishing a task with a rule creates the next one at once. Cancelling it does not. Empty stops the repeat.';

  @override
  String get taskDetailRepeats => 'Repeats';

  @override
  String get taskDetailRepeatTitle => 'Repeat rule';

  @override
  String get taskDetailSave => 'Save';

  @override
  String get taskDetailSaved => 'Saved.';

  @override
  String get taskDetailSnooze => 'Snooze';

  @override
  String taskDetailSnoozed(String when) {
    return 'Snoozed until $when.';
  }

  @override
  String get taskDetailSnoozeLater => 'Later today';

  @override
  String get taskDetailSnoozeNextWeek => 'Next week';

  @override
  String get taskDetailSnoozeTitle => 'Snooze until';

  @override
  String get taskDetailSnoozeTomorrow => 'Tomorrow morning';

  @override
  String get taskDetailStar => 'Star';

  @override
  String get taskDetailStarred => 'Starred.';

  @override
  String get taskDetailSubtaskAdded => 'Subtask added.';

  @override
  String get taskDetailSubtasks => 'Subtasks';

  @override
  String get taskDetailSubtasksInfo =>
      'The whole tree under this task. Three levels show at once, and a deeper level loads when you ask for it. The arrow beside a subtask folds its own subtasks away.';

  @override
  String taskDetailSubtasksOf(String ref) {
    return 'Subtasks of $ref';
  }

  @override
  String taskDetailShowSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count subtasks',
      one: 'Show 1 subtask',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailSubtasksShallow =>
      'This tree is too large to draw whole, so only direct subtasks are shown.';

  @override
  String get taskDetailDeleteAllSubtasksBody =>
      'Its subtasks are deleted with it, at every level.';

  @override
  String get taskDetailSystem => 'tix';

  @override
  String taskDetailTagAdded(String name) {
    return 'Tagged $name.';
  }

  @override
  String get taskDetailTagHint => 'A new name creates the tag';

  @override
  String taskDetailTagRemoved(String name) {
    return 'Removed $name.';
  }

  @override
  String get taskDetailTakePhoto => 'Take photo';

  @override
  String get taskDetailTitleLabel => 'Title';

  @override
  String get taskDetailUnassign => 'Unassign';

  @override
  String get taskDetailUnstar => 'Remove star';

  @override
  String get taskDetailUnstarred => 'Star removed.';

  @override
  String get taskDetailUpdated => 'Updated';

  @override
  String get taskDetailWake => 'Unsnooze';

  @override
  String get taskDetailWoken => 'Back in the lists.';

  @override
  String get taskDetailWrite => 'Write';

  @override
  String get taskDetailYes => 'Yes';

  @override
  String get boardAllEmpty => 'No tasks yet.';

  @override
  String get boardAllEmptyBody => 'Tasks from every project show here.';

  @override
  String get boardArrangement => 'Arrangement';

  @override
  String get boardAssignMe => 'Assign to me';

  @override
  String boardAssignedToMe(String ref) {
    return '$ref assigned to you';
  }

  @override
  String get boardCollapse => 'Collapse';

  @override
  String get boardColumnEmpty => 'Nothing here';

  @override
  String boardCompleted(String ref) {
    return '$ref completed';
  }

  @override
  String tasksHeldByAgent(int count) {
    return '$count held by an agent';
  }

  @override
  String get tasksSummaryNothingOpen => 'Nothing open.';

  @override
  String get tasksSummaryNothing => 'Nothing on the list.';

  @override
  String get tasksSummaryAllDone => 'All clear. Everything here is done.';

  @override
  String get tasksSummaryToGo => 'to go';

  @override
  String tasksSummaryDone(int count) {
    return '$count done';
  }

  @override
  String tasksSummaryProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'across $count projects',
      one: 'across 1 project',
    );
    return '$_temp0';
  }

  @override
  String tasksSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting on other tasks',
      one: '1 waiting on another task',
    );
    return '$_temp0';
  }

  @override
  String get tasksSummaryWaitingHint =>
      'Only tasks waiting on an unfinished dependency';

  @override
  String get tasksSummaryOpenOnly => 'open work only';

  @override
  String get tasksSummaryShowFinished => 'show finished too';

  @override
  String boardCount(int count, String more) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count$more tasks',
      one: '1$more task',
    );
    return '$_temp0';
  }

  @override
  String get boardExpand => 'Expand';

  @override
  String boardGroupMenu(String group) {
    return 'Arrange $group';
  }

  @override
  String boardHiddenCount(int count) {
    return 'Hidden: $count';
  }

  @override
  String get boardHide => 'Hide';

  @override
  String get boardLoadMore => 'Load more';

  @override
  String get boardMoveDown => 'Move down';

  @override
  String get boardMoveLeft => 'Move left';

  @override
  String get boardMoveRight => 'Move right';

  @override
  String boardMoveTitle(String ref) {
    return 'Move $ref to';
  }

  @override
  String get boardMoveTo => 'Move to…';

  @override
  String get boardMoveUp => 'Move up';

  @override
  String boardMoved(String ref, String status) {
    return '$ref moved to $status';
  }

  @override
  String get boardNext => 'Next task';

  @override
  String boardNoRoute(String ref) {
    return '$ref has no way there in its workflow';
  }

  @override
  String get boardOpen => 'Open';

  @override
  String get boardPrevious => 'Previous task';

  @override
  String get boardRefused =>
      'These projects run different workflows, so they cannot share one board. Narrow the filter to one workflow\'s projects to see a board.';

  @override
  String boardRefusedGroup(String workflow, String projects) {
    return '$workflow: $projects';
  }

  @override
  String boardReopened(String ref) {
    return '$ref reopened';
  }

  @override
  String get boardResetArrangement => 'Reset arrangement';

  @override
  String boardShowGroup(String group) {
    return 'Show $group';
  }

  @override
  String get boardSnoozeLater => 'Later today';

  @override
  String boardSnoozeTitle(String ref) {
    return 'Snooze $ref until';
  }

  @override
  String get boardSnoozeTomorrow => 'Tomorrow morning';

  @override
  String get boardSnoozeWeek => 'Next week';

  @override
  String boardSnoozed(String ref) {
    return '$ref snoozed';
  }

  @override
  String boardStarred(String ref) {
    return '$ref starred';
  }

  @override
  String boardStrays(String refs) {
    return 'Not on this board\'s columns: $refs';
  }

  @override
  String get boardSwitchProject => 'Switch project';

  @override
  String boardUnstarred(String ref) {
    return '$ref unstarred';
  }

  @override
  String get boardWake => 'Unsnooze';

  @override
  String get tickLockedWhy => 'Why this cannot be ticked';

  @override
  String tickCompleteTitle(String ref) {
    return 'Complete $ref';
  }

  @override
  String tickReopenTitle(String ref) {
    return 'Reopen $ref';
  }

  @override
  String tickLockedBody(String why) {
    return 'Not from here: $why.';
  }

  @override
  String get tickLockCannotMove => 'you cannot move tasks';

  @override
  String get tickLockNoWorkflow => 'its workflow could not be read';

  @override
  String get tickLockNoRouteDone => 'no route leads to done from here';

  @override
  String get tickLockNoRouteBack => 'no route leads back to an open state';

  @override
  String get tickLockFinishComment => 'finishing it needs a comment';

  @override
  String get tickLockReopenComment => 'reopening it needs a comment';

  @override
  String tickLockFinishScope(String scope) {
    return 'finishing it needs the $scope scope';
  }

  @override
  String tickLockReopenScope(String scope) {
    return 'reopening it needs the $scope scope';
  }

  @override
  String tickSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String boardWoken(String ref) {
    return '$ref unsnoozed';
  }

  @override
  String get bulkClear => 'Clear selection';

  @override
  String get bulkCopy => 'Copy to…';

  @override
  String bulkCopyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count tasks to',
      one: 'Copy 1 task to',
    );
    return '$_temp0';
  }

  @override
  String get bulkDelete => 'Delete';

  @override
  String get bulkDeleteBody =>
      'They go to the trash, and Undo brings them back.';

  @override
  String bulkDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count tasks?',
      one: 'Delete 1 task?',
    );
    return '$_temp0';
  }

  @override
  String bulkDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks changed',
      one: '1 task changed',
    );
    return '$_temp0';
  }

  @override
  String get bulkExit => 'Exit select mode';

  @override
  String get bulkExtendDown => 'Extend selection down';

  @override
  String get bulkExtendUp => 'Extend selection up';

  @override
  String get bulkMove => 'Move';

  @override
  String bulkMoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count tasks to',
      one: 'Move 1 task to',
    );
    return '$_temp0';
  }

  @override
  String bulkPartly(int count, String refused) {
    return '$count changed. Refused: $refused';
  }

  @override
  String get bulkSelect => 'Select';

  @override
  String get bulkSelectAll => 'Select all';

  @override
  String get bulkSelectMode => 'Select tasks';

  @override
  String bulkSelected(int count) {
    return '$count selected';
  }

  @override
  String get bulkTagAdd => 'Add tag';

  @override
  String get bulkTagRemove => 'Remove tag';

  @override
  String get filterBlocked => 'Waiting on';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterDelete => 'Delete filter';

  @override
  String get filterDeleteBody => 'Anyone it was shared with loses it too.';

  @override
  String filterDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get filterDueToday => 'Due today';

  @override
  String get filterDueWeek => 'Due this week';

  @override
  String get filterFinished => 'Finished';

  @override
  String get filterFocus => 'Filter tasks';

  @override
  String get filterMine => 'Mine';

  @override
  String get filterName => 'Name';

  @override
  String get filterNoMatch => 'Nothing matches this filter.';

  @override
  String get filterNoMatchBody => 'Change the filter or clear it.';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get filterRename => 'Rename';

  @override
  String get filterSave => 'Save filter';

  @override
  String get filterSaveTitle => 'Save this filter';

  @override
  String filterSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get filterShare => 'Share with everyone';

  @override
  String get filterShared => 'Share with everyone in the tenant';

  @override
  String get filterSharedHelp =>
      'Others see it under their saved filters; only you and administrators can change it.';

  @override
  String get filterSnoozed => 'Snoozed';

  @override
  String get filterUnshare => 'Stop sharing';

  @override
  String get filterSuggestions => 'Filter suggestions';

  @override
  String filterRemoveTerm(String term) {
    return 'Remove $term';
  }

  @override
  String get filterPickers => 'Filters';

  @override
  String get filterPickersHelp =>
      'Each choice replaces that part of the filter. Any takes it out.';

  @override
  String get filterAny => 'Any';

  @override
  String get filterTag => 'Tag';

  @override
  String get filterMe => 'Me';

  @override
  String get goMyWork => 'Go to My work';

  @override
  String get goTasks => 'Go to Tasks';

  @override
  String get groupNone => 'No grouping';

  @override
  String get groupProject => 'Group by project';

  @override
  String get groupStatus => 'Group by status';

  @override
  String get lanesEmpty => 'No tasks';

  @override
  String get lanesGroupBy => 'Group lanes by';

  @override
  String get lanesByProject => 'Project';

  @override
  String get lanesByTag => 'Tag';

  @override
  String get lanesNoTag => 'No tag';

  @override
  String lanesOnly(String name) {
    return 'Only tasks in $name';
  }

  @override
  String get myWorkEmpty => 'Nothing assigned to you.';

  @override
  String get myWorkEmptyBody =>
      'Open tasks assigned to you show here by deadline.';

  @override
  String get myWorkLater => 'Later';

  @override
  String get myWorkNoDate => 'No date';

  @override
  String get myWorkOverdue => 'Overdue';

  @override
  String get myWorkTitle => 'My work';

  @override
  String get myWorkToday => 'Today';

  @override
  String get myWorkWeek => 'This week';

  @override
  String projectOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open tasks',
      one: '1 open task',
    );
    return '$_temp0';
  }

  @override
  String get sortCreated => 'Created';

  @override
  String get sortDescending => 'Descending';

  @override
  String get sortMenu => 'Sort and group';

  @override
  String get sortNumber => 'Number';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortUpdated => 'Updated';

  @override
  String get sortUrgency => 'Urgency';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get viewBoard => 'Board';

  @override
  String get viewLanes => 'Lanes';

  @override
  String get viewList => 'List';

  @override
  String get viewSwitch => 'Switch view';

  @override
  String boardAssigned(String ref) {
    return '$ref assigned';
  }

  @override
  String get boardAssignTo => 'Assign to…';

  @override
  String get quickAddProject => 'Project';

  @override
  String get quickAddPickProject => 'Choose a project';

  @override
  String get quickAddNoProjects => 'There is no project to add to yet.';

  @override
  String get quickAddAnother => 'Add another';

  @override
  String get quickAddAnotherHelp => 'Stay open for the next line';

  @override
  String quickAddPreviewRefused(String reason) {
    return 'The server would refuse this: $reason';
  }

  @override
  String quickAddStatusNotStart(String status, String states) {
    return 'New tasks in this project cannot start in $status; they start in $states.';
  }

  @override
  String get quickAddPreviewOff =>
      'This connection cannot preview lines; adding still works.';

  @override
  String get quickAddOffline =>
      'Adding needs a connection to the server. The line is kept; try again when you are online.';

  @override
  String get quickAddChipPriority => 'priority';

  @override
  String get quickAddChipTag => 'tag';

  @override
  String get quickAddChipAssignee => 'assignee';

  @override
  String get quickAddChipDue => 'due';

  @override
  String get quickAddChipStatus => 'status';

  @override
  String get quickAddChipParent => 'parent';

  @override
  String get quickAddChipTitle => 'title';

  @override
  String get quickAddSuggestions => 'Suggestions';

  @override
  String get quickAddTemplates => 'From a template';

  @override
  String get quickAddManageTemplates => 'Templates';

  @override
  String get quickAddPaste => 'Quick add from the clipboard';

  @override
  String get quickAddClipboardEmpty => 'The clipboard holds no text.';

  @override
  String get addDetailsTitle => 'Add with details';

  @override
  String get addDetailsMore => 'More details';

  @override
  String get addDetailsTitleLabel => 'Title';

  @override
  String get addDetailsTitleHint => 'What needs doing?';

  @override
  String get addDetailsTitleRequired => 'A task needs a title.';

  @override
  String get addDetailsBody => 'Description';

  @override
  String get addDetailsBodyHint => 'Add a description';

  @override
  String get addDetailsPriority => 'Priority';

  @override
  String get addDetailsStatus => 'Starts in';

  @override
  String get addDetailsStatusLimited =>
      'This project\'s workflow starts new tasks only in these states.';

  @override
  String get addDetailsDue => 'Due date';

  @override
  String get addDetailsDuePick => 'Pick a date';

  @override
  String get addDetailsDueClear => 'Clear the due date';

  @override
  String get addDetailsAssignee => 'Assignee';

  @override
  String get addDetailsAssigneeHint => 'nobody yet';

  @override
  String get addDetailsAssigneeInfo =>
      'A person\'s or an agent\'s handle. Leave it empty and the task waits for whoever picks it up.';

  @override
  String get addDetailsTags => 'Tags';

  @override
  String get addDetailsTagsHint => 'comma separated';

  @override
  String get addDetailsMoreOptions => 'More options';

  @override
  String get addDetailsMoreOptionsHint => 'repeat, parent, dependencies, lease';

  @override
  String get addDetailsRepeat => 'Repeat when done';

  @override
  String get addDetailsRepeatHint =>
      'every week, every month on day 1, 3 days after done';

  @override
  String get addDetailsRepeatInfo =>
      'Finishing a repeating task creates the next one, with the same title, tags and assignee, due on the next date. Cancelling it ends the series.';

  @override
  String get addDetailsParent => 'Parent task';

  @override
  String get addDetailsParentInfo =>
      'Makes this a subtask of another task. Name it by its reference, the key and number on its row.';

  @override
  String get addDetailsDependsOn => 'Depends on';

  @override
  String get addDetailsDependsOnInfo =>
      'Tasks that have to be finished before this one can start, comma separated. The task is shown as waiting on them until they are.';

  @override
  String get addDetailsLease => 'Lease';

  @override
  String get addDetailsLeaseHint => 'Inherited';

  @override
  String get addDetailsLeaseInfo =>
      'How long a claim on this task holds before it expires, when the claim names no length of its own. Empty uses the project\'s, then an authored workflow\'s, then the tenant\'s. Never longer than the maximum.';

  @override
  String get addDetailsCreate => 'Create task';

  @override
  String get paletteGroupProjects => 'Projects';

  @override
  String get paletteGroupRecent => 'Recent tasks';

  @override
  String get paletteGroupContexts => 'Switch to';

  @override
  String get paletteGroupTheme => 'Colour scheme';

  @override
  String get paletteGroupTemplates => 'Templates';

  @override
  String paletteOpenTask(String ref) {
    return 'Open $ref';
  }

  @override
  String get paletteGoInbox => 'Go to inbox';

  @override
  String get paletteGoMyWork => 'Go to my work';

  @override
  String get paletteGoTemplates => 'Go to templates';

  @override
  String get paletteThemeLight => 'Light colour scheme';

  @override
  String get paletteThemeDark => 'Dark colour scheme';

  @override
  String get paletteThemeSystem => 'System colour scheme';

  @override
  String paletteUseTemplate(String name) {
    return 'New task from $name';
  }

  @override
  String get templatesTitle => 'Templates';

  @override
  String get templatesSubtitle => 'Tasks you add often, one tap away';

  @override
  String get templateNew => 'New template';

  @override
  String get templatesEmpty => 'No templates yet.';

  @override
  String get templatesEmptyBody =>
      'Save a task as a template to add it again in one tap.';

  @override
  String get templateEveryProject => 'All projects';

  @override
  String templateUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used once',
      zero: 'Never used',
    );
    return '$_temp0';
  }

  @override
  String templateSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtasks',
      one: '1 subtask',
    );
    return '$_temp0';
  }

  @override
  String get templateUse => 'Use';

  @override
  String get templateEdit => 'Edit template';

  @override
  String get templateDelete => 'Delete template';

  @override
  String templateDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get templateDeleteBody => 'Tasks made from it stay.';

  @override
  String templateDeleted(String name) {
    return 'Deleted $name';
  }

  @override
  String templateSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get templateName => 'Name';

  @override
  String get templateNameHelp =>
      'Unique in the tenant, at most 100 characters.';

  @override
  String get templateFromTask => 'From a task';

  @override
  String get templateFromScratch => 'From scratch';

  @override
  String get templateTaskRef => 'Task';

  @override
  String get templateTaskRefHelp =>
      'The reference of the task to keep, such as ops-12.';

  @override
  String get templateWithSubtasks => 'Keep its subtasks';

  @override
  String get templateTenantWide => 'Share with every project';

  @override
  String get templateDueIn => 'Due in';

  @override
  String get templateDueInHelp =>
      'How long after a use the task falls due, such as 3d or 2w. Empty for none.';

  @override
  String get templateScratchNote =>
      'tix keeps templates from tasks, so this also adds the task to the project.';

  @override
  String get templateTitle => 'Title';

  @override
  String templateTitleHelp(String date, String n, String project) {
    return '$date, $n and $project are filled in on each use.';
  }

  @override
  String get templateBody => 'Description';

  @override
  String get templatePriority => 'Priority';

  @override
  String get templateTags => 'Tags';

  @override
  String get templateTagsHelp => 'Separated by spaces or commas.';

  @override
  String get templateRecurrence => 'Repeats';

  @override
  String get templateRecurrenceHelp => 'Such as every 2 weeks. Empty for none.';

  @override
  String get templateSave => 'Save';

  @override
  String get templateCreate => 'Save template';

  @override
  String get templateRecentTasks => 'Recently opened';

  @override
  String get appShortcutInbox => 'Inbox';

  @override
  String get appShortcutMyWork => 'My work';

  @override
  String get templateDeleteAction => 'Delete';

  @override
  String get templateMore => 'More actions';

  @override
  String templateGeneralError(String reason) {
    return 'Could not save: $reason';
  }

  @override
  String get goInbox => 'Go to inbox';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get inboxAll => 'All';

  @override
  String get inboxUnreadFilter => 'Unread';

  @override
  String get inboxShowUnread => 'Show unread only';

  @override
  String get inboxUnread => 'unread';

  @override
  String get inboxAllCaughtUp => 'All caught up';

  @override
  String inboxUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
    );
    return '$_temp0';
  }

  @override
  String get inboxToday => 'Today';

  @override
  String get inboxYesterday => 'Yesterday';

  @override
  String get inboxEarlier => 'Earlier';

  @override
  String get inboxEmpty => 'Nothing here yet.';

  @override
  String get inboxEmptyBody =>
      'When somebody mentions you, assigns you a task or comments on one you follow, it shows up here.';

  @override
  String get inboxEmptyUnread => 'Nothing unread.';

  @override
  String get inboxEmptyFiltered => 'Nothing of these kinds.';

  @override
  String get inboxSomebody => 'Somebody';

  @override
  String inboxWhatMention(String who) {
    return '$who mentioned you';
  }

  @override
  String inboxWhatAssigned(String who) {
    return '$who assigned you';
  }

  @override
  String inboxWhatComment(String who) {
    return '$who commented';
  }

  @override
  String inboxWhatStatus(String who) {
    return '$who moved it';
  }

  @override
  String inboxWhatOther(String who) {
    return '$who changed it';
  }

  @override
  String get inboxMovedTo => 'moved to';

  @override
  String get inboxTaskGone => 'A task that has been deleted';

  @override
  String get inboxNow => 'now';

  @override
  String inboxMinutesAgo(int n) {
    return '$n min';
  }

  @override
  String inboxHoursAgo(int n) {
    return '$n h';
  }

  @override
  String get inboxItemActions => 'Actions';

  @override
  String get inboxOpenTask => 'Open task';

  @override
  String get inboxMarkRead => 'Mark read';

  @override
  String get inboxMarkUnread => 'Mark unread';

  @override
  String get inboxMarkAllRead => 'Mark all read';

  @override
  String inboxMarkedAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marked $count items read',
      one: 'Marked 1 item read',
    );
    return '$_temp0';
  }

  @override
  String inboxMuteKind(String kind) {
    return 'Stop $kind in the inbox';
  }

  @override
  String inboxMuted(String kind) {
    return '$kind no longer reach your inbox';
  }

  @override
  String get inboxKindMention => 'Mentions';

  @override
  String get inboxKindAssigned => 'Assignments';

  @override
  String get inboxKindComment => 'Comments';

  @override
  String get inboxKindStatus => 'Status changes';

  @override
  String get inboxKindMentionHelp =>
      'Somebody writes @you in a comment or a description.';

  @override
  String get inboxKindAssignedHelp => 'A task is assigned to you.';

  @override
  String get inboxKindCommentHelp =>
      'Somebody comments on a task you are assigned to or starred.';

  @override
  String get inboxKindStatusHelp =>
      'A task assigned to you moves to another status.';

  @override
  String get inboxKindsTitle => 'Inbox';

  @override
  String get inboxKindsSubtitle =>
      'What creates an item in your inbox, on every device.';

  @override
  String get inboxKindsInfo =>
      'Stored on the server, as under Settings, Inbox in the web app. Off, a kind creates no item; items already in your inbox stay. Your own changes never appear.';

  @override
  String get inboxSummaryOverdue => 'Overdue';

  @override
  String get inboxSummaryDueToday => 'Due today';

  @override
  String get inboxSummaryOpen => 'Open';

  @override
  String get inboxSummaryDoneWeek => 'Done in 7 days';

  @override
  String inboxCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'todo': 'To do',
      'inProgress': 'In progress',
      'blocked': 'Blocked',
      'waiting': 'Waiting',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get inboxChannelsTitle => 'Channels';

  @override
  String get inboxChannelsSubtitle =>
      'Deliver your inbox to Slack, Discord, ntfy or any URL.';

  @override
  String get inboxChannelsInfo =>
      'A channel is yours alone: it receives only your items, of the kinds it lists, and nothing of a kind you stopped above. The server posts each item as it is written.';

  @override
  String get inboxChannelsEmpty => 'No channels yet.';

  @override
  String get inboxChannelAdd => 'Add channel';

  @override
  String get inboxChannelEdit => 'Edit channel';

  @override
  String get inboxChannelSave => 'Save';

  @override
  String get inboxChannelSaved => 'Channel saved';

  @override
  String inboxChannelAdded(String name) {
    return 'Added $name';
  }

  @override
  String get inboxChannelName => 'Name';

  @override
  String get inboxChannelNameHint => 'My Slack';

  @override
  String get inboxChannelUrl => 'Address';

  @override
  String get inboxChannelUrlHelp =>
      'The webhook or topic URL. It must be https.';

  @override
  String get inboxChannelFormat => 'Format';

  @override
  String get inboxChannelFormatGeneric => 'Signed JSON';

  @override
  String get inboxChannelKinds => 'Kinds';

  @override
  String get inboxChannelAllKinds => 'Every kind';

  @override
  String get inboxChannelOff => 'Off';

  @override
  String get inboxChannelSecretTitle => 'Signing secret';

  @override
  String get inboxChannelSecretBody =>
      'tix signs every signed JSON message with this secret. Copy it now: it is not shown again.';

  @override
  String get inboxChannelSecretCopy => 'Copy';

  @override
  String get inboxChannelSecretDone => 'Done';

  @override
  String get inboxChannelAbout => 'Channel';

  @override
  String get inboxChannelActive => 'On';

  @override
  String get inboxChannelActiveHelp => 'Off, the channel receives nothing.';

  @override
  String get inboxChannelTest => 'Send test';

  @override
  String get inboxChannelTestQueued => 'Test message queued';

  @override
  String get inboxChannelDeliveries => 'Deliveries';

  @override
  String get inboxChannelDeliveriesSubtitle => 'Newest first.';

  @override
  String get inboxChannelNoDeliveries => 'Nothing delivered yet.';

  @override
  String get inboxChannelGone => 'This channel no longer exists.';

  @override
  String get inboxChannelDangerZone => 'Danger zone';

  @override
  String get inboxChannelDelete => 'Delete channel';

  @override
  String inboxChannelDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get inboxChannelDeleteBody =>
      'The channel and its delivery log are removed. This cannot be undone.';

  @override
  String inboxChannelDeleted(String name) {
    return 'Deleted $name';
  }

  @override
  String get inboxDeliveryDelivered => 'delivered';

  @override
  String get inboxDeliveryFailed => 'failed';

  @override
  String get inboxDeliveryPending => 'pending';

  @override
  String get inboxDeliveryTest => 'Test message';

  @override
  String get inboxDeliveryItem => 'Inbox item';

  @override
  String inboxDeliveryAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get inboxDeliveryRedeliver => 'Redeliver';

  @override
  String get inboxDeliveryRequeued => 'Queued again';

  @override
  String get liveUpdated => 'Updated';

  @override
  String liveNewAbove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new, show',
      one: '1 new, show',
    );
    return '$_temp0';
  }

  @override
  String get liveChangedElsewhere =>
      'This changed elsewhere. Your edits are kept.';

  @override
  String liveChangedElsewhereBy(String handle) {
    return '@$handle changed this. Your edits are kept.';
  }

  @override
  String get liveKeepEditing => 'Keep editing';

  @override
  String get liveReload => 'Reload';

  @override
  String get notifSettingsTitle => 'Notifications';

  @override
  String get notifSettingsSubtitle =>
      'On this device, inbox kinds and channels';

  @override
  String get notifDeviceTitle => 'On this device';

  @override
  String get notifDeviceSubtitle => 'For the active instance and tenant.';

  @override
  String get notifDeviceInfo =>
      'Shown while the app is open or was put away a moment ago. A closed app cannot be told: tix has no push service yet. Channels below deliver everywhere.';

  @override
  String get notifEnabled => 'Notify me about new inbox items';

  @override
  String get notifEnabledHelp => 'Tap a notification to open the task.';

  @override
  String get notifBlocked => 'Notifications are blocked for tix.';

  @override
  String get notifBlockedHelp =>
      'Allow notifications for tix in the system settings, then turn this on again.';

  @override
  String get notifNudge =>
      'Get a notification when something new reaches your inbox.';

  @override
  String get notifTurnOn => 'Turn on';

  @override
  String get notifNotNow => 'Not now';

  @override
  String notifMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more inbox items',
      one: '1 more inbox item',
    );
    return '$_temp0';
  }

  @override
  String get notifMoreBody => 'Open the inbox to see them.';

  @override
  String get themeOled => 'OLED';

  @override
  String get themeDim => 'Low contrast';

  @override
  String get themeSystemOled => 'System, OLED when dark';

  @override
  String get goAbout => 'About tix';

  @override
  String get aboutTagline => 'The tix client for phones and desktops';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutIntro =>
      'tix-mobile is the app for tix, the open source task tracker. It works with any tix server, or runs tix on this device with no server at all. The server decides what happens to your work, so tasks behave exactly as they do in tix\'s web app and on the command line.';

  @override
  String get aboutVersions => 'Versions';

  @override
  String get releaseTitle => 'Server release';

  @override
  String get releaseSubtitle =>
      'The version this server runs and whether a newer one is out';

  @override
  String get goRelease => 'Go to Server release';

  @override
  String get releaseIntro =>
      'What this installation is running, and what the newest published release says about itself.';

  @override
  String get releaseStatus => 'Status';

  @override
  String get releaseUpdateAvailable => 'Update available';

  @override
  String releaseAvailable(String version) {
    return 'v$version is available';
  }

  @override
  String releaseRunsOlder(String version) {
    return 'This installation runs v$version. The commands below install the newer release.';
  }

  @override
  String get releaseUpToDate => 'Up to date';

  @override
  String get releaseCurrentTitle => 'This installation is up to date';

  @override
  String releaseNewest(String version) {
    return 'v$version is the newest published release.';
  }

  @override
  String get releaseNotComparable => 'Not comparable';

  @override
  String get releaseUnknownTitle => 'This build\'s version cannot be compared';

  @override
  String releaseUnknown(String latest, String running) {
    return 'v$latest is the newest published release, and v$running is not a version number it can be ordered against.';
  }

  @override
  String get releaseCheckFailed => 'Check failed';

  @override
  String get releaseFailedTitle => 'The release feed could not be reached';

  @override
  String get releaseFailed =>
      'That is the ordinary case for an isolated network. The server tries again within six hours.';

  @override
  String get releaseNotChecked => 'Not checked';

  @override
  String get releasePendingTitle => 'Not checked yet';

  @override
  String get releasePending =>
      'The server asks the release feed in the background. Pull to refresh in a moment.';

  @override
  String get releaseRunningHere => 'Running here';

  @override
  String get releaseNewestPublished => 'Newest published';

  @override
  String get releaseNotKnown => 'not known';

  @override
  String get releaseCheckedNote =>
      'Checked against the public release feed at most every six hours, from the server rather than this device.';

  @override
  String get releaseHowToUpgrade => 'How to upgrade';

  @override
  String get releaseUpgradeNote =>
      'Use the way this server was installed. Nothing here restarts a running tix serve: restart it once the new version is in place.';

  @override
  String get releaseMethodBinary => 'Release binary';

  @override
  String get releaseMethodBinaryHelp =>
      'Installed with install.sh or unpacked from a release archive. Checks the download against its published checksum before replacing the binary.';

  @override
  String get releaseMethodContainer => 'Container image';

  @override
  String get releaseMethodContainerHelp =>
      'Pull the new tag, then recreate the container on the same volume.';

  @override
  String get releaseMethodGo => 'Go toolchain';

  @override
  String get releaseMethodGoHelp =>
      'Installed with go install. tix update refuses this copy, because the toolchain owns it.';

  @override
  String get releasePackageManager =>
      'Installed from a package manager? Upgrade it the way you installed it.';

  @override
  String releaseWhatChanged(String version) {
    return 'What changed in v$version';
  }

  @override
  String get releaseNotesNote =>
      'Links have been removed. These notes come from the release feed, so they describe the newest release rather than the one running here.';

  @override
  String get releaseWhatsNew => 'What\'s new';

  @override
  String get releaseChangesRunning =>
      'From the changelog the server carries: the version running there, then the releases before it. Links have been removed.';

  @override
  String releaseUntagged(String version) {
    return 'v$version is not a tagged release, so these are the newest entries in the changelog it was built with.';
  }

  @override
  String releaseNoEntry(String version) {
    return 'The changelog the server carries has no entry for v$version, so these are its newest entries.';
  }

  @override
  String get releaseNoChangelog => 'The server carries no changelog.';

  @override
  String get releaseYouRun => 'Running here';

  @override
  String get aboutAppVersion => 'App';

  @override
  String get aboutEngineVersion => 'Embedded engine';

  @override
  String get aboutEngineNone => 'Not in this build';

  @override
  String get aboutServerVersion => 'Server';

  @override
  String get aboutServerNone => 'Not connected';

  @override
  String get aboutServerUnknown => 'Could not be read';

  @override
  String get aboutLinks => 'Links';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutSource => 'Source code';

  @override
  String get aboutSourceHelp =>
      'The complete source of this app, as the AGPL offers it';

  @override
  String get aboutRoadmap => 'Roadmap';

  @override
  String get aboutRoadmapHelp => 'What is planned next';

  @override
  String get aboutChangelog => 'Changelog';

  @override
  String get aboutChangelogHelp => 'What changed in each release';

  @override
  String get aboutServerProject => 'tix server';

  @override
  String get aboutServerProjectHelp =>
      'The server, the web app and the command line';

  @override
  String get aboutSecurity => 'Security policy';

  @override
  String get aboutSecurityHelp => 'How to report a vulnerability privately';

  @override
  String get aboutHelp => 'Something wrong?';

  @override
  String get aboutReportBug => 'Report a bug';

  @override
  String get aboutReportBugHelp =>
      'Opens a new GitHub issue with the versions above filled in. Never paste an API token.';

  @override
  String get aboutCopyDiagnostics => 'Copy diagnostics';

  @override
  String get aboutDiagnosticsCopied => 'Diagnostics copied.';

  @override
  String get aboutIncludeServer => 'Include the server address';

  @override
  String get aboutIncludeServerHelp =>
      'Off keeps a private server\'s address out of what you copy.';

  @override
  String get aboutLicence => 'Licence';

  @override
  String get aboutLicenceBody =>
      'tix-mobile is free software under the GNU AGPL, version 3 or later. Contributions are accepted under the project\'s contributor licence agreement (CLA).';

  @override
  String get aboutLicences => 'Licences';

  @override
  String get aboutLicencesHelp => 'The open source software inside this app';

  @override
  String get aboutOpenFailed => 'Could not open the link.';

  @override
  String get paletteThemeOled => 'OLED colour scheme';

  @override
  String get paletteThemeDim => 'Low contrast colour scheme';

  @override
  String get paletteThemeSystemOled => 'System colour scheme, OLED when dark';

  @override
  String get manageTitle => 'Manage';

  @override
  String manageSubtitle(String tenant) {
    return 'What you can manage in $tenant';
  }

  @override
  String get goManage => 'Go to Manage';

  @override
  String get navMore => 'More';

  @override
  String get manageEmpty => 'Nothing to manage with this credential.';

  @override
  String get manageEmptyBody =>
      'Projects, workflows, people and the tenant need scopes this token or role does not hold. Ask an admin for a wider one.';

  @override
  String get manageGroupProjects => 'Projects';

  @override
  String get manageGroupWorkflows => 'Workflows';

  @override
  String get manageGroupFields => 'Fields';

  @override
  String get manageGroupPeople => 'People';

  @override
  String get manageGroupAccess => 'Access';

  @override
  String get manageGroupTenant => 'Tenant';

  @override
  String get manageGroupServer => 'Server';

  @override
  String get manageProjectsSubtitle =>
      'Create, rename, recolour, archive and delete projects';

  @override
  String get manageWorkflowsSubtitle =>
      'States, the moves between them and who may make them';

  @override
  String get manageFieldsSubtitle =>
      'The custom fields each project\'s tasks carry';

  @override
  String get manageSave => 'Save';

  @override
  String get manageSaveChanges => 'Save changes';

  @override
  String get manageDelete => 'Delete';

  @override
  String get manageClear => 'Clear';

  @override
  String get manageYes => 'Yes';

  @override
  String get manageNo => 'No';

  @override
  String get manageDangerZone => 'Danger zone';

  @override
  String get manageInherited => 'Inherited';

  @override
  String get manageDurationHelp =>
      'A duration such as 30m or 4h. Empty inherits.';

  @override
  String get manageChanged => 'changed';

  @override
  String manageTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get manageDragToReorder => 'Drag to reorder';

  @override
  String get colourNone => 'No colour';

  @override
  String get colourSlate => 'Slate';

  @override
  String get colourRed => 'Red';

  @override
  String get colourAmber => 'Amber';

  @override
  String get colourGreen => 'Green';

  @override
  String get colourTeal => 'Teal';

  @override
  String get colourBlue => 'Blue';

  @override
  String get colourViolet => 'Violet';

  @override
  String get colourPink => 'Pink';

  @override
  String get colourCustom => 'Custom colour';

  @override
  String get iconNone => 'None';

  @override
  String get iconText => 'Emoji';

  @override
  String get iconBuiltin => 'Icon';

  @override
  String get iconImage => 'Image';

  @override
  String get iconNoneHelp => 'The first letters of the name stand in.';

  @override
  String get iconTextLabel => 'Emoji or letters';

  @override
  String get iconTextHelp => 'One emoji, or one or two letters.';

  @override
  String get iconImageHelp => 'PNG, JPEG, WebP or SVG, at most 64 KB.';

  @override
  String get iconUpload => 'Choose image';

  @override
  String get projectNew => 'New project';

  @override
  String get projectCreate => 'Create project';

  @override
  String projectCreated(String name) {
    return 'Created $name.';
  }

  @override
  String get projectName => 'Name';

  @override
  String get projectKey => 'Key';

  @override
  String get projectKeyHelp =>
      'Starts every task reference, such as infra-1. Letters, digits, - and _.';

  @override
  String get projectKeyChangeHelp =>
      'Changing it renames every task reference; the old key keeps working.';

  @override
  String get projectDescription => 'Description';

  @override
  String get projectWorkflow => 'Workflow';

  @override
  String get projectWorkflowInfo =>
      'The states this project\'s tasks move through. tix refuses a switch while a task sits in a state the new workflow lacks.';

  @override
  String get projectColour => 'Colour';

  @override
  String get projectIcon => 'Icon';

  @override
  String get projectSettingsTitle => 'Project settings';

  @override
  String get projectSectionProject => 'Project';

  @override
  String get projectSectionAppearance => 'Appearance';

  @override
  String get projectSectionClaims => 'Claims';

  @override
  String get projectClaimsInfo =>
      'How long a claim on this project\'s tasks holds. The project\'s value outranks the workflow\'s and the tenant\'s; the longest lease can only be lower than the tenant\'s.';

  @override
  String get projectLeaseDefault => 'Lease length';

  @override
  String get projectLeaseMax => 'Longest lease';

  @override
  String get projectLeaseMaxHelp =>
      'A duration such as 24h, below the tenant\'s ceiling. Empty inherits.';

  @override
  String get projectManageFields => 'Custom fields';

  @override
  String get projectManageFieldsHelp =>
      'Define the fields this project\'s tasks carry.';

  @override
  String get projectReadOnly =>
      'You can see these settings but not change them: that needs the manager role in this project.';

  @override
  String get projectSaved => 'Project saved.';

  @override
  String get projectRekeyTitle => 'Change the project key?';

  @override
  String get projectRekeyBody => 'Every task reference changes with the key:';

  @override
  String projectRekeyAlias(String old) {
    return 'Links, references and filters that use $old keep working: the old key stays as an alias, and no other project can take it.';
  }

  @override
  String get projectRekeyConfirm => 'Change key';

  @override
  String get projectArchive => 'Archive project';

  @override
  String get projectArchiveHelp =>
      'Hides it from lists and keeps its tasks and history. tix has no way to unarchive.';

  @override
  String projectArchiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get projectArchiveBody =>
      'The project leaves the default lists. Its tasks and history stay. tix cannot unarchive a project.';

  @override
  String projectArchived(String name) {
    return 'Archived $name.';
  }

  @override
  String get projectArchivedBadge => 'archived';

  @override
  String get projectIsArchived => 'This project is archived.';

  @override
  String get projectDelete => 'Delete project';

  @override
  String get projectDeleteHelp =>
      'Removes it permanently. Its tasks move to another project or go with it.';

  @override
  String projectDeleteTitle(String key) {
    return 'Delete $key?';
  }

  @override
  String get projectDeleteEmpty =>
      'The project holds no tasks. Deleting it cannot be undone.';

  @override
  String projectDeleteHolds(int live, int trashed) {
    String _temp0 = intl.Intl.pluralLogic(
      live,
      locale: localeName,
      other: '$live tasks',
      one: '1 task',
    );
    String _temp1 = intl.Intl.pluralLogic(
      trashed,
      locale: localeName,
      other: '$trashed in the trash',
      one: '1 in the trash',
    );
    return 'It holds $_temp0 and $_temp1. What happens to them?';
  }

  @override
  String get projectDeleteMove => 'Move them to another project';

  @override
  String get projectDeleteNoTarget =>
      'There is no other active project to move them to.';

  @override
  String get projectDeleteTarget => 'Move to';

  @override
  String get projectDeleteMapping => 'Status after the move';

  @override
  String get projectDeleteTasks => 'Delete them permanently';

  @override
  String projectDeleteType(String key) {
    return 'Type $key to confirm';
  }

  @override
  String get projectDeleteConfirm =>
      'The project and its tasks are deleted permanently.';

  @override
  String projectDeleteMoveConfirm(String target) {
    return 'The tasks move to $target, then the project is deleted permanently.';
  }

  @override
  String projectDeleted(String key) {
    return 'Deleted $key.';
  }

  @override
  String get fieldsTitle => 'Custom fields';

  @override
  String get fieldProjectsSubtitle =>
      'tix defines fields per project. Pick one.';

  @override
  String get fieldsEmpty => 'No custom fields yet.';

  @override
  String get fieldsEmptyBody =>
      'A field adds a value of your choosing to every task in the project, such as an environment or a customer.';

  @override
  String get fieldsReadOnly =>
      'You can see these fields but not change them: that needs project:write.';

  @override
  String get fieldNew => 'New field';

  @override
  String fieldEdit(String key) {
    return 'Edit $key';
  }

  @override
  String get fieldKey => 'Key';

  @override
  String get fieldKeyHelp =>
      'How tasks and filters name the field, such as env.';

  @override
  String get fieldKeyFixed =>
      'The key names the field; define a new field to change it.';

  @override
  String get fieldLabel => 'Label';

  @override
  String get fieldLabelHelp => 'What people see. Empty shows the key.';

  @override
  String get fieldType => 'Type';

  @override
  String get fieldOptions => 'Options';

  @override
  String get fieldOptionsHelp => 'The allowed values, separated by commas.';

  @override
  String get fieldDefault => 'Default';

  @override
  String get fieldNoDefault => 'No default';

  @override
  String get fieldPickDefault => 'Pick a default';

  @override
  String get fieldActorHint => 'A handle, such as raj';

  @override
  String fieldDefaultIs(String value) {
    return 'default $value';
  }

  @override
  String get fieldDefaultUnreadable =>
      'This default cannot be read as the field\'s type.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get fieldRequiredHelp =>
      'A new task without a value is refused, unless there is a default.';

  @override
  String fieldSaved(String key) {
    return 'Saved $key.';
  }

  @override
  String fieldDeleteTitle(String key) {
    return 'Delete the field $key?';
  }

  @override
  String get fieldDeleteBody => 'Tasks stop showing this field.';

  @override
  String fieldDeleted(String key) {
    return 'Deleted $key.';
  }

  @override
  String get fieldTypeString => 'Text, one line';

  @override
  String get fieldTypeText => 'Text, several lines';

  @override
  String get fieldTypeInt => 'Whole number';

  @override
  String get fieldTypeFloat => 'Number';

  @override
  String get fieldTypeBool => 'Yes or no';

  @override
  String get fieldTypeDate => 'Date';

  @override
  String get fieldTypeDatetime => 'Date and time';

  @override
  String get fieldTypeEnum => 'Choice';

  @override
  String get fieldTypeActor => 'Person or agent';

  @override
  String get fieldTypeJson => 'JSON';

  @override
  String get fieldTypeUnknown => 'Unknown';

  @override
  String get categoryTodo => 'To do';

  @override
  String get categoryInProgress => 'In progress';

  @override
  String get categoryBlocked => 'Blocked';

  @override
  String get categoryWaiting => 'Waiting';

  @override
  String get categoryDone => 'Done';

  @override
  String get categoryCancelled => 'Cancelled';

  @override
  String get categoryDerived => 'From the state (tix decides)';

  @override
  String get workflowsTitle => 'Workflows';

  @override
  String get workflowsSubtitle => 'The states tasks move through, and how';

  @override
  String get workflowsEmpty => 'No workflows.';

  @override
  String get workflowTitle => 'Workflow';

  @override
  String workflowSubtitle(String key) {
    return 'Key $key';
  }

  @override
  String get workflowBuiltin => 'builtin';

  @override
  String workflowStateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count states',
      one: '1 state',
    );
    return '$_temp0';
  }

  @override
  String get workflowNew => 'New workflow';

  @override
  String get workflowCreate => 'Create workflow';

  @override
  String workflowCreated(String name) {
    return 'Created $name.';
  }

  @override
  String get workflowKey => 'Key';

  @override
  String get workflowKeyHelp =>
      'Letters, digits, - and _, starting with a letter.';

  @override
  String get workflowKeyTaken =>
      'A workflow with this key exists; saving would replace it.';

  @override
  String get workflowName => 'Name';

  @override
  String get workflowStartFrom => 'Start from';

  @override
  String get workflowMinimal => 'Open and done';

  @override
  String workflowCopyOf(String name) {
    return 'A copy of $name';
  }

  @override
  String get workflowReadOnly =>
      'You can see this workflow but not change it: that needs workflow:write.';

  @override
  String get workflowRefused => 'tix refused the change';

  @override
  String get workflowSaved => 'Workflow saved.';

  @override
  String get workflowSectionGeneral => 'Workflow';

  @override
  String get workflowInitial => 'Initial state';

  @override
  String get workflowInitialHelp => 'Where a new task starts.';

  @override
  String get workflowDefaultLease => 'Lease length';

  @override
  String get workflowSectionStates => 'States';

  @override
  String get workflowStatesHelp =>
      'Drag the handle to reorder. Tap a state to edit it.';

  @override
  String get workflowAddState => 'Add state';

  @override
  String workflowEditState(String name) {
    return 'Edit $name';
  }

  @override
  String get workflowStateKey => 'Key';

  @override
  String get workflowStateKeyHelp =>
      'What a task\'s status holds, such as review.';

  @override
  String get workflowStateKeyRename =>
      'Renaming moves this state\'s tasks to the new key when you save.';

  @override
  String get workflowStateKeyTaken => 'Another state has this key.';

  @override
  String get workflowStateLabel => 'Label';

  @override
  String get workflowStateCategory => 'Category';

  @override
  String get workflowStateCategoryInfo =>
      'Groups the state for colours, boards and reports. Left to tix: done when terminal, to do for the initial state, in progress otherwise.';

  @override
  String get workflowStateInitial => 'Initial state';

  @override
  String get workflowTerminal => 'Terminal';

  @override
  String get workflowTerminalHelp =>
      'Reaching it completes the task and satisfies what depends on it.';

  @override
  String get workflowRevert => 'Revert when a claim runs out';

  @override
  String get workflowRevertHelp =>
      'A claimed task here goes back when its lease expires.';

  @override
  String get workflowRevertTo => 'Go back to';

  @override
  String workflowRevertsTo(String state) {
    return 'reverts to $state';
  }

  @override
  String get workflowInitialBadge => 'initial';

  @override
  String get workflowSectionTransitions => 'Transitions';

  @override
  String get workflowTransitionsHelp =>
      'Tap a state to allow the move. The rules button on a chosen move asks for a comment or a scope.';

  @override
  String workflowCanMoveTo(String name) {
    return 'From $name, a task can move to';
  }

  @override
  String get workflowNoMoves => 'No move leaves this state.';

  @override
  String get workflowMoveRules => 'Rules for this move';

  @override
  String workflowRulesTitle(String from, String to) {
    return '$from to $to';
  }

  @override
  String get workflowNeedsComment => 'Needs a comment';

  @override
  String get workflowNeedsCommentHelp =>
      'The move is refused unless it carries a comment.';

  @override
  String workflowNeedsScope(String scope) {
    return 'Needs $scope';
  }

  @override
  String get workflowRequiredScope => 'Required scope';

  @override
  String get workflowRequiredScopeHelp =>
      'Only someone holding it may make this move.';

  @override
  String get workflowNoScope => 'None';

  @override
  String get workflowSectionRoutes => 'Routes';

  @override
  String get workflowRoutesInfo =>
      'How many moves each state is from the initial one. A move to a state further away passes through the states between, one transition at a time.';

  @override
  String workflowSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get workflowUnreachable => 'No route reaches it';

  @override
  String get workflowSectionRemoved => 'Removed states';

  @override
  String get workflowRemovedHelp =>
      'Tasks still in a removed state need somewhere to go, or tix refuses the save.';

  @override
  String workflowMigrate(String state) {
    return 'Move tasks in $state to';
  }

  @override
  String get workflowMigrateNone => 'Nowhere (refused if it holds tasks)';

  @override
  String get workflowDelete => 'Delete workflow';

  @override
  String get workflowDeleteHelp =>
      'Only a workflow no project uses can be deleted.';

  @override
  String workflowDeleteTitle(String key) {
    return 'Delete $key?';
  }

  @override
  String get workflowDeleteBody => 'The workflow is deleted permanently.';

  @override
  String workflowDeleted(String key) {
    return 'Deleted $key.';
  }

  @override
  String get manageUsersTitle => 'Users';

  @override
  String get manageUsersSubtitle =>
      'People in the tenant, their roles and invites';

  @override
  String get manageTokensTitle => 'API tokens';

  @override
  String get manageTokensSubtitle =>
      'Tokens for agents and scripts, and what each may do';

  @override
  String get manageTransferTitle => 'Import and export';

  @override
  String get manageTransferSubtitle =>
      'Move tasks and whole tenants in and out';

  @override
  String get localInstanceAdvancedBody =>
      'Use a database where it is, for example in a folder that Nextcloud, Syncthing or iCloud Drive keeps in sync, instead of a copy kept inside the app.';

  @override
  String get localInstanceAdvancedTitle => 'Advanced: open in place';

  @override
  String get localInstanceBrowseCreate => 'Create here';

  @override
  String get localInstanceBrowseEmpty => 'No folders or databases here.';

  @override
  String get localInstanceBrowseNewLabel => 'New database in this folder';

  @override
  String get localInstanceBrowseTitle => 'Choose a database';

  @override
  String get localInstanceBrowseUp => 'Up';

  @override
  String localInstanceConflicts(String names) {
    return 'Sync conflict copies next to this file: $names. Check which one holds your latest work before you go on.';
  }

  @override
  String get localInstanceDesktopIntro =>
      'Create a new tix database. To use one you already have, open it in place below.';

  @override
  String get localInstanceEngineResting => 'Stopped, starts again when needed';

  @override
  String localInstanceEngineRunning(String address) {
    return 'Running at $address';
  }

  @override
  String get localInstanceEngineStarting => 'Starting';

  @override
  String get localInstanceEngineStop => 'Stop';

  @override
  String get localInstanceEngineStopped => 'Stopped';

  @override
  String get localInstanceErrorAccess =>
      'tix can no longer reach this file. Allow access again, or remove the instance and open the file again.';

  @override
  String get localInstanceErrorFolder =>
      'tix cannot create files in this folder, and SQLite needs to keep two files beside the database. Pick a folder you can write to.';

  @override
  String get localInstanceErrorLock =>
      'This file cannot be locked, so SQLite cannot keep it safe here. It may be on a cloud provider that does not offer real files.';

  @override
  String get localInstanceErrorNotDatabase =>
      'This file is not a tix database on this device. If it is in a cloud folder, it may not be downloaded yet.';

  @override
  String get localInstanceErrorNotDownloaded =>
      'This file is not downloaded to this device yet. Open it in the Files app to download it, then try again.';

  @override
  String get localInstanceIdleHelp =>
      'An engine that has served nothing for this long stops to save battery, and starts again the next time the app needs it.';

  @override
  String get localInstanceIdleLabel => 'Stop an idle engine after';

  @override
  String localInstanceIdleMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get localInstanceIdleNever => 'Never';

  @override
  String get localInstanceIdleTitle => 'Local databases';

  @override
  String get localInstanceImportInstead => 'Import a copy';

  @override
  String get localInstanceInPlaceNote => 'Used in place';

  @override
  String get localInstanceOpenInPlace => 'Open in place…';

  @override
  String get localInstancePermissionBody =>
      'To open a database where it is, Android has to give tix \"All files access\". tix reads and writes only the database you pick and the files SQLite keeps beside it.';

  @override
  String get localInstancePermissionContinue => 'Continue';

  @override
  String get localInstancePermissionRefused =>
      'All files access was not granted, so tix cannot open files in place. You can import a copy instead.';

  @override
  String get localInstancePermissionTitle => 'Allow access to your files';

  @override
  String get localInstanceSyncWarning =>
      'A synced database must be open on one device at a time. Close tix on your other devices and let the sync finish first. tix stops the database whenever it goes to the background, so the sync client always finds a whole file.';

  @override
  String get localInstanceWalLeftOver =>
      'A write-ahead log was already beside this file. Another program may have it open, or a sync client copied one from another device.';

  @override
  String get widgetMyWork => 'My work';

  @override
  String get widgetInbox => 'Inbox';

  @override
  String get widgetQuickAdd => 'Quick add';

  @override
  String get widgetAddTask => 'Add a task';

  @override
  String get widgetNothingDue => 'Nothing assigned to you';

  @override
  String get widgetAllRead => 'All caught up';

  @override
  String get widgetNoOpenTasks => 'No open tasks';

  @override
  String get widgetUpdated => 'Updated';

  @override
  String get widgetOpenApp => 'Open tix to load this widget';

  @override
  String get widgetLocalStale => 'Refreshes when tix is open';

  @override
  String get widgetOverdue => 'Overdue';

  @override
  String get widgetToday => 'Today';

  @override
  String get widgetComplete => 'Complete';

  @override
  String get widgetProjectMissing => 'Not in this context';

  @override
  String get widgetSignedOut => 'Sign in to tix';

  @override
  String widgetMore(int count) {
    return '+$count more';
  }

  @override
  String widgetUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
      zero: 'Nothing unread',
    );
    return '$_temp0';
  }

  @override
  String get settingsWidgets => 'Home screen widgets';

  @override
  String get settingsWidgetLockCounts => 'Counts only on the lock screen';

  @override
  String get settingsWidgetLockCountsHelp =>
      'Widgets on the lock screen say how many, not what.';

  @override
  String get settingsWidgetsHelp =>
      'Add tix widgets from your home screen. They show what the app last read, and a tick waits for the app if it cannot reach the server.';

  @override
  String get widgetOpenUpdate => 'Open tix to update';

  @override
  String get widgetPickProject => 'Pick a project';

  @override
  String liveStatusLabel(String state) {
    return 'Live updates: $state';
  }

  @override
  String get liveStatusLive => 'Live';

  @override
  String get liveStatusLiveInfo =>
      'Changes made elsewhere show up here as they happen.';

  @override
  String get liveStatusConnecting => 'Connecting';

  @override
  String get liveStatusConnectingInfo =>
      'Connecting to live updates. Changes show up once it is through.';

  @override
  String get liveStatusPolling => 'Polling';

  @override
  String get liveStatusPollingInfo =>
      'The live connection keeps failing on this network, so updates come over plain HTTP instead. They can take a few seconds longer.';

  @override
  String get liveStatusRefreshing => 'Refreshing';

  @override
  String liveStatusRefreshingInfo(int seconds) {
    return 'Live updates do not get through and this server is too old to poll, so the screen reloads every $seconds seconds.';
  }

  @override
  String get liveStatusOffline => 'Offline';

  @override
  String get liveStatusOfflineInfo =>
      'The server cannot be reached. The app keeps trying and catches up when it is back.';

  @override
  String get liveStatusUnavailable => 'Not available';

  @override
  String get liveStatusUnavailableInfo =>
      'This connection may not follow live updates (it needs the event:subscribe scope). Pull down to refresh instead.';

  @override
  String get liveDetailsHint => 'Tap for connection details';

  @override
  String get liveDetailsLongPressHint => 'Long press for connection details';

  @override
  String get liveDetailsShow => 'show connection details';

  @override
  String get liveDetailsTitle => 'Connection details';

  @override
  String get liveDetailsNone => 'There is no live connection for this context.';

  @override
  String get liveDetailsPausedInfo =>
      'Live updates are paused while the local instance\'s engine is stopped. They start again with it.';

  @override
  String get liveDetailsModePaused => 'Paused';

  @override
  String get liveDetailsModeClosed => 'Closed';

  @override
  String get liveDetailsServer => 'Server';

  @override
  String get liveDetailsMode => 'State';

  @override
  String get liveDetailsTransport => 'Carried over';

  @override
  String get liveTransportWebsocket => 'WebSocket';

  @override
  String get liveTransportPoll => 'Long polling over HTTP';

  @override
  String get liveTransportRefresh => 'Reloading on a timer';

  @override
  String get liveTransportNone => 'Nothing';

  @override
  String get liveSourceProbe => 'Background WebSocket try';

  @override
  String get liveSourcePoll => 'Poll';

  @override
  String get liveDetailsSince => 'Since';

  @override
  String get liveDetailsLastContact => 'Last reached the server';

  @override
  String get liveDetailsLastEvent => 'Last event';

  @override
  String get liveDetailsNever => 'Not yet';

  @override
  String get liveDetailsFailuresInRow => 'Failures in a row';

  @override
  String get liveDetailsWindowFailures => 'WebSocket failures';

  @override
  String liveDetailsWindowValue(int count, int max, int minutes) {
    return '$count of $max within $minutes min before switching to polling';
  }

  @override
  String get liveDetailsPollEndpoint => 'Poll endpoint';

  @override
  String get liveDetailsPollAvailable => 'Available';

  @override
  String get liveDetailsPollMissing => 'Missing on this server (404 or 405)';

  @override
  String get liveDetailsNextRetry => 'Next try';

  @override
  String get liveDetailsNextProbe => 'Next WebSocket try';

  @override
  String get liveDetailsLastError => 'Last error';

  @override
  String get liveDetailsNoError => 'Nothing has failed since the app started.';

  @override
  String get liveDetailsErrorWhat => 'What';

  @override
  String get liveDetailsErrorAt => 'When';

  @override
  String get liveDetailsErrorSource => 'During';

  @override
  String get liveDetailsErrorType => 'Exception';

  @override
  String get liveDetailsHttpStatus => 'HTTP status';

  @override
  String get liveDetailsOsError => 'System error';

  @override
  String liveDetailsOsErrorValue(String message, String code) {
    return '$message (code $code)';
  }

  @override
  String get liveDetailsCloseCode => 'Close code';

  @override
  String get liveDetailsErrorMessage => 'Message';

  @override
  String get liveErrorUnreachable => 'Could not reach the server';

  @override
  String get liveErrorTimeout => 'Timed out';

  @override
  String get liveErrorTls => 'Secure connection failed';

  @override
  String get liveErrorUpgradeRefused => 'WebSocket upgrade refused';

  @override
  String get liveErrorClosed => 'Connection closed';

  @override
  String get liveErrorRefused => 'Refused by the server';

  @override
  String get liveErrorHttp => 'HTTP error';

  @override
  String get liveErrorOther => 'Other error';

  @override
  String get liveDetailsHints => 'What it may mean';

  @override
  String get liveHintIdleTimeout =>
      'A proxy or load balancer may be closing idle connections. Its read timeout should be above 60 s for /api/v1/events and /api/v1/events/poll.';

  @override
  String get liveHintNoUpgrade =>
      'The WebSocket fails while plain HTTP works, so the proxy in front of tix may not forward WebSocket upgrades.';

  @override
  String get liveHintUnreachable =>
      'The phone could not reach the host. Check the network, the address, and that the server is running.';

  @override
  String get liveHintTls =>
      'The server\'s certificate was not accepted: it may be expired, self-signed, or issued for another name.';

  @override
  String get liveHintRefused =>
      'The server refused live updates to this connection. A token needs the event:subscribe scope.';

  @override
  String liveHintHttp(String status) {
    return 'The server or a proxy answered HTTP $status. Its logs should say why.';
  }

  @override
  String get liveHintPollMissing =>
      'This server is older than the poll endpoint, so what is on screen is reloaded on a timer instead.';

  @override
  String get liveDetailsHistory => 'Recent changes';

  @override
  String get liveDetailsHistoryEmpty => 'Nothing yet.';

  @override
  String liveDetailsHistoryError(String kind, String source) {
    return '$kind ($source)';
  }

  @override
  String get liveDetailsReconnect => 'Reconnect now';

  @override
  String get liveDetailsCopy => 'Copy details';

  @override
  String get liveDetailsCopied =>
      'Connection details copied. Tokens and cookies are left out.';

  @override
  String get aboutConnectionDetails => 'Connection details';

  @override
  String get aboutConnectionDetailsHelp =>
      'How live updates reach this context, and what failed last';

  @override
  String get copyToClipboard => 'Copy';

  @override
  String get copiedToClipboard => 'Copied.';

  @override
  String get copyJson => 'Copy JSON';

  @override
  String get copyJsonDone => 'JSON copied.';

  @override
  String get secretShare => 'Share';

  @override
  String get secretDone => 'I have kept it';

  @override
  String get roleViewer => 'viewer';

  @override
  String get roleMember => 'member';

  @override
  String get roleAdmin => 'admin';

  @override
  String get roleViewerHelp => 'Reads tasks, projects and workflows.';

  @override
  String get roleMemberHelp =>
      'Also creates, edits, claims and moves tasks, comments and exports.';

  @override
  String get roleAdminHelp => 'May do everything in this tenant.';

  @override
  String get peopleTitle => 'Users';

  @override
  String get peopleAdd => 'Add user';

  @override
  String peopleActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String peopleDisabledCount(int count) {
    return '$count disabled';
  }

  @override
  String get peopleAddMember => 'Add a member';

  @override
  String get peopleAddMemberButton => 'Add member';

  @override
  String get peopleAddMemberHelp =>
      'Give an existing agent or account a role in this tenant.';

  @override
  String get peopleNoActors => 'Every actor already belongs to this tenant.';

  @override
  String get peopleAgent => 'agent';

  @override
  String get peoplePerson => 'person';

  @override
  String get peopleEmpty => 'No users yet.';

  @override
  String get peopleYou => 'you';

  @override
  String get peopleNoRole => 'no role';

  @override
  String get peopleDisabled => 'disabled';

  @override
  String get peopleInvites => 'Pending invites';

  @override
  String get peopleInvitesInfo =>
      'Links issued and not used yet. Re-issuing stops the old link and gives you a new one to send; revoking stops it.';

  @override
  String get peopleInvited => 'invited';

  @override
  String peopleInvitedBy(String handle) {
    return 'invited by $handle';
  }

  @override
  String get peopleInviteExpired => 'expired';

  @override
  String peopleInviteExpires(String day) {
    return 'expires $day';
  }

  @override
  String get peopleReissue => 'Re-issue';

  @override
  String get peopleRevoke => 'Revoke';

  @override
  String peopleRevokeInviteTitle(String email) {
    return 'Revoke the invite for $email?';
  }

  @override
  String get peopleRevokeInviteBody =>
      'The link stops working at once. The account stays, without a password, until you delete it or invite it again.';

  @override
  String peopleInviteRevoked(String email) {
    return 'Invite for $email revoked';
  }

  @override
  String get peopleSignInMode => 'How they sign in';

  @override
  String get peopleSignInModeInfo =>
      'An invite link lets the person choose their own password. It works once and expires; tix sends no email, so you pass the link on yourself.';

  @override
  String get peopleModeInvite => 'Invite link';

  @override
  String get peopleModePassword => 'Set a password';

  @override
  String get peopleDisplayName => 'Display name';

  @override
  String get peopleDisplayNameHelp => 'Empty shows the email instead.';

  @override
  String get peopleRole => 'Role';

  @override
  String get peopleLinkExpires => 'Link expires after';

  @override
  String peopleDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get peopleYear => '1 year';

  @override
  String get peopleInviteHelp =>
      'You get a link to send them. It works once, and they choose their own password with it.';

  @override
  String get peopleRequireChangeFirst =>
      'Require a password change at first sign-in';

  @override
  String get peopleCreateInvite => 'Create invite link';

  @override
  String get peopleCreateUser => 'Create user';

  @override
  String peopleCreated(String email) {
    return 'Created $email';
  }

  @override
  String get peopleInviteLink => 'Invite link';

  @override
  String peopleSendLink(String email) {
    return 'Send this link to $email';
  }

  @override
  String get peopleLinkOnce =>
      'It works once. tix does not send email, and the link is not shown again.';

  @override
  String peopleLinkOnceUntil(String day) {
    return 'It works once and expires on $day. tix does not send email, and the link is not shown again.';
  }

  @override
  String get peopleRename => 'Change display name';

  @override
  String get peopleNoName => 'Not set';

  @override
  String get peopleChangeRole => 'Change role';

  @override
  String get peopleSecondFactor => 'Second factor';

  @override
  String get peopleTotpOn => 'Enrolled';

  @override
  String get peopleTotpOff => 'None';

  @override
  String get peopleCreatedAt => 'Created';

  @override
  String get peopleAccess => 'Access';

  @override
  String get peopleDisabledSwitch => 'Disabled';

  @override
  String get peopleDisabledHelp =>
      'A disabled account cannot sign in: its sessions end and its API tokens are revoked at once. Turning it back on does not bring the tokens back.';

  @override
  String peopleDisabledToast(String name) {
    return '$name disabled';
  }

  @override
  String peopleEnabledToast(String name) {
    return '$name can sign in again';
  }

  @override
  String get peopleRequireChange =>
      'Ask to change the password at next sign-in';

  @override
  String get peopleRequireChangeHelp =>
      'Their next sign-in with a password stops at a page asking for a new one. Open sessions and API tokens are not affected.';

  @override
  String get peopleSaved => 'Saved';

  @override
  String get peopleSave => 'Save';

  @override
  String peopleRoleChanged(String name, String role) {
    return '$name is now $role';
  }

  @override
  String get peopleDangerZone => 'Danger zone';

  @override
  String get peopleRemoveMember => 'Remove from this tenant';

  @override
  String get peopleRemoveMemberHelp =>
      'Ends the membership and keeps the account.';

  @override
  String get peopleRemoveMemberButton => 'Remove';

  @override
  String peopleRemoveMemberTitle(String name) {
    return 'Remove $name from this tenant?';
  }

  @override
  String get peopleRemoveMemberBody =>
      'They stop acting here at once. The account stays and can be given a role again.';

  @override
  String peopleMemberRemoved(String name) {
    return '$name removed from this tenant';
  }

  @override
  String peopleDelete(String name) {
    return 'Delete $name';
  }

  @override
  String get peopleDeleteHelp =>
      'Deleting removes the account and its membership. Disabling is usually what you want, and can be undone.';

  @override
  String get peopleDeleteButton => 'Delete';

  @override
  String peopleDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get peopleDeleteBody =>
      'Deleting removes the account and its membership. It cannot be undone.';

  @override
  String peopleDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get tokensTitle => 'API tokens';

  @override
  String get tokensMine => 'My API tokens';

  @override
  String get actorSubtitle => 'A person or an agent of this tenant';

  @override
  String get actorInfo =>
      'A person or an agent of this tenant, by the name others use for it. What it may do is not shown here.';

  @override
  String get actorOpenHint => 'Opens their page';

  @override
  String get actorAbout => 'About';

  @override
  String get actorYou => '(you)';

  @override
  String get actorKindUser => 'person';

  @override
  String get actorKindAgent => 'agent';

  @override
  String get actorKindSystem => 'system';

  @override
  String get actorHandle => 'Handle';

  @override
  String get actorName => 'Name';

  @override
  String get actorNotSet => 'Not set';

  @override
  String get actorId => 'Actor id';

  @override
  String get actorCopyId => 'Copy the actor id';

  @override
  String get actorYourProfile => 'Your profile';

  @override
  String actorTasks(String name) {
    return 'Tasks assigned to $name';
  }

  @override
  String get actorTasksFirst => 'The first 20 are shown.';

  @override
  String get actorTasksNone => 'Nothing is assigned.';

  @override
  String get actorTokens => 'API tokens';

  @override
  String get actorTokensNone => 'No API tokens.';

  @override
  String get actorKeys => 'SSH keys';

  @override
  String get actorKeysNone => 'No SSH keys.';

  @override
  String get actorRevoked => 'Revoked';

  @override
  String actorLastUsed(String date) {
    return 'last used $date';
  }

  @override
  String get actorNeverUsed => 'never used';

  @override
  String get actorRecent => 'Recent activity';

  @override
  String get actorRecentNone => 'No recorded activity.';

  @override
  String get actorRecentNeedsAudit =>
      'Recent activity needs the audit:read scope, which you do not hold.';

  @override
  String get tokensIssue => 'Issue a token';

  @override
  String get tokensIssueButton => 'Issue token';

  @override
  String get tokensWholeTenant => 'Every token of this tenant';

  @override
  String get tokensOwn => 'Your tokens';

  @override
  String get tokensWholeNote =>
      'You hold tenant:admin, so this lists every token of the tenant and whose it is. Revoking somebody else\'s is recorded as such.';

  @override
  String get tokensIntro =>
      'A token is the credential a script, the CLI or an agent presents instead of signing in. It carries its own scopes, and its value is shown once, when it is issued.';

  @override
  String get tokensEmpty => 'No tokens.';

  @override
  String get tokensActive => 'active';

  @override
  String get tokensExpired => 'expired';

  @override
  String get tokensRevoked => 'revoked';

  @override
  String get tokensRevoke => 'Revoke';

  @override
  String tokensOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String tokensOwnerYou(String name) {
    return 'Owner: $name (you)';
  }

  @override
  String tokensCreated(String day) {
    return 'Created $day';
  }

  @override
  String tokensExpires(String day) {
    return 'Expires $day';
  }

  @override
  String get tokensNeverExpires => 'Never expires';

  @override
  String get tokensNotUsed => 'Not used yet';

  @override
  String tokensLastUsed(String when) {
    return 'Last used $when';
  }

  @override
  String tokensRevokeTitle(String name) {
    return 'Revoke $name?';
  }

  @override
  String get tokensRevokeBody =>
      'Whatever holds this token stops authenticating at once. It cannot be undone, and the value cannot be recovered.';

  @override
  String tokensRevokeOther(String name) {
    return 'This token is $name\'s, not yours, and the trail will record that you ended somebody else\'s.';
  }

  @override
  String tokensRevokeNamed(String name) {
    return 'Revoke $name';
  }

  @override
  String tokensRevokedToast(String name) {
    return '$name revoked';
  }

  @override
  String get tokensName => 'Name';

  @override
  String get tokensNameHelp =>
      'What you will choose by when you revoke it, such as ci or laptop. No two live tokens share a name.';

  @override
  String get tokensScopes => 'Scopes';

  @override
  String get tokensNotHeld =>
      'You do not hold this scope, so you cannot grant it.';

  @override
  String get tokensPresetAgent => 'Agent';

  @override
  String get tokensPresetAgentNote =>
      'Read, create and edit tasks, claim them, move them and comment.';

  @override
  String get tokensPresetRead => 'Read only';

  @override
  String get tokensPresetReadNote =>
      'Read tasks, projects and workflows, and follow the event stream.';

  @override
  String get tokensExpiry => 'Expires';

  @override
  String get tokensExpiryInfo =>
      'An expiry is the one control that limits the damage of a token that leaks without anybody noticing. Prefer the shortest window the work fits in.';

  @override
  String get tokensNever => 'Never';

  @override
  String tokensIssuedTitle(String name) {
    return 'Token $name issued';
  }

  @override
  String get tokensValue => 'Copy this token now';

  @override
  String get tokensValueWarning =>
      'Keep it somewhere safe. It is not shown again, and nothing can show it later.';

  @override
  String get tokensRetiring => 'retiring';

  @override
  String tokensStops(String when) {
    return 'Stops $when';
  }

  @override
  String get tokensRotate => 'Rotate';

  @override
  String tokensRotateTitle(String name) {
    return 'Rotate $name?';
  }

  @override
  String get tokensRotateBody =>
      'A new token with the same name, scopes and lifetime replaces this one, and its value is shown once.';

  @override
  String tokensRotateOther(String name) {
    return 'This token is $name\'s, not yours, and the trail will record that you rotated somebody else\'s.';
  }

  @override
  String get tokensRotateConnection =>
      'This is the token this app connects with, so the app keeps the new one in its place.';

  @override
  String get tokensRotateInfo =>
      'Rotate a token on a schedule, or at once when it may have leaked. Whatever holds it has to be given the new value; a grace window keeps the old one working meanwhile, and revoking it ends that window early.';

  @override
  String get tokensRotateGrace => 'Old token';

  @override
  String get tokensRotateGraceInfo =>
      'How long the old value keeps authenticating beside the new one, up to a day, so a running agent can pick up the new value without failing a request. After a leak, stop it now.';

  @override
  String get tokensGraceNow => 'Stop the old token now';

  @override
  String get tokensGrace10m => 'Keep it working for 10 minutes';

  @override
  String get tokensGrace1h => 'Keep it working for 1 hour';

  @override
  String get tokensGrace24h => 'Keep it working for 24 hours';

  @override
  String tokensRotateNamed(String name) {
    return 'Rotate $name';
  }

  @override
  String tokensRotateNamedOther(String name, String owner) {
    return 'Rotate $name ($owner)';
  }

  @override
  String tokensRotatedTitle(String name) {
    return 'Token $name rotated';
  }

  @override
  String tokensRotatedConnection(String name) {
    return '$name rotated. This app now connects with the new token.';
  }

  @override
  String get tokensRotatedUnsaved =>
      'Secure storage on this device refused the new token. It is shown only this once. The app uses it until it closes; after that, reconnect with it.';

  @override
  String get scopeAll =>
      'Everything but global admin and account history. Only for a credential you trust like yourself.';

  @override
  String get scopeGroupTasks => 'Tasks';

  @override
  String get scopeGroupProjects => 'Projects';

  @override
  String get scopeGroupWorkflows => 'Workflows';

  @override
  String get scopeGroupComments => 'Comments and artifacts';

  @override
  String get scopeGroupEvents => 'Events';

  @override
  String get scopeGroupAdmin => 'Administration';

  @override
  String get scopeGroupAccount => 'Your account';

  @override
  String get scopeGroupProvisioning => 'Provisioning';

  @override
  String get scopeTaskRead => 'Read tasks, their comments and history.';

  @override
  String get scopeTaskWrite => 'Create and edit tasks.';

  @override
  String get scopeTaskTransition => 'Move a task from one state to another.';

  @override
  String get scopeTaskClaim => 'Claim tasks, renew the lease and release it.';

  @override
  String get scopeTaskDelete => 'Delete tasks and restore them from the trash.';

  @override
  String get scopeTaskReclaim => 'End a lease another worker holds.';

  @override
  String get scopeTaskApprove =>
      'Approve or reject work on a workflow edge that asks for it.';

  @override
  String get scopeProjectRead => 'Read projects.';

  @override
  String get scopeProjectWrite => 'Create and change projects.';

  @override
  String get scopeWorkflowRead => 'Read workflows.';

  @override
  String get scopeWorkflowWrite => 'Create and change workflows.';

  @override
  String get scopeCommentWrite => 'Comment on tasks.';

  @override
  String get scopeArtifactWrite => 'Attach artifacts to tasks.';

  @override
  String get scopeEventSubscribe => 'Follow the live event stream.';

  @override
  String get scopeUserAdmin => 'Create, change and remove users.';

  @override
  String get scopeTotpAdmin => 'Clear another person\'s second factor.';

  @override
  String get scopeTokenAdmin => 'Issue and revoke API tokens.';

  @override
  String get scopeWebhookAdmin => 'Manage outgoing webhooks.';

  @override
  String get scopeTenantAdmin => 'Manage the tenant, its members and domains.';

  @override
  String get scopeSyncAdmin => 'Manage and run imports from other trackers.';

  @override
  String get scopeSsoAdmin =>
      'Manage single sign-on providers and whether passwords are accepted.';

  @override
  String get scopeAuditRead => 'Read the audit log.';

  @override
  String get scopeExport => 'Export tasks and a snapshot of the whole tenant.';

  @override
  String get scopeImport => 'Import tasks and snapshots into the tenant.';

  @override
  String get scopeGlobalAdmin =>
      'Administer every tenant on this server. Only a global admin\'s token can carry it.';

  @override
  String get scopeAccountRead =>
      'Read your own account\'s history, which names every tenant you belong to. Only a token for your own account can carry it.';

  @override
  String get scopeScimProvision =>
      'Provision users and groups from an identity provider over SCIM. It carries no other scope and works only on /scim/v2.';

  @override
  String get accountTitle => 'Your account';

  @override
  String get accountKind => 'Signed in as';

  @override
  String get accountKindToken => 'An API token';

  @override
  String get accountKindAgent => 'An agent';

  @override
  String get accountKindPerson => 'A person';

  @override
  String get accountGlobalAdmin => 'global admin';

  @override
  String get accountGlobalAdminYes => 'Administers every tenant of this server';

  @override
  String get accountMemberships => 'Your tenants';

  @override
  String get accountMembershipsHelp =>
      'Every tenant this account belongs to, with its role there.';

  @override
  String get accountCurrent => 'current';

  @override
  String get accountHistory => 'Account history';

  @override
  String get accountHistoryHelp =>
      'Every change to your password, second factor and memberships, in every tenant. Only you and global admins can read this.';

  @override
  String get accountHistoryEmpty => 'Nothing has changed yet.';

  @override
  String get accountHistoryNotReadable =>
      'This token cannot read your account\'s history: it needs the account:read scope, which only a token minted for your own account carries.';

  @override
  String accountBy(String email) {
    return 'by $email';
  }

  @override
  String get accountBySystem => 'by the system';

  @override
  String get calendarTitle => 'Calendar feed';

  @override
  String get calendarLead =>
      'Your due dates in Google, Apple or Outlook calendar';

  @override
  String get calendarUnavailable => 'Nothing to manage here';

  @override
  String get calendarUnavailableBody =>
      'A calendar feed reads tasks as you, and this credential cannot read tasks.';

  @override
  String get calendarCreate => 'Create feed';

  @override
  String get calendarNone => 'No calendar feed';

  @override
  String get calendarNoneBody =>
      'A private address your calendar subscribes to, so your due dates appear beside the rest of your week.';

  @override
  String get calendarFeed => 'Feed address';

  @override
  String get calendarFeedInfo =>
      'Each task with a due date is an all-day event that links back here. Anybody holding the address can read what it lists, so treat it like a password. Only a hash of it is kept, so it cannot be shown again.';

  @override
  String get calendarActive => 'Active';

  @override
  String calendarCreatedOn(String day) {
    return 'Created $day. The address was shown once; rotate to get a new one.';
  }

  @override
  String calendarEndsOn(String day) {
    return 'Ends $day, with the API token that created it.';
  }

  @override
  String calendarEndedOn(String day) {
    return 'Ended $day, with the API token that created it.';
  }

  @override
  String get calendarShownOnce =>
      'The address was shown once; rotate to get a new one.';

  @override
  String get calendarFilter => 'Feed filter';

  @override
  String get calendarFilterDefault =>
      'The tasks assigned to you that are not finished';

  @override
  String get calendarFilterHint => 'project:infra tag:ops';

  @override
  String get calendarFilterHelp =>
      'The task list\'s filter language. Empty means yours, not finished. Only tasks with a due date are listed.';

  @override
  String get calendarEditFilter => 'Change filter';

  @override
  String get calendarSaveFilter => 'Save filter';

  @override
  String get calendarFilterSaved => 'Feed filter saved';

  @override
  String get calendarRotate => 'Rotate the address';

  @override
  String get calendarRotateHelp =>
      'A new address with the same filter; the old one stops at once.';

  @override
  String get calendarRotateButton => 'Rotate';

  @override
  String get calendarRevoke => 'Revoke the feed';

  @override
  String get calendarRevokeHelp =>
      'The address stops answering. Subscribed calendars keep what they last fetched.';

  @override
  String get calendarRevokeButton => 'Revoke';

  @override
  String get calendarRevokeTitle => 'Revoke the calendar feed?';

  @override
  String get calendarRevokeBody =>
      'The address stops at once. Remove the subscription from your calendar app too.';

  @override
  String get calendarRevoked => 'Calendar feed revoked';

  @override
  String get calendarAddress => 'Subscribe to this address';

  @override
  String get calendarOnce =>
      'Add it in your calendar app. It is not shown again, so copy it now.';

  @override
  String get calendarRotatedOnce =>
      'This address replaces the old one, which has stopped. Subscribe to it again wherever the old one was used. It is not shown again.';

  @override
  String calendarLists(String filter) {
    return 'Lists: $filter';
  }

  @override
  String get calendarListsDefault =>
      'Lists the tasks assigned to you that are not finished.';

  @override
  String get calendarHowGoogle =>
      'Google Calendar: Other calendars, then From URL, and paste the address.';

  @override
  String get calendarHowApple =>
      'Apple Calendar: File, then New Calendar Subscription, or use Subscribe on this device.';

  @override
  String get calendarHowOutlook =>
      'Outlook: Add calendar, then Subscribe from web, and paste the address.';

  @override
  String get calendarSubscribeHere => 'Subscribe on this device';

  @override
  String get transferTitle => 'Export and import';

  @override
  String get transferNoProjects =>
      'Create a project before exporting or importing tasks.';

  @override
  String get transferExportTitle => 'Export tasks';

  @override
  String get transferExportHelp =>
      'One project\'s tasks, or the ones a filter picks, as a file.';

  @override
  String get transferQuery => 'Filter';

  @override
  String get transferQueryHelp =>
      'The task list\'s filter language. Empty exports every task.';

  @override
  String get transferFormat => 'Format';

  @override
  String get transferFormatCsv => 'CSV, for spreadsheets';

  @override
  String get transferFormatNdjson => 'NDJSON, one task per line';

  @override
  String get transferFormatMarkdown => 'Markdown table';

  @override
  String get transferColumns => 'Columns';

  @override
  String get transferDates => 'Dates';

  @override
  String get transferDatesIso => 'Date and time (ISO)';

  @override
  String get transferDatesDay => 'Day only';

  @override
  String get transferDelimiter => 'Delimiter';

  @override
  String get transferDelimiterComma => 'Comma';

  @override
  String get transferDelimiterSemicolon => 'Semicolon';

  @override
  String get transferDelimiterTab => 'Tab';

  @override
  String get transferDelimiterBar => 'Vertical bar';

  @override
  String get transferFinished => 'Include finished tasks';

  @override
  String get transferSubtasks => 'Include subtasks';

  @override
  String get transferTrashed => 'Include tasks in the trash';

  @override
  String get transferExportButton => 'Export';

  @override
  String transferExported(String name) {
    return 'Saved $name';
  }

  @override
  String get transferSnapshotTitle => 'Snapshot';

  @override
  String get transferSnapshotHelp =>
      'Everything in this tenant as one NDJSON file, which tix can import elsewhere.';

  @override
  String get transferSnapshotComments => 'Include comments';

  @override
  String get transferSnapshotButton => 'Export snapshot';

  @override
  String get transferImportTitle => 'Import tasks';

  @override
  String get transferImportHelp =>
      'A CSV, JSON or NDJSON file of tasks, including files Jira, GitHub, Trello and Linear write. You see what would happen before anything changes.';

  @override
  String get transferPick => 'Choose a file';

  @override
  String transferDryRun(
    int rows,
    int created,
    int updated,
    int skipped,
    int failed,
  ) {
    return '$rows rows: $created to create, $updated to update, $skipped skipped, $failed failed.';
  }

  @override
  String transferImportError(int line, String message) {
    return 'Line $line: $message';
  }

  @override
  String transferImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count tasks',
      one: 'Import 1 task',
    );
    return '$_temp0';
  }

  @override
  String transferImported(int created, int updated) {
    return 'Imported: $created created, $updated updated';
  }

  @override
  String get columnRef => 'Reference';

  @override
  String get columnTitle => 'Title';

  @override
  String get columnParent => 'Parent';

  @override
  String get columnDependsOn => 'Depends on';

  @override
  String get columnRepeat => 'Repeat';

  @override
  String get columnCreated => 'Created';

  @override
  String get columnUpdated => 'Updated';

  @override
  String get columnStarted => 'Started';

  @override
  String get columnCompleted => 'Completed';

  @override
  String get columnDeleted => 'Deleted';

  @override
  String get columnCreator => 'Creator';

  @override
  String get columnProject => 'Project';

  @override
  String get columnId => 'Identifier';

  @override
  String get columnComments => 'Comments';

  @override
  String get columnHistory => 'History';

  @override
  String get settingsAccountHelp => 'Profile, tenants and history';

  @override
  String get settingsCalendarHelp => 'Your due dates in your calendar app';

  @override
  String get settingsTokensHelp =>
      'Credentials for scripts, the CLI and agents';

  @override
  String get connectAgentTitle => 'Connect an agent';

  @override
  String get connectAgentSubtitle =>
      'Commands for the CLI, MCP clients, SSH, the API and the agent skill';

  @override
  String get goConnectAgent => 'Connect an agent';

  @override
  String get connectAgentIntro =>
      'Get a credential, pick how you connect, then copy the commands.';

  @override
  String get connectAgentInfo =>
      'Get a credential, pick how you connect, then copy the commands. Every command is filled in for this server and for you.';

  @override
  String get connectAgentServer => 'Server';

  @override
  String get connectAgentTenant => 'Tenant';

  @override
  String get connectAgentSignedInAs => 'Signed in as';

  @override
  String get connectAgentStepCredential => '1. Get a credential';

  @override
  String get connectAgentStepPick => '2. Pick how you connect';

  @override
  String connectAgentStepCopy(String way) {
    return '3. Copy the commands: $way';
  }

  @override
  String get connectAgentCli => 'CLI';

  @override
  String get connectAgentMcp => 'MCP';

  @override
  String get connectAgentSsh => 'SSH';

  @override
  String get connectAgentApi => 'API';

  @override
  String get connectAgentSkill => 'Skill';

  @override
  String get connectAgentTokenNeeded =>
      'The CLI, MCP and API commands read \$TIX_TOKEN. Issue a token here and the screen fills it in, or set TIX_TOKEN in your shell to one you already have.';

  @override
  String get connectAgentNoTokenAdmin =>
      'Issuing a token needs the token:admin scope, which you do not hold. Ask an administrator for one.';

  @override
  String get connectAgentTokenFilled =>
      'Every command on this screen now carries this token. It is kept nowhere: leaving the screen puts \$TIX_TOKEN back.';

  @override
  String get connectAgentExportNote =>
      'Sets TIX_TOKEN in this shell, for commands that read it.';

  @override
  String get connectAgentFromCli => 'From the command line';

  @override
  String get connectAgentSeeTokens => 'See and revoke your tokens';

  @override
  String get connectAgentRotate => 'Rotate it later';

  @override
  String get connectAgentRotateNote =>
      'Issues a new value with the same name and scopes, and keeps the old one working for ten minutes so a running agent is not cut off.';

  @override
  String get connectAgentSshNoToken =>
      'The SSH tab needs no token: your enrolled SSH key is the credential.';

  @override
  String get connectAgentOpenSsh => 'Open the SSH tab';

  @override
  String get connectAgentInstall => 'Install the CLI';

  @override
  String get connectAgentInstallNote =>
      'Install the version this server runs, so the CLI and the server agree.';

  @override
  String get connectAgentInstallUnix => 'Linux and macOS';

  @override
  String get connectAgentInstallUnixNote =>
      'Downloads the release for this OS and CPU, checks its checksum and puts tix on your PATH.';

  @override
  String get connectAgentInstallWindows => 'Windows';

  @override
  String get connectAgentInstallWindowsNote =>
      'The same install in PowerShell.';

  @override
  String get connectAgentInstallGo => 'Go';

  @override
  String get connectAgentInstallGoNote => 'Builds tix with your Go toolchain.';

  @override
  String get connectAgentInstallContainer => 'Container';

  @override
  String get connectAgentInstallContainerNote =>
      'Runs one command from the published image, with nothing installed. Docker takes the same arguments.';

  @override
  String get connectAgentSaveContext => 'Save a context';

  @override
  String get connectAgentSaveContextNote =>
      'Stores the server, token and tenant under one name and makes it the default, so later commands need no flags.';

  @override
  String get connectAgentVerify => 'Check the connection';

  @override
  String get connectAgentVerifyNote =>
      'Lists five tasks from this server. An error names what is wrong: the address, the token or a scope.';

  @override
  String get connectAgentMcpNote =>
      'tix mcp serves the API as tools over standard input and output, so the CLI has to be installed first. A tool that deletes or cannot be undone is left out unless you add --allow-destructive after mcp.';

  @override
  String get connectAgentCommandLine => 'Command line';

  @override
  String get connectAgentMcpProjectRoot => 'At the root of a project.';

  @override
  String get connectAgentMcpCodex =>
      'Shared by the Codex CLI and IDE extension.';

  @override
  String get connectAgentMcpOpenCode =>
      'The command and its arguments are one array, and the variables go under environment.';

  @override
  String get connectAgentMcpGemini =>
      'In a project, or ~/.gemini/settings.json for every project. Gemini CLI starts it only in a trusted folder.';

  @override
  String get connectAgentMcpClaudeDesktop =>
      'Quit and reopen the app after editing it.';

  @override
  String get connectAgentMcpCursor =>
      'In a project, or ~/.cursor/mcp.json for every project.';

  @override
  String get connectAgentMcpVscode =>
      'In a workspace, for GitHub Copilot\'s agent mode.';

  @override
  String get connectAgentMcpVscodeCli =>
      'Adds the same server to your user profile.';

  @override
  String get connectAgentMcpZed =>
      'Zed\'s settings file, opened with zed: open settings file.';

  @override
  String get connectAgentSeeTools => 'See the tools';

  @override
  String get connectAgentSeeToolsNote =>
      'Prints every tool, the scope it needs and whether it is offered. It needs no server.';

  @override
  String get connectAgentSshNote =>
      'Your SSH key is the credential, and nothing needs installing. The tenant goes where the user name usually does.';

  @override
  String get connectAgentSshAddress =>
      'The app cannot tell whether this server runs an SSH listener, or on which address. These commands use the server\'s host and port 22; an administrator names the real address with ssh.public_address.';

  @override
  String get connectAgentSshKey => 'Enrol your key';

  @override
  String get connectAgentSshKeyNote =>
      'Once, from a configured CLI. Add --all-tenants to enrol it in every tenant you belong to. The Security screen does the same in the app.';

  @override
  String get connectAgentSshTui => 'Open the terminal interface';

  @override
  String get connectAgentSshCmd => 'Run a tix command';

  @override
  String get connectAgentSshCmdNote =>
      'Runs on the server as you, with nothing installed or configured here. The server reads no file of yours: redirect with < and > instead.';

  @override
  String get connectAgentSshExport => 'Export over SSH';

  @override
  String get connectAgentSshExportNote =>
      'Streams the tenant\'s snapshot to your machine. It needs the export scope.';

  @override
  String get connectAgentSshWatch => 'Stream events';

  @override
  String get connectAgentSshWatchNote =>
      'One JSON event per line, for a script. Add -t after ssh for the coloured view a person reads.';

  @override
  String get connectAgentRestWhoami => 'Who the token is';

  @override
  String get connectAgentRestTasks => 'List tasks';

  @override
  String connectAgentOpenApi(String url) {
    return 'Every operation is described in the OpenAPI document at $url, which needs no token.';
  }

  @override
  String get connectAgentSkillNote =>
      'The skill teaches an agent the claim, lease and release loop, the exit codes and the JSON output.';

  @override
  String get connectAgentSkillProject => 'Claude Code, this project';

  @override
  String get connectAgentSkillProjectNote =>
      'Run it at the root of the repository. Commit the folder so everyone working there gets it.';

  @override
  String get connectAgentSkillUser => 'Claude Code, every project';

  @override
  String get connectAgentSkillUserNote =>
      'Installs it for you alone, in every project.';

  @override
  String get connectAgentSkillOther => 'Other agents';

  @override
  String get connectAgentSkillOtherNote =>
      'Codex, OpenCode, Gemini CLI and most other agents read AGENTS.md. Any agent that can fetch a URL can follow the skill.';

  @override
  String get securityTitle => 'Security';

  @override
  String get securitySubtitle => 'Your second factor and SSH keys';

  @override
  String get totpTitle => 'Second factor';

  @override
  String get totpInfo =>
      'A code from an authenticator app, asked for after your password. Recovery codes let you in when the app is not at hand.';

  @override
  String get totpOn => 'On';

  @override
  String get totpOff => 'Off';

  @override
  String get totpPending => 'Not confirmed';

  @override
  String totpSince(String date) {
    return 'Since $date';
  }

  @override
  String get totpOnBody =>
      'Signing in asks for a code from your authenticator app after your password.';

  @override
  String get totpOffBody => 'Signing in asks only for your password.';

  @override
  String get totpPendingBody =>
      'Setup was started but never confirmed with a code. Set it up again to finish.';

  @override
  String totpRequiredOn(String surfaces) {
    return 'Your tenant requires a second factor for: $surfaces.';
  }

  @override
  String get totpSurfaceWeb => 'the browser';

  @override
  String get totpSurfaceCli => 'the command line';

  @override
  String get totpSurfaceSsh => 'SSH';

  @override
  String totpCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recovery codes left',
      one: '1 recovery code left',
      zero: 'No recovery codes left',
    );
    return '$_temp0';
  }

  @override
  String totpLocked(String time) {
    return 'Too many wrong codes. Codes are refused until $time.';
  }

  @override
  String get totpSetUp => 'Set up';

  @override
  String get totpNewCodes => 'New recovery codes';

  @override
  String get totpNewCodesBody =>
      'Your current recovery codes stop working at once, used or not, and a new set is shown once.';

  @override
  String get totpNewCodesConfirm => 'Replace codes';

  @override
  String get totpRemove => 'Remove second factor';

  @override
  String get totpRemoveBody =>
      'Signing in will ask only for your password, and your recovery codes stop working. If your tenant requires a second factor, you will be asked to set one up again.';

  @override
  String get totpRemoved => 'Second factor removed.';

  @override
  String get totpRemoveCodeIntro =>
      'Enter the current code from your authenticator app, or a recovery code you have not used, to show it is you.';

  @override
  String get totpRemoveCodeMissing =>
      'Enter the code from your authenticator, or a recovery code.';

  @override
  String get totpRemoveCodeWrong =>
      'That code is not right. Use the current code from your authenticator, or a recovery code you have not used.';

  @override
  String get totpCodesHeading => 'Save these recovery codes now';

  @override
  String get totpCodesNote =>
      'Each one signs you in once without your authenticator. They are shown once and cannot be read again; if you lose them, make a new set.';

  @override
  String get totpCodesSaved => 'I have saved them';

  @override
  String get totpConfirm => 'Confirm';

  @override
  String get totpStep1 =>
      '1. Add this key to your authenticator app, or open it there from this device.';

  @override
  String get totpSecretHeading => 'Your authenticator key';

  @override
  String totpSecretNote(String account, String issuer) {
    return 'Account $account at $issuer. Keep it private: anyone holding it can make your codes.';
  }

  @override
  String get totpOpenApp => 'Open in authenticator app';

  @override
  String get totpStep2 => '2. Enter the six-digit code the app shows.';

  @override
  String get sshKeysTitle => 'SSH keys';

  @override
  String get sshKeysInfo =>
      'A key enrolled here signs you in to tix\'s terminal interface over SSH, in this tenant. Revoked keys stay listed so you can tell why one stopped working.';

  @override
  String get sshKeysEmpty => 'No SSH keys yet.';

  @override
  String get sshKeyAdd => 'Add SSH key';

  @override
  String get sshKeyAddSubmit => 'Add key';

  @override
  String get sshKeyAdded => 'SSH key added.';

  @override
  String get sshKeyUnlabelled => 'Unlabelled key';

  @override
  String get sshKeyRevoked => 'Revoked';

  @override
  String sshKeyAddedOn(String date) {
    return 'Added $date';
  }

  @override
  String sshKeyLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String get sshKeyNeverUsed => 'Never used';

  @override
  String sshKeyRevokedOn(String date) {
    return 'Revoked $date';
  }

  @override
  String get sshKeyRevoke => 'Revoke';

  @override
  String sshKeyRevokeBody(String name) {
    return '$name stops signing in over SSH at once. This cannot be undone; enrol the key again to use it.';
  }

  @override
  String get sshKeyRevokedToast => 'SSH key revoked.';

  @override
  String get sessionsTitle => 'Active sessions';

  @override
  String get sessionsInfo =>
      'Your browser and terminal sign-ins to this tenant that have not expired. Revoke any you do not recognise. API tokens are managed under Tokens.';

  @override
  String get sessionsEmpty => 'No active sessions.';

  @override
  String get sessionsNotReadable =>
      'This token cannot list your sessions: it needs the account:read scope, which \"*\" does not include. Sign in with your password, or use a token minted with account:read.';

  @override
  String get sessionsShowMore => 'Show more';

  @override
  String get sessionCurrent => 'This session';

  @override
  String get sessionUnknownAgent => 'Unknown device';

  @override
  String get sessionMethodPassword => 'Password';

  @override
  String get sessionMethodSshKey => 'SSH key';

  @override
  String get sessionMethodSwitch => 'Tenant switch';

  @override
  String get sessionSecondFactor => 'with second factor';

  @override
  String sessionSignedIn(String when) {
    return 'Signed in $when';
  }

  @override
  String sessionExpires(String when) {
    return 'Expires $when';
  }

  @override
  String get sessionRevoke => 'Revoke';

  @override
  String get sessionRevokeTitle => 'Revoke this session?';

  @override
  String sessionRevokeBody(String agent) {
    return '$agent is signed out at once and has to sign in again.';
  }

  @override
  String get sessionRevokeCurrentBody =>
      'This is the session this app is signed in with. Revoking it signs you out here, and you will have to sign in again.';

  @override
  String get sessionRevoked => 'Session revoked.';

  @override
  String get sshKeyPublicKey => 'Public key';

  @override
  String get sshKeyPublicKeyHelp =>
      'The line from your .pub file, as ssh-keygen writes it.';

  @override
  String get sshKeyLabel => 'Label (optional)';

  @override
  String get sshKeyLabelHelp =>
      'Tells this key from your others, such as the machine it lives on.';

  @override
  String get sshKeyAllTenants => 'Every tenant I belong to';

  @override
  String get sshKeyAllTenantsHelp =>
      'Enrols the key in each of your tenants, not only this one.';

  @override
  String get tenantSettingsTitle => 'Tenant settings';

  @override
  String get tenantSaved => 'Saved.';

  @override
  String get tenantGeneralTitle => 'General';

  @override
  String get tenantIconTitle => 'Icon';

  @override
  String get tenantIconInfo =>
      'Shown beside the tenant\'s name in the switcher, so tenants are easy to tell apart. With none, the switcher shows the first letters of the name.';

  @override
  String get avatarTitle => 'Picture';

  @override
  String get avatarHelp =>
      'Shown beside the name wherever it appears in this tenant. PNG, JPEG or WebP; tix crops it to a square and keeps nothing else from the file.';

  @override
  String get avatarChoose => 'Choose picture';

  @override
  String get avatarReplace => 'Replace picture';

  @override
  String get avatarTakePhoto => 'Take photo';

  @override
  String get avatarRemove => 'Remove picture';

  @override
  String get avatarRemoveTitle => 'Remove the picture?';

  @override
  String avatarRemoveBody(String name) {
    return '$name is shown with initials again.';
  }

  @override
  String get avatarSaved => 'Picture saved';

  @override
  String get avatarRemoved => 'Picture removed';

  @override
  String get tenantName => 'Name';

  @override
  String get tenantKey => 'Key';

  @override
  String get tenantKeyHelp =>
      'Short and unique: letters, digits, hyphens and underscores, starting with a letter. It cannot change later.';

  @override
  String get tenantTimezone => 'Time zone';

  @override
  String get tenantTimezoneHelp =>
      'An IANA zone people read dates in unless they chose their own. Empty uses the server\'s.';

  @override
  String get tenantTimeFormat => 'Date format';

  @override
  String get tenantServerDefault => 'Server default';

  @override
  String get tenantThemeTitle => 'Theme';

  @override
  String get tenantThemeInfo =>
      'The colour the tenant shows on every surface: the web, the terminal and this app. Status and priority colours never change with it.';

  @override
  String get tenantThemeDefault => 'default';

  @override
  String get tenantThemeCustom => 'Custom colour';

  @override
  String get tenantThemeCustomHelp =>
      '#rrggbb. tix adjusts it until text on it and around it stays readable.';

  @override
  String get tenantThemeCustomBad =>
      'Write the colour as #rrggbb, such as #0f766e.';

  @override
  String get tenantThemePreview => 'Preview';

  @override
  String get tenantThemeSampleRow => 'A selected row';

  @override
  String get tenantThemeSampleLink => 'A link';

  @override
  String get tenantThemeSampleButton => 'New task';

  @override
  String get tenantThemeSaved => 'Theme saved.';

  @override
  String get tenantTotpTitle => 'Second factor';

  @override
  String get tenantTotpInfo =>
      'Require a code from an authenticator app when people sign in. Someone without one is taken through setting it up at sign-in, so turning this on cannot lock anyone out.';

  @override
  String get tenantTotpWeb => 'Require it in the browser';

  @override
  String get tenantTotpCli => 'Require it on the command line';

  @override
  String get tenantTotpSsh => 'Require it over SSH, on top of the key';

  @override
  String get tenantTotpNone => 'Not required';

  @override
  String get tenantTotpBadge => 'Second factor';

  @override
  String get tenantLeaseTitle => 'Claims';

  @override
  String get tenantLeaseInfo =>
      'How long an agent\'s claim on a task lasts. A project, workflow or claim can ask for less; the server\'s ceiling always wins.';

  @override
  String get tenantLeaseDefault => 'Default lease';

  @override
  String get tenantLeaseDefaultHelp =>
      'A duration such as 30m or 2h. Empty uses the server\'s.';

  @override
  String get tenantLeaseMax => 'Longest lease';

  @override
  String get tenantLeaseMaxHelp =>
      'Caps every claim in this tenant. It can lower the server\'s ceiling, never raise it.';

  @override
  String get tenantSessionTitle => 'Sessions';

  @override
  String get tenantSessionInfo =>
      'How long a sign-in on this tenant lasts. Each setting can be shorter than the server\'s, never longer.';

  @override
  String get tenantSessionTtl => 'Sign-in lasts';

  @override
  String get tenantSessionTtlInfo =>
      'How long a sign-in on this tenant lasts from the moment it is made, such as 8h. It can be shorter than the server\'s but not longer. Sessions already signed in keep the expiry they were given.';

  @override
  String get tenantSessionIdle => 'Sign out when idle for';

  @override
  String get tenantSessionIdleInfo =>
      'End a session nobody has used for this long, such as 30m, kept signed in or not. It applies to sessions already signed in as soon as it is saved. It can be shorter than the server\'s but not longer; empty with no server setting means never.';

  @override
  String get tenantSessionRemember => 'Keep me signed in lasts';

  @override
  String get tenantSessionRememberInfo =>
      'How long a sign-in lasts when the person ticks Keep me signed in, such as 7d, or off to stop offering it. It can be shorter than the server\'s but not longer.';

  @override
  String get tenantSessionNever => 'never';

  @override
  String get tenantSessionNote =>
      'Leave any empty to use the server\'s setting, shown greyed.';

  @override
  String get tenantArtifactTitle => 'Artifacts';

  @override
  String get tenantArtifactInfo =>
      'The files an artifact may carry on this tenant. Each limit can be tighter than the server\'s, never looser.';

  @override
  String get tenantArtifactMaxBytes => 'Largest artifact file';

  @override
  String get tenantArtifactMaxBytesInfo =>
      'The largest file an artifact may carry on this tenant, such as 512KiB or 5MiB. It can be lower than the server\'s limit but not higher. Files already attached stay as they are.';

  @override
  String get tenantArtifactSizeBad =>
      'Write a size such as 1048576, 512KiB or 5MiB.';

  @override
  String get tenantArtifactTypes => 'Accepted artifact types';

  @override
  String get tenantArtifactTypesInfo =>
      'The media types an artifact file may have on this tenant, separated by commas, such as image/*, application/pdf. Only types the server accepts can be listed. Whatever the type, a file is always offered as a download and never opened in the browser.';

  @override
  String get tenantArtifactNote =>
      'Leave either empty to use the server\'s limit, shown greyed.';

  @override
  String get tenantTrashTitle => 'Trash';

  @override
  String get tenantTrashKeep => 'Keep deleted tasks in a trash';

  @override
  String get tenantTrashOnBody =>
      'Deleted tasks can be restored until housekeeping empties the trash.';

  @override
  String get tenantTrashOffBody =>
      'Deleting a task is permanent. Tasks already in the trash stay there.';

  @override
  String get tenantTrashOnShort => 'Deleted tasks go to the trash';

  @override
  String get tenantTrashOffShort => 'Deleting is permanent';

  @override
  String get tenantDelete => 'Delete tenant';

  @override
  String get tenantDeleteHelp =>
      'Its data stops being reachable and its domains stop resolving.';

  @override
  String get tenantDeleteCurrent =>
      'This is the tenant you are working in. Switch to another one to delete it.';

  @override
  String tenantDeleteBody(String name, String key) {
    return '$name ($key) and everything in it stop being reachable, for everyone, and its domains stop resolving. Only the server\'s operator can bring it back.';
  }

  @override
  String tenantDeleted(String name) {
    return 'Deleted $name.';
  }

  @override
  String get tenantsTitle => 'Tenants';

  @override
  String get tenantsSubtitle => 'Every tenant on this server';

  @override
  String get tenantsEmpty => 'No tenants.';

  @override
  String get tenantsEmptyBody => 'Create one with its first admin.';

  @override
  String get tenantsPick => 'Pick a tenant to see it here.';

  @override
  String get tenantCreate => 'New tenant';

  @override
  String get tenantCreateSubmit => 'Create tenant';

  @override
  String tenantCreated(String name) {
    return 'Created $name.';
  }

  @override
  String get tenantFirstAdmin => 'First admin';

  @override
  String get tenantFirstAdminHelp =>
      'Becomes an admin of the new tenant. An address that already has an account keeps its password and second factor.';

  @override
  String get tenantPasswordHelp =>
      'At least 12 characters. Leave it empty and tix generates one, shown once.';

  @override
  String get tenantCredentialsHeading => 'Copy these passwords now';

  @override
  String get tenantCredentialsNote =>
      'tix generated them and shows them once; nothing stores them. Hand each to its admin, who chooses a new one at first sign-in. If one is lost, set a new password.';

  @override
  String get tenantCurrent => 'Current';

  @override
  String get tenantMember => 'Member';

  @override
  String get tenantNoTrash => 'No trash';

  @override
  String get tenantOverview => 'Overview';

  @override
  String get tenantCreatedAt => 'Created';

  @override
  String get tenantSwitch => 'Switch to this tenant';

  @override
  String get tenantJoinSwitch => 'Join and switch';

  @override
  String tenantJoinBody(String name) {
    return 'You are not a member of $name. As a global admin you can add yourself as an admin and switch to it. The change is in your account log.';
  }

  @override
  String get tenantJoinConfirm => 'Join as admin';

  @override
  String get tenantSwitchPinned =>
      'This connection reaches one tenant only. Sign in with a switchable connection to move between tenants.';

  @override
  String get tenantUsersTitle => 'Users';

  @override
  String get tenantDomainsEmpty => 'No domains map to this tenant.';

  @override
  String get domainsTitle => 'Domains';

  @override
  String get domainsSubtitle => 'Hostnames that open this tenant';

  @override
  String get domainsBody =>
      'A request that arrives on one of these hostnames reaches this tenant without naming it.';

  @override
  String get domainsEmpty => 'No domains yet.';

  @override
  String get domainsEmptyBody =>
      'Map a hostname so people reach this tenant at its own address.';

  @override
  String get domainAdd => 'Add domain';

  @override
  String get domainAddSubmit => 'Add domain';

  @override
  String get domainAdded => 'Domain added.';

  @override
  String get domainHostname => 'Hostname';

  @override
  String get domainHostnameHelp =>
      'Lowercased; any port or trailing dot is dropped.';

  @override
  String get domainCertMode => 'Certificate';

  @override
  String get domainCertNone => 'Terminated elsewhere';

  @override
  String get domainCertFile => 'Certificate file';

  @override
  String get domainCertNoneHelp =>
      'A proxy in front of tix holds the certificate, or the host is plain HTTP.';

  @override
  String get domainCertFileHelp =>
      'tix serves TLS itself from PEM files on the server.';

  @override
  String get domainCertPath => 'Certificate path on the server';

  @override
  String get domainKeyPath => 'Private key path on the server';

  @override
  String get domainVerified => 'Verified';

  @override
  String get domainShared => 'Shared';

  @override
  String get domainSharedInfo =>
      'A shared hostname also serves the tenant a credential or the X-Tix-Tenant header names, as a host no domain claims does. Only a global admin sets it.';

  @override
  String get domainRemove => 'Remove domain';

  @override
  String domainRemoveBody(String hostname) {
    return 'Requests to $hostname stop reaching this tenant. People who use that address have to use another one.';
  }

  @override
  String get domainRemoved => 'Domain removed.';

  @override
  String get serverTitle => 'Server';

  @override
  String serverVersion(String version) {
    return 'tix $version';
  }

  @override
  String get serverStatusTitle => 'Status';

  @override
  String get serverVersionLabel => 'Version';

  @override
  String get serverHealth => 'Health';

  @override
  String get serverAddress => 'Address';

  @override
  String get serverId => 'Server process';

  @override
  String get serverCountTenant => 'Live connections in this tenant';

  @override
  String get serverCountEvents => 'Live update streams';

  @override
  String get serverCountSsh => 'SSH sessions';

  @override
  String get serverCountProcess => 'Connections on this server';

  @override
  String get serverCountProcessInfo =>
      'Every connection this server process holds, across all tenants. It is capacity, not a directory, so it names nobody.';

  @override
  String get connectionsTitle => 'Live connections';

  @override
  String get connectionsInfo =>
      'The live update streams and SSH sessions of this tenant that this server process holds. Ending one closes it; the client may connect again.';

  @override
  String get connectionsEmpty => 'No live connections.';

  @override
  String get connectionEvents => 'Live updates';

  @override
  String get connectionSsh => 'SSH';

  @override
  String connectionSince(String date) {
    return 'since $date';
  }

  @override
  String get connectionEnd => 'End';

  @override
  String get connectionEndBody =>
      'The connection closes at once. A client that is still running may connect again; revoke its token or key to keep it out.';

  @override
  String get connectionEnded => 'Connection ended.';

  @override
  String get globalAdminsTitle => 'Global admins';

  @override
  String get globalAdminsSubtitle =>
      'People who administer every tenant on this server';

  @override
  String get globalAdminsEmpty => 'No global admins.';

  @override
  String get globalAdminGrant => 'Grant global admin';

  @override
  String get globalAdminGrantSubmit => 'Grant';

  @override
  String get globalAdminGrantHelp =>
      'The account with this email can then create tenants and administer every one of them.';

  @override
  String get globalAdminGranted => 'Global admin granted.';

  @override
  String get globalAdminRevoke => 'Revoke';

  @override
  String globalAdminRevokeBody(String email) {
    return '$email stops administering every tenant at once. Their memberships stay as they are.';
  }

  @override
  String get globalAdminRevoked => 'Global admin revoked.';

  @override
  String get globalAdminBadge => 'Global admin';

  @override
  String get adminRoleAdmin => 'Admin';

  @override
  String get adminRoleMember => 'Member';

  @override
  String get adminRoleViewer => 'Viewer';

  @override
  String get adminRoleNone => 'No role';

  @override
  String get adminUsersEmpty => 'No users in this tenant.';

  @override
  String get adminUsersEmptyBody =>
      'Create a user, or add an account that already exists.';

  @override
  String get adminUserCreate => 'New user';

  @override
  String get adminUserCreateSubmit => 'Create user';

  @override
  String get adminUserActions => 'User actions';

  @override
  String get adminUserEdit => 'Edit';

  @override
  String adminUserEditTitle(String email) {
    return 'Edit $email';
  }

  @override
  String get adminUserDelete => 'Delete user';

  @override
  String adminUserDeleteBody(String email) {
    return '$email loses this tenant: their membership is revoked and their sessions and tokens here end. Their account stays for other tenants.';
  }

  @override
  String get adminUserClearTotp => 'Clear second factor';

  @override
  String get adminUserClearTotpConfirm => 'Clear it';

  @override
  String adminUserClearTotpBody(String email) {
    return '$email signs in with their password alone until they set up a second factor again. Do this only when they have lost their authenticator and their recovery codes.';
  }

  @override
  String get adminUserEmail => 'Email';

  @override
  String get adminUserHandle => 'Handle';

  @override
  String get adminUserHandleHelp =>
      'Their short name in this tenant. Empty uses the part of the email before the @.';

  @override
  String get adminUserDisplayName => 'Display name';

  @override
  String get adminUserPassword => 'Password';

  @override
  String get adminUserPasswordHelp =>
      'At least 12 characters. Leave it empty for a user who signs in another way or is invited later.';

  @override
  String get adminUserNewPassword => 'New password';

  @override
  String get adminUserNewPasswordHelp =>
      'Leave it empty to keep the current one.';

  @override
  String get adminUserRole => 'Role';

  @override
  String get adminUserDisabled => 'Disabled';

  @override
  String get adminUserDisabledSwitch => 'Disabled';

  @override
  String get adminUserDisabledHelp =>
      'A disabled user cannot sign in; their sessions and tokens end at once.';

  @override
  String get adminUserMustChangePassword => 'Must change password';

  @override
  String get adminUserMustChangeSwitch =>
      'Choose a new password at next sign-in';

  @override
  String get adminUserTotp => 'Second factor';

  @override
  String get adminMemberAdd => 'Add existing account';

  @override
  String get adminMemberAddSubmit => 'Add to tenant';

  @override
  String get adminMemberAddHelp =>
      'The person keeps their password and second factor and is not asked to accept.';

  @override
  String get adminAccountLogTitle => 'Account log';

  @override
  String get adminAccountLogEmpty => 'Nothing logged for this account.';

  @override
  String get adminAccountLogEmptyBody =>
      'Changes to its password, second factor, standing and memberships show here.';

  @override
  String adminAccountLogBy(String who) {
    return 'by $who';
  }

  @override
  String adminAccountLogVia(String channel) {
    return 'via $channel';
  }

  @override
  String get adminAccountLogSystem => 'the system';

  @override
  String get taskReclaim => 'Reclaim the lease';

  @override
  String get taskReclaimSubmit => 'Reclaim';

  @override
  String get taskReclaimBody =>
      'Ends the lease another actor holds on this task, for when its worker died. That worker\'s next renewal is refused.';

  @override
  String get taskReclaimReason => 'Reason (optional)';

  @override
  String get taskReclaimReasonHelp => 'Kept in the task\'s history.';

  @override
  String taskReclaimed(String ref) {
    return 'Reclaimed the lease on $ref.';
  }

  @override
  String get totpWrongCode =>
      'That code is not right. Check the time on this device and try the next one.';

  @override
  String get tenantThemeSampleStatus => 'Doing';

  @override
  String get tenantSettingsSubtitle =>
      'Name, theme, second factor, claims and trash';

  @override
  String get serverSubtitle => 'Version and live connections';

  @override
  String get webhooksTitle => 'Webhooks';

  @override
  String get webhooksSubtitle =>
      'tix posts each event to these addresses, signed with the endpoint\'s secret.';

  @override
  String get webhookNew => 'New endpoint';

  @override
  String get webhookEdit => 'Edit endpoint';

  @override
  String get webhookEndpoints => 'Endpoints';

  @override
  String get webhookEndpointsInfo =>
      'An endpoint receives every event, or only the types it names. An inactive one receives nothing until it is turned back on.';

  @override
  String get webhooksEmpty => 'No webhook endpoints yet.';

  @override
  String get webhooksEmptyBody =>
      'Add an https address and tix will post events to it as they happen.';

  @override
  String get webhookEveryEvent => 'Every event';

  @override
  String get webhookActive => 'Active';

  @override
  String get webhookInactive => 'Inactive';

  @override
  String get webhookActiveHelp => 'An inactive endpoint receives nothing.';

  @override
  String get webhookShowDeliveries => 'Show its deliveries';

  @override
  String get webhookDelete => 'Delete endpoint';

  @override
  String get webhookDeleteTitle => 'Delete this endpoint?';

  @override
  String webhookDeleteBody(String url) {
    return '$url stops receiving events, and its pending deliveries are dropped. This cannot be undone.';
  }

  @override
  String get webhookDeleted => 'Endpoint deleted.';

  @override
  String get webhookUrl => 'Address';

  @override
  String get webhookUrlHelp =>
      'Must use https, unless it is a loopback address.';

  @override
  String get webhookEvents => 'Event types';

  @override
  String get webhookEventsHelp =>
      'Separated by commas; a type may end in *. Empty sends every event.';

  @override
  String get webhookSecret => 'Signing secret';

  @override
  String get webhookSecretNewHelp =>
      'Leave it empty and tix generates one, shown here once.';

  @override
  String get webhookSecretKeepHelp =>
      'Leave it empty to keep the current secret.';

  @override
  String get webhookSave => 'Save endpoint';

  @override
  String get webhookSaved => 'Endpoint saved.';

  @override
  String get webhookSecretHeading => 'Copy this signing secret now';

  @override
  String get webhookSecretNote =>
      'It is shown once and cannot be read back. Configure it on the receiving end; if you lose it, save the endpoint again with a secret of your own.';

  @override
  String get webhookSecretDone => 'I have copied it';

  @override
  String get webhookDeliveries => 'Deliveries';

  @override
  String get webhookDeliveriesAll => 'Every endpoint, newest first.';

  @override
  String webhookDeliveriesFor(String url) {
    return 'For $url, newest first.';
  }

  @override
  String get webhookDeliveriesShowAll => 'Show every endpoint';

  @override
  String get webhookDeliveriesEmpty => 'No deliveries.';

  @override
  String get webhookDeliveriesEmptyBody =>
      'Deliveries appear here as events are sent.';

  @override
  String get webhookStatusAny => 'Any';

  @override
  String get webhookStatusPending => 'Pending';

  @override
  String get webhookStatusDelivered => 'Delivered';

  @override
  String get webhookStatusFailed => 'Failed';

  @override
  String get webhookStatusUnknown => 'Unknown';

  @override
  String webhookEvent(int seq) {
    return 'Event $seq';
  }

  @override
  String webhookAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String webhookHttpStatus(int code) {
    return 'HTTP $code';
  }

  @override
  String webhookNextAttempt(String when) {
    return 'next attempt $when';
  }

  @override
  String get webhookRedeliver => 'Redeliver';

  @override
  String get webhookRedelivered => 'Queued for another attempt.';

  @override
  String get webhookPing => 'Send test';

  @override
  String get webhookPingTitle => 'Test event';

  @override
  String webhookPingSent(String url) {
    return 'tix sent a signed webhook.ping event to $url.';
  }

  @override
  String get webhookPingPending =>
      'Not attempted yet. The delivery log shows the result once tix tries it.';

  @override
  String get syncTitle => 'External sync';

  @override
  String get syncSubtitle =>
      'Import work from Jira, OpenProject or a file. Runs happen on the server.';

  @override
  String get syncNew => 'New source';

  @override
  String get syncSources => 'Sources';

  @override
  String get syncSourcesInfo =>
      'Each source keeps a cursor, so a run imports only what changed since the last one. A full run starts again from the beginning.';

  @override
  String get syncEmpty => 'No sync sources yet.';

  @override
  String get syncEmptyBody =>
      'Add a source to import tasks from another tracker.';

  @override
  String get syncStatusOk => 'Last run ok';

  @override
  String get syncStatusFailed => 'Last run failed';

  @override
  String get syncStatusRunning => 'Running';

  @override
  String get syncStatusNever => 'Never run';

  @override
  String get syncNeverRun => 'Not run yet.';

  @override
  String syncLastRun(String when) {
    return 'Last run $when.';
  }

  @override
  String syncStoredCredentials(String names) {
    return 'Stored credentials: $names';
  }

  @override
  String get syncMissing => 'A run is refused until the server has:';

  @override
  String get syncReady => 'Ready to run.';

  @override
  String get syncRunNow => 'Run now';

  @override
  String get syncPreview => 'Preview';

  @override
  String get syncEdit => 'Edit';

  @override
  String get syncDelete => 'Delete source';

  @override
  String get syncDeleteTitle => 'Delete this source?';

  @override
  String syncDeleteBody(String name) {
    return '$name and how far it had read are removed. Tasks it already imported stay. This cannot be undone.';
  }

  @override
  String get syncDeleted => 'Source deleted.';

  @override
  String syncSaved(String name) {
    return 'Saved $name.';
  }

  @override
  String syncRunTitle(String name) {
    return 'Run $name';
  }

  @override
  String get syncRunBody =>
      'Preview counts what a run would do and changes nothing.';

  @override
  String get syncFull => 'Full run';

  @override
  String get syncFullHelp =>
      'Read everything again from the beginning instead of from where the last run stopped.';

  @override
  String get syncPreviewTitle => 'Preview';

  @override
  String get syncDoneTitle => 'Run finished';

  @override
  String get syncPreviewNote => 'Nothing was changed.';

  @override
  String syncCounts(int created, int updated, int skipped, int deleted) {
    return '$created created · $updated updated · $skipped skipped · $deleted deleted';
  }

  @override
  String get syncUnmatched => 'People with no match here';

  @override
  String get syncWarnings => 'Warnings';

  @override
  String syncWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String get syncRuns => 'Run history';

  @override
  String get syncRunsEmpty => 'No finished runs.';

  @override
  String get syncRunsEmptyBody =>
      'A run that fails is not listed here; the source shows it.';

  @override
  String syncEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get syncFormIntro =>
      'Settings and the mapping are stored on the server. Credentials are sealed there and never shown again.';

  @override
  String get syncName => 'Name';

  @override
  String get syncNameHelp => 'Names the source within its system.';

  @override
  String get syncMapping => 'Mapping document (YAML)';

  @override
  String get syncMappingHelp => 'Left empty, the stored document is kept.';

  @override
  String get syncMappingPath => 'Mapping file on the server';

  @override
  String get syncMappingPathHelp =>
      'Only read from this tenant\'s directory under the server\'s sync.file_root.';

  @override
  String get syncCredentials => 'Credentials';

  @override
  String get syncCredentialsHelp =>
      'Write only. Any of them replaces the stored set; leave all empty to keep it.';

  @override
  String get syncToken => 'Token';

  @override
  String get syncUser => 'User';

  @override
  String get syncPassword => 'Password or API key';

  @override
  String get syncClearCredentials => 'Remove the stored credentials';

  @override
  String get syncCheck => 'Check';

  @override
  String get syncSave => 'Save source';

  @override
  String syncMappingFrom(String origin) {
    return 'Mapping: $origin';
  }

  @override
  String syncCredentialsFrom(String origin) {
    return 'Credentials: $origin';
  }

  @override
  String get syncFromStored => 'stored on the source';

  @override
  String get syncFromEnv => 'from the environment';

  @override
  String get syncFromMappingPath => 'file on the server';

  @override
  String get syncFromNone => 'not needed';

  @override
  String get syncFromMissing => 'missing';

  @override
  String syncSummaryProject(String project) {
    return 'Lands in project $project';
  }

  @override
  String syncSummaryIdentity(String field) {
    return 'Matched by $field';
  }

  @override
  String get retentionTitle => 'Retention';

  @override
  String get retentionSubtitle => 'How long this tenant keeps its logs.';

  @override
  String get retentionWindows => 'Keep for';

  @override
  String get retentionWindowsHelp =>
      'In days. Older records are removed when the log is pruned.';

  @override
  String get retentionEvents => 'Events';

  @override
  String get retentionEventsHelp => 'The live update stream. Default 30 days.';

  @override
  String get retentionAudit => 'Audit entries';

  @override
  String get retentionAuditHelp => 'Who changed what. Default 365 days.';

  @override
  String get retentionDeliveries => 'Webhook deliveries';

  @override
  String get retentionDeliveriesHelp => 'The delivery log. Default 30 days.';

  @override
  String get retentionSave => 'Save retention';

  @override
  String get retentionSaved => 'Retention saved.';

  @override
  String get retentionPruneSection => 'Prune now';

  @override
  String get retentionPruneHelp =>
      'Removes everything past its window at once, instead of waiting for the server to do it.';

  @override
  String get retentionPreview => 'Preview';

  @override
  String get retentionPrune => 'Prune';

  @override
  String get retentionPruneTitle => 'Prune old records?';

  @override
  String get retentionPruneBody =>
      'Events, audit entries and webhook deliveries past their window are deleted for good.';

  @override
  String get retentionPruned => 'Pruned.';

  @override
  String retentionWouldPrune(int events, int audit, int deliveries) {
    return 'Would remove $events events, $audit audit entries and $deliveries deliveries.';
  }

  @override
  String retentionDidPrune(int events, int audit, int deliveries) {
    return 'Removed $events events, $audit audit entries and $deliveries deliveries.';
  }

  @override
  String retentionKeptForSubscribers(int count) {
    return '$count events past their window are kept until a subscriber has read them.';
  }

  @override
  String get housekeepingTitle => 'Housekeeping';

  @override
  String get housekeepingSubtitle =>
      'Clears finished work out of the lists and empties the trash.';

  @override
  String get housekeepingPaused =>
      'Housekeeping is paused while the trash is off: no rule runs.';

  @override
  String get housekeepingRules => 'Rules';

  @override
  String get housekeepingRulesHelp =>
      'A number of days, or off. Projects can override these.';

  @override
  String get housekeepingDone => 'Done tasks move to the trash after';

  @override
  String get housekeepingDoneHelp => 'Days since they were done.';

  @override
  String get housekeepingCancelled => 'Cancelled tasks move to the trash after';

  @override
  String get housekeepingCancelledHelp => 'Days since they were cancelled.';

  @override
  String get housekeepingTrash => 'The trash deletes tasks for good after';

  @override
  String get housekeepingTrashHelp => 'Days in the trash.';

  @override
  String housekeepingPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks due now.',
      one: '1 task due now.',
      zero: 'Nothing due now.',
    );
    return '$_temp0';
  }

  @override
  String get housekeepingSave => 'Save rules';

  @override
  String get housekeepingSaved => 'Rules saved.';

  @override
  String get housekeepingRunSection => 'Run now';

  @override
  String get housekeepingRunHelp =>
      'Applies the rules once, in batches, instead of waiting for the server\'s next pass.';

  @override
  String get housekeepingPreview => 'Preview';

  @override
  String get housekeepingRun => 'Run housekeeping';

  @override
  String get housekeepingRunTitle => 'Run housekeeping now?';

  @override
  String get housekeepingRunBody =>
      'Finished tasks past their rule move to the trash, and tasks past the trash rule are deleted for good.';

  @override
  String housekeepingWould(int done, int cancelled, int trash) {
    return 'Would move $done done and $cancelled cancelled tasks to the trash, and delete $trash for good.';
  }

  @override
  String housekeepingDid(int done, int cancelled, int trash) {
    return 'Moved $done done and $cancelled cancelled tasks to the trash, and deleted $trash for good.';
  }

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashSubtitle => 'Deleted tasks, until housekeeping empties them.';

  @override
  String get trashExplain =>
      'Restore puts a task back where it was. Delete for good removes it and its trashed subtasks permanently, as the housekeeping trash rule does when it expires them.';

  @override
  String get trashEmpty => 'The trash is empty.';

  @override
  String get trashEmptyBody => 'Deleted tasks wait here and can be restored.';

  @override
  String get trashRestore => 'Restore';

  @override
  String trashRestored(String ref) {
    return 'Restored $ref.';
  }

  @override
  String trashDeletedAt(String when) {
    return 'deleted $when';
  }

  @override
  String get trashPurge => 'Delete for good';

  @override
  String get trashPurgeTitle => 'Delete for good?';

  @override
  String trashPurgeBody(String ref, String title) {
    return '$ref “$title” and its trashed subtasks are deleted permanently. This cannot be undone.';
  }

  @override
  String trashPurged(String ref) {
    return 'Deleted $ref for good.';
  }

  @override
  String get activityTitle => 'Activity';

  @override
  String get auditSubtitle => 'Every change in this tenant, newest first.';

  @override
  String get auditSearch => 'Search actions, records and values';

  @override
  String get auditVia => 'Channel';

  @override
  String get auditSource => 'Surface';

  @override
  String get auditMoreFilters => 'More filters';

  @override
  String auditMoreFiltersCount(int count) {
    return 'More filters ($count)';
  }

  @override
  String get auditClear => 'Clear filters';

  @override
  String get auditFilters => 'Filter the audit log';

  @override
  String get auditApply => 'Apply';

  @override
  String get auditActor => 'Actor';

  @override
  String get auditActorHelp =>
      'The actor\'s ID. The list of people and agents could not be read.';

  @override
  String get auditAction => 'Action';

  @override
  String get auditToken => 'API token';

  @override
  String get auditTokenHelp => 'The token\'s name.';

  @override
  String auditSince(String day) {
    return 'From $day';
  }

  @override
  String auditUntil(String day) {
    return 'To $day';
  }

  @override
  String get auditAnyTime => 'any time';

  @override
  String get auditEmpty => 'Nothing recorded yet.';

  @override
  String get auditEmptyBody =>
      'Changes appear here as people and agents make them.';

  @override
  String get auditNoMatch => 'No entries match.';

  @override
  String get auditNoMatchBody => 'Loosen or clear the filters.';

  @override
  String get auditPick => 'Pick an entry';

  @override
  String get auditPickBody => 'Its detail shows here.';

  @override
  String get auditSeq => 'Entry';

  @override
  String get auditWhen => 'When';

  @override
  String get auditSystem => 'the system';

  @override
  String get auditSubject => 'Record';

  @override
  String get auditTokenId => 'Token id';

  @override
  String get auditSession => 'Session';

  @override
  String get auditKey => 'SSH key';

  @override
  String get auditClient => 'Client address';

  @override
  String get auditOrigin => 'Origin';

  @override
  String get auditHost => 'Host';

  @override
  String get auditOsUser => 'System user';

  @override
  String get auditJob => 'Job';

  @override
  String get auditUserAgent => 'User agent';

  @override
  String get auditBefore => 'Before';

  @override
  String get auditAfter => 'After';

  @override
  String auditKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'task': 'Task',
      'comment': 'Comment',
      'artifact': 'Artifact',
      'project': 'Project',
      'workflow': 'Workflow',
      'user': 'User',
      'actor': 'Actor',
      'membership': 'Membership',
      'session': 'Sign-in session',
      'api_token': 'API token',
      'ssh_key': 'SSH key',
      'webhook': 'Webhook',
      'webhook_delivery': 'Webhook delivery',
      'tenant': 'Tenant',
      'domain': 'Domain',
      'field_def': 'Custom field',
      'tag': 'Tag',
      'sync_source': 'Sync source',
      'project_access': 'Project access',
      'user_invite': 'Invite',
      'other': 'Record',
    });
    return '$_temp0';
  }

  @override
  String auditVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'created': 'created',
      'updated': 'updated',
      'deleted': 'deleted',
      'added': 'added',
      'removed': 'removed',
      'edited': 'edited',
      'saved': 'saved',
      'moved': 'moved',
      'statusChanged': 'status changed',
      'claimed': 'claimed',
      'released': 'released',
      'reclaimed': 'reclaimed',
      'leaseExpired': 'lease expired',
      'archived': 'archived',
      'restored': 'restored',
      'purged': 'purged',
      'starred': 'starred',
      'unstarred': 'unstarred',
      'snoozed': 'snoozed',
      'woken': 'woken',
      'reacted': 'reaction added',
      'unreacted': 'reaction removed',
      'signedIn': 'signed in',
      'signedOut': 'signed out',
      'signedUp': 'signed up',
      'passwordChanged': 'password changed',
      'revoked': 'revoked',
      'rotated': 'rotated',
      'granted': 'access granted',
      'ungranted': 'access removed',
      'restricted': 'restricted',
      'accessChanged': 'access changed',
      'delivered': 'delivered',
      'redelivered': 'redelivered',
      'tested': 'tested',
      'copied': 'copied',
      'imported': 'imported',
      'exported': 'exported',
      'approved': 'approved',
      'accepted': 'accepted',
      'ended': 'ended',
      'migrated': 'migrated',
      'other': 'changed',
    });
    return '$_temp0';
  }

  @override
  String auditViaName(String via) {
    String _temp0 = intl.Intl.selectLogic(via, {
      'web': 'Web',
      'api': 'API',
      'cli_local': 'CLI (local)',
      'cli_remote': 'CLI (remote)',
      'ssh': 'SSH',
      'mcp': 'MCP',
      'sync': 'Sync',
      'import': 'Import',
      'scim': 'SCIM',
      'caldav': 'CalDAV',
      'system': 'System',
      'unknown': 'Unknown',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String auditSourceName(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'cli': 'CLI',
      'api': 'API',
      'web': 'Web',
      'tui': 'Terminal UI',
      'system': 'System',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String auditActionPhrase(String kind, String verb) {
    return '$kind $verb';
  }

  @override
  String get auditKind => 'Kind of record';

  @override
  String get auditKindHelp => 'tix filters one kind of record at a time.';

  @override
  String get auditText => 'Text';

  @override
  String get auditAnyone => 'Anyone';

  @override
  String get auditActive => 'Active filters';

  @override
  String auditTerm(String name, String value) {
    return '$name: $value';
  }

  @override
  String get timeJustNow => 'just now';

  @override
  String get timeInAMoment => 'in a moment';

  @override
  String timeAgoMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n minutes',
      one: 'in 1 minute',
    );
    return '$_temp0';
  }

  @override
  String timeInHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n hours',
      one: 'in 1 hour',
    );
    return '$_temp0';
  }

  @override
  String timeInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String timeInMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n months',
      one: 'in 1 month',
    );
    return '$_temp0';
  }

  @override
  String timeInYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n years',
      one: 'in 1 year',
    );
    return '$_temp0';
  }

  @override
  String get timeFormatIso => 'ISO';

  @override
  String get timeFormatRfc3339 => 'RFC 3339';

  @override
  String get timeFormatShort => 'Short';

  @override
  String get timeFormatLong => 'Long';

  @override
  String get timeFormatDotted => 'Dotted';

  @override
  String get timeFormatDayfirst => 'Day first';

  @override
  String get timeFormatUs => 'US';

  @override
  String get timeFormatRelative => 'Relative';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String settingsNoMatch(String query) {
    return 'No setting matches “$query”';
  }

  @override
  String get settingsNoMatchBody => 'Try another word, or clear the search.';

  @override
  String get settingsScopeDevice => 'On this device';

  @override
  String get settingsScopeAccount => 'Synced to your account';

  @override
  String get settingsScopeTenant => 'Whole tenant';

  @override
  String get settingsGroupDevice => 'This device';

  @override
  String get settingsGroupDeviceHelp =>
      'Kept on this device only. Your other devices and the web keep their own.';

  @override
  String settingsGroupAccount(String tenant) {
    return 'Your account on $tenant';
  }

  @override
  String get settingsGroupAccountHelp =>
      'Kept by the server with your account, so they follow you to every device, the web and the command line.';

  @override
  String get settingsGroupTenant => 'This tenant';

  @override
  String settingsGroupTenantHelp(String tenant) {
    return 'Settings for everyone in $tenant. Only administrators see these.';
  }

  @override
  String get settingsReduceMotion => 'Reduce motion';

  @override
  String get settingsReduceMotionHelp =>
      'Keeps the app still even when the system allows animation.';

  @override
  String get settingsHaptics => 'Touch feedback';

  @override
  String get settingsHapticsHelp =>
      'A short buzz on swipes, completed tasks and refusals.';

  @override
  String get settingsLanguageHelp =>
      'tix keeps no language with your account, so each device and browser picks its own.';

  @override
  String get settingsStartTitle => 'Start screen';

  @override
  String get settingsStartHelp =>
      'Where the app opens when it starts or after you sign in.';

  @override
  String get settingsDeviceNotifTitle => 'Notifications on this device';

  @override
  String get settingsDeviceNotifSubtitle =>
      'Whether this device alerts you, and for which kinds';

  @override
  String get settingsProfileTitle => 'Profile';

  @override
  String get settingsDatesTitle => 'Dates and times';

  @override
  String get settingsDatesHelp =>
      'Kept with your account, so every device, browser and terminal shows dates this way. Inherit follows your tenant’s default, which follows the server\'s.';

  @override
  String get settingsDateFormat => 'Date format';

  @override
  String get settingsDateFormatHelp =>
      'How every timestamp in the app is written. tix reads dates you type the same way on the web.';

  @override
  String get settingsTimeZone => 'Time zone';

  @override
  String get settingsTimeZoneHelp =>
      'The zone every time in the app is shown in, and where today ends for due dates.';

  @override
  String get settingsInherit => 'Inherit';

  @override
  String settingsInheritValue(String value) {
    return 'Inherit: $value';
  }

  @override
  String settingsInUse(String value, String source) {
    return 'In use: $value, from $source';
  }

  @override
  String get settingsSourceUser => 'your choice';

  @override
  String get settingsSourceTenant => 'the tenant default';

  @override
  String get settingsSourceGlobal => 'the server default';

  @override
  String get settingsDeviceFormat => 'this device’s format';

  @override
  String settingsDeviceZone(String zone) {
    return 'this device’s zone ($zone)';
  }

  @override
  String get settingsDatesNotPersonal =>
      'This credential is not a person, so it reads your tenant’s defaults and cannot keep its own.';

  @override
  String get settingsDatesLoading =>
      'Reading your date settings from the server…';

  @override
  String get settingsDatesUnsupported =>
      'This version of tix keeps no date preferences, so dates follow this device. A newer tix server adds them.';

  @override
  String get settingsDatesFailed =>
      'The server did not answer, so dates follow this device for now.';

  @override
  String get settingsDatesSaved => 'Saved with your account';

  @override
  String get settingsZoneSearch => 'Search time zones';

  @override
  String get settingsZoneNone => 'No time zone matches.';

  @override
  String get settingsInboxTitle => 'Inbox and channels';

  @override
  String get settingsInboxSubtitle =>
      'Which kinds reach your inbox, and your personal channels';

  @override
  String get settingsFiltersTitle => 'Saved filters';

  @override
  String get settingsFiltersSubtitle =>
      'Rename, share or delete the filters you keep';

  @override
  String get settingsArrangementTitle => 'Board and lanes';

  @override
  String get settingsArrangementHelp =>
      'The groups you hid, starred, collapsed or moved on the board, in lanes and on My work.';

  @override
  String get settingsArrangementReset => 'Reset';

  @override
  String get settingsArrangementResetTitle => 'Reset board and lanes';

  @override
  String get settingsArrangementResetBody =>
      'Every group on the board, in lanes and on My work goes back where tix puts it, on every device and on the web. This cannot be undone.';

  @override
  String get settingsArrangementDone => 'Arrangement reset';

  @override
  String settingsTenantManage(String tenant) {
    return 'Manage $tenant';
  }

  @override
  String get settingsTenantManageSubtitle =>
      'Projects, workflows, fields, people and the tenant’s own settings';

  @override
  String paletteSettingsItem(String name) {
    return 'Settings: $name';
  }

  @override
  String get savedFiltersEmpty => 'No saved filters';

  @override
  String get savedFiltersEmptyBody =>
      'Save a filter from the task list and it shows here, on every device.';

  @override
  String get savedFilterSharedBadge => 'Shared';

  @override
  String get savedFilterTheirs =>
      'Shared with you; only its owner and administrators can change it.';

  @override
  String savedFilterView(String view) {
    return 'View: $view';
  }

  @override
  String savedFilterDrag(String name) {
    return 'Drag to reorder $name';
  }

  @override
  String get savedFiltersOrderHelp =>
      'Drag your filters by the handle to set their order, or use Move up and Move down in a filter\'s menu. Shared filters follow, by name.';

  @override
  String filterSaveKeeps(String view) {
    return 'It keeps this filter, its sort and the $view view.';
  }

  @override
  String durationDays(int n) {
    return '$n d';
  }

  @override
  String durationHours(int n) {
    return '$n h';
  }

  @override
  String durationMinutes(int n) {
    return '$n min';
  }

  @override
  String durationSeconds(int n) {
    return '$n s';
  }

  @override
  String get errorBadInviteLink =>
      'That is not an invite link. It looks like https://your-server/invite/tix_inv_…';

  @override
  String get errorBadPairingLink =>
      'That is not a pairing link. Scan the QR code tix shows, or paste the link under it.';

  @override
  String get errorPairingVersion =>
      'This pairing link comes from a newer tix. Update the app and scan it again.';

  @override
  String get errorPairingRefused =>
      'The server refused this pairing code. It may have expired or been used already: make a new QR code and scan it again.';

  @override
  String get errorPairingUnsupported =>
      'This server\'s tix cannot pair devices yet. Update tix, or connect with a token or a password.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a little, then try again.';

  @override
  String get connectScanQr => 'Scan QR code';

  @override
  String get connectScanQrHelp =>
      'Connect without typing: scan the QR code tix shows for a person or a service account on the web, in the CLI, the TUI or over SSH.';

  @override
  String get pairTitle => 'Connect with a QR code';

  @override
  String get pairScanIntro => 'Point the camera at the QR code tix shows.';

  @override
  String get pairPasteLabel => 'Pairing link';

  @override
  String get pairPasteHint => 'tix://pair?v=1&server=…';

  @override
  String get pairPasteHelp =>
      'Copy the link shown under the QR code and paste it here.';

  @override
  String get pairPaste => 'Paste the pairing link';

  @override
  String get pairContinue => 'Continue';

  @override
  String get pairCameraDenied =>
      'tix may not use the camera. Allow it in the system settings, or paste the pairing link below.';

  @override
  String get pairCameraUnavailable =>
      'No camera could be opened. Paste the pairing link below.';

  @override
  String get pairConfirmTitle => 'Connect to this server?';

  @override
  String get pairConfirmBody =>
      'Only connect if you made this QR code yourself or trust whoever gave it to you. Nothing is sent until you press Connect.';

  @override
  String get pairServer => 'Server';

  @override
  String get pairTenant => 'Tenant';

  @override
  String get pairPlainHttp =>
      'This server uses plain http, so the connection is not encrypted.';

  @override
  String get pairConnect => 'Connect';

  @override
  String get methodInvite => 'Invite';

  @override
  String get inviteLinkLabel => 'Invite link';

  @override
  String get inviteLinkHint => 'https://tix.example.com/invite/tix_inv_…';

  @override
  String get inviteLinkHelp =>
      'Paste the link from your invite email, or share it to tix from another app. The server is added for you.';

  @override
  String get invitePaste => 'Paste the invite link';

  @override
  String get inviteCheck => 'Check invite';

  @override
  String inviteJoin(String tenant, String host) {
    return 'Join $tenant on $host';
  }

  @override
  String inviteJoinServer(String host) {
    return 'Join $host';
  }

  @override
  String inviteAs(String email) {
    return 'as $email';
  }

  @override
  String inviteExpires(String when) {
    return 'The link works until $when.';
  }

  @override
  String get inviteExistingAccount =>
      'This address already has a tix account. Enter its password to accept; nothing about the account changes.';

  @override
  String get inviteDisplayName => 'Your name';

  @override
  String get inviteNewPassword => 'New password';

  @override
  String get inviteNewPasswordHelp =>
      'At least 12 characters. It signs you in everywhere, not only here.';

  @override
  String get inviteExistingPasswordHelp =>
      'The password you already sign in to tix with.';

  @override
  String get inviteCodeHelp =>
      'A code from your authenticator app, which this account already uses.';

  @override
  String get inviteAccept => 'Accept invite';

  @override
  String get notifHideContent => 'Hide task content in notifications';

  @override
  String get notifHideContentHelp =>
      'Notifications only say “New in your inbox”, for this context.';

  @override
  String get notifPrivateTitle => 'New in your inbox';

  @override
  String get notifPrivateBody => 'Open tix to read it.';

  @override
  String get taskDetailLease => 'Claim length';

  @override
  String get taskDetailLeaseInfo =>
      'How long an agent\'s claim on this task lasts when it asks for no length, and the most any claim may last. The task, project, workflow and tenant can each set it; the nearest one wins.';

  @override
  String taskDetailLeaseValue(String length, String source) {
    return '$length, from $source';
  }

  @override
  String taskDetailLeaseMax(String length, String source) {
    return 'At most $length, from $source';
  }

  @override
  String get taskDetailLeaseClamped => 'Cut down to the ceiling.';

  @override
  String get leaseSourceClaim => 'the claim';

  @override
  String get leaseSourceTask => 'the task';

  @override
  String get leaseSourceProject => 'the project';

  @override
  String get leaseSourceWorkflow => 'the workflow';

  @override
  String get leaseSourceTenant => 'the tenant';

  @override
  String get leaseSourceDeployment => 'the server';

  @override
  String get leaseSourceBuiltin => 'tix\'s default';

  @override
  String get statusTitle => 'Server status';

  @override
  String get statusInstallation => 'Installation';

  @override
  String get statusVersion => 'Version';

  @override
  String get statusSchema => 'Schema';

  @override
  String get statusEngine => 'Database';

  @override
  String get statusAnswering => 'Answered by';

  @override
  String get statusObserved => 'Checked';

  @override
  String get statusServers => 'Server processes';

  @override
  String get statusServersInfo =>
      'Every tix process registered against this database. One that misses three heartbeats is shown as gone quiet.';

  @override
  String get statusNoServers =>
      'No process has registered. The one answering may run without the registry.';

  @override
  String get statusAttached => 'Heartbeating';

  @override
  String statusDetached(String when) {
    return 'Quiet since $when';
  }

  @override
  String statusUptime(String length) {
    return 'up $length';
  }

  @override
  String statusConnections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connections',
      one: '1 connection',
    );
    return '$_temp0';
  }

  @override
  String get statusWork => 'This tenant';

  @override
  String get statusProjects => 'Projects';

  @override
  String get statusTasks => 'Tasks';

  @override
  String get statusClaimed => 'Claimed now';

  @override
  String get statusUnswept => 'Expired claims not yet swept';

  @override
  String get statusWebhooksPending => 'Webhook deliveries waiting';

  @override
  String get statusWebhooksFailed => 'Webhook deliveries failed';

  @override
  String get statusSecondFactor => 'Second factor';

  @override
  String get statusKey => 'Sealing key set';

  @override
  String get statusRequireWeb => 'Required in the browser';

  @override
  String get statusRequireCli => 'Required on the command line and in apps';

  @override
  String get statusRequireSsh => 'Required over SSH';

  @override
  String get statusAdmins => 'Admins with one';

  @override
  String statusAdminsEnrolled(int enrolled, int total) {
    return '$enrolled of $total';
  }

  @override
  String get statusUnrecoverable =>
      'Some second factors cannot be read: the sealing key is missing. Those people must have theirs cleared and enrol again.';

  @override
  String get statusYes => 'Yes';

  @override
  String get statusNo => 'No';

  @override
  String get bundlesTitle => 'Bundles';

  @override
  String get bundleExportTitle => 'Export a bundle';

  @override
  String get bundleExportSubtitle =>
      'Reusable setup as one file, for another tenant or server';

  @override
  String get bundleExportInfo =>
      'A bundle carries workflows, custom field definitions, tags, projects as templates and webhook endpoints, never their tasks. Webhook secrets never travel in one.';

  @override
  String get bundleKindWorkflow => 'Workflows';

  @override
  String get bundleKindField => 'Custom fields';

  @override
  String get bundleKindTag => 'Tags';

  @override
  String get bundleKindProject => 'Project templates';

  @override
  String get bundleKindWebhook => 'Webhooks';

  @override
  String get bundleKindsAll => 'Nothing picked: the bundle carries every kind.';

  @override
  String get bundleKindsSome => 'Only the kinds picked go in.';

  @override
  String get bundleName => 'Name';

  @override
  String get bundleNameHelp =>
      'Labels the bundle for whoever receives it. Optional.';

  @override
  String get bundleExport => 'Export bundle';

  @override
  String bundleExported(String name) {
    return 'Exported $name';
  }

  @override
  String get bundleImportTitle => 'Import a bundle';

  @override
  String get bundleImportSubtitle =>
      'Previewed first, then applied all at once';

  @override
  String get bundleImportInfo =>
      'A bundle applies atomically: everything in it lands, or nothing does. The preview writes nothing.';

  @override
  String get bundlePick => 'Choose a bundle file';

  @override
  String get bundleCollision => 'When a key is already taken';

  @override
  String get bundleCollisionAsk => 'Stop and say';

  @override
  String get bundleCollisionSkip => 'Keep mine';

  @override
  String get bundleCollisionRename => 'Import under a new key';

  @override
  String get bundleCollisionReplace => 'Replace mine';

  @override
  String get bundleProject => 'Project for custom fields';

  @override
  String get bundleProjectHelp =>
      'The project key that field definitions land in. Needed only when the bundle carries them.';

  @override
  String get bundlePreview => 'Preview';

  @override
  String get bundleImport => 'Import bundle';

  @override
  String get bundleReplaceBody =>
      'Components with the same key are overwritten with the bundle\'s. This cannot be undone.';

  @override
  String get bundleImported => 'Bundle imported.';

  @override
  String get bundlePlan => 'What the import would do';

  @override
  String get bundleDone => 'What the import did';

  @override
  String get bundleEmpty => 'The bundle carries nothing.';

  @override
  String get bundleActionCreate => 'New';

  @override
  String get bundleActionReplace => 'Replaced';

  @override
  String get bundleActionRename => 'Renamed';

  @override
  String get bundleActionSkip => 'Skipped';

  @override
  String get snapshotTitle => 'Import a snapshot';

  @override
  String get snapshotFileTitle => 'Snapshot file';

  @override
  String get snapshotFileSubtitle =>
      'A file written by an export of a whole tenant';

  @override
  String get snapshotInfo =>
      'A snapshot carries projects, workflows, fields, tasks and comments. Check what it would change with a dry run before importing.';

  @override
  String get snapshotPick => 'Choose a snapshot file';

  @override
  String get snapshotMerge => 'Merge';

  @override
  String get snapshotReplace => 'Replace';

  @override
  String get snapshotMergeHelp =>
      'Adds what is new and updates what changed. Nothing is removed.';

  @override
  String get snapshotReplaceHelp =>
      'Also removes the tasks and fields of each imported project that the snapshot does not carry.';

  @override
  String get snapshotDryRun => 'Dry run';

  @override
  String get snapshotImport => 'Import snapshot';

  @override
  String get snapshotMergeBody =>
      'The snapshot\'s records are added to this tenant and update the ones it already has.';

  @override
  String get snapshotReplaceBody =>
      'Tasks and fields of the imported projects that the snapshot does not carry are deleted. This cannot be undone.';

  @override
  String get snapshotImported => 'Snapshot imported.';

  @override
  String get snapshotPlan => 'What the import would do';

  @override
  String get snapshotDone => 'What the import did';

  @override
  String get snapshotCreated => 'Created';

  @override
  String get snapshotUpdated => 'Updated';

  @override
  String get snapshotDeleted => 'Deleted';

  @override
  String get snapshotSkipped => 'Left alone';

  @override
  String manageInheritedValue(String value) {
    return 'Inherited: $value';
  }

  @override
  String manageDurationSaved(String value) {
    return 'Saved as $value. Empty inherits.';
  }

  @override
  String get projectsShowArchived => 'Show archived';

  @override
  String get projectStar => 'Star project';

  @override
  String get projectUnstar => 'Remove star';

  @override
  String projectStarred(String name) {
    return '$name starred';
  }

  @override
  String projectUnstarred(String name) {
    return 'Star removed from $name';
  }

  @override
  String get projectsStarredHeading => 'Starred';

  @override
  String get projectsRestHeading => 'Other projects';

  @override
  String syncOpStarProject(String key) {
    return '$key: star project';
  }

  @override
  String syncOpUnstarProject(String key) {
    return '$key: remove project star';
  }

  @override
  String get manageBundlesSubtitle =>
      'Workflows, fields, tags and webhooks as one file';

  @override
  String get manageSnapshotSubtitle => 'Bring a whole tenant\'s export in';

  @override
  String get manageStatusSubtitle =>
      'Version, server processes and the tenant\'s work';

  @override
  String get rotateToken => 'Rotate token';

  @override
  String rotateTokenBody(String name) {
    return '$name gets a new token with the same name, scopes and lifetime, and the app keeps only the new one. Anything else using the old token stops working in a minute.';
  }

  @override
  String get tokenRotated => 'Token rotated. The old one stops in a minute.';

  @override
  String get offlineTitle => 'Offline';

  @override
  String get offlineSubtitle => 'What stays available without a connection';

  @override
  String get offlineLocal =>
      'This instance is a database on this device, so it is always available. Offline mode applies to remote instances only.';

  @override
  String get offlineAvailableTitle => 'Available offline';

  @override
  String get offlineAvailableSubtitle =>
      'Kept on this device for the active instance and tenant, with each task\'s comments and subtasks.';

  @override
  String get offlineStorageTitle => 'Storage';

  @override
  String get offlineStorageSubtitle =>
      'Saved copies of this context, changes waiting to be sent included.';

  @override
  String get offlineStorageCounting => 'Counting…';

  @override
  String get offlineStorageUnknown => 'Size unknown';

  @override
  String get offlineClear => 'Clear saved copies';

  @override
  String get offlineClearTitle => 'Clear saved copies?';

  @override
  String get offlineClearBody =>
      'Screens load from the server again, and nothing is available offline until the next sync. Changes waiting to be sent are kept.';

  @override
  String get offlineSyncTitle => 'Sync';

  @override
  String get offlineSyncSubtitle =>
      'Runs when this context opens and every 30 minutes. On a phone it waits for Wi-Fi and enough battery; Sync now always runs.';

  @override
  String get offlineSyncNow => 'Sync now';

  @override
  String get offlineNeverSynced => 'Not synced yet';

  @override
  String offlineStorageUsed(String size) {
    return '$size used';
  }

  @override
  String offlineLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String offlineSavedCopy(String time) {
    return 'Offline, showing saved copy from $time';
  }

  @override
  String get errorSecretStorage =>
      'This device’s secure storage is locked or refused the write, so nothing was changed. Unlock it and try again.';

  @override
  String get tokenUnsavedTitle => 'Token rotated but not saved';

  @override
  String get tokenUnsavedHeading => 'Copy this token now';

  @override
  String get tokenUnsavedNote =>
      'Secure storage on this device refused the new token. It is shown only this once, and the old token stops working in a minute. The app uses the new one until it closes; after that, reconnect with it.';

  @override
  String get tokenUnsavedDone => 'I have copied it';

  @override
  String get syncMarkUnsynced => 'Unsynced';

  @override
  String get syncMarkDraft => 'Draft';

  @override
  String get syncMarkCheck => 'Check';

  @override
  String get syncMarkConflict => 'Conflict';

  @override
  String get syncMarkFailed => 'Refused';

  @override
  String get syncConflictsTitle => 'Conflicts';

  @override
  String get syncConflictsSubtitle =>
      'Changes made offline and how they synced';

  @override
  String get syncSendNow => 'Send now';

  @override
  String get syncEmptyTitle => 'Everything is synced';

  @override
  String get syncConflictsEmptyBody =>
      'Changes you make while offline wait here until the server is back.';

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflicts',
      one: '1 conflict',
    );
    return '$_temp0';
  }

  @override
  String get syncConflictsHelp =>
      'Someone changed the same thing on the server while you were offline.';

  @override
  String get syncKeepAllMine => 'Keep all mine';

  @override
  String get syncKeepAllTheirs => 'Keep all theirs';

  @override
  String syncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting',
      one: '1 change waiting',
    );
    return '$_temp0';
  }

  @override
  String get syncHistory => 'History';

  @override
  String get syncHistoryHelp =>
      'Settled conflicts. Reverse one to send the side that was not kept.';

  @override
  String get syncFieldTitle => 'Title';

  @override
  String get syncFieldBody => 'Description';

  @override
  String get syncFieldPriority => 'Priority';

  @override
  String get syncFieldAssignee => 'Assignee';

  @override
  String get syncFieldDue => 'Due';

  @override
  String get syncFieldTags => 'Tags';

  @override
  String get syncFieldStatus => 'Status';

  @override
  String get syncFieldRecurrence => 'Repeat';

  @override
  String get syncFieldParent => 'Parent';

  @override
  String get syncValueEmpty => '(empty)';

  @override
  String get syncMine => 'Mine';

  @override
  String get syncTheirs => 'Theirs';

  @override
  String get syncKeepMine => 'Keep mine';

  @override
  String get syncKeepTheirs => 'Keep theirs';

  @override
  String get syncEditChange => 'Edit';

  @override
  String get syncEditChangeTitle => 'Edit before sending';

  @override
  String get syncEditSend => 'Send';

  @override
  String syncTheirsWas(String value) {
    return 'On the server: $value';
  }

  @override
  String get syncDeletedBody =>
      'This task was deleted on the server after you changed it.';

  @override
  String get syncRestoreApply => 'Restore and apply';

  @override
  String get syncDiscardMine => 'Discard mine';

  @override
  String get syncDiscardMineTitle => 'Discard your changes?';

  @override
  String get syncDiscardMineBody =>
      'Everything you changed on this task while offline is dropped. The task stays deleted.';

  @override
  String syncMoveRefused(String status, String reason) {
    return 'Moving to $status was refused: $reason';
  }

  @override
  String get syncMoveElsewhere => 'Move elsewhere';

  @override
  String syncOpUpdate(String ref, String fields) {
    return '$ref: $fields';
  }

  @override
  String syncOpCheck(String ref) {
    return '$ref: checklist item';
  }

  @override
  String syncOpMove(String ref, String status) {
    return '$ref: move to $status';
  }

  @override
  String syncOpStar(String ref) {
    return '$ref: star';
  }

  @override
  String syncOpUnstar(String ref) {
    return '$ref: remove star';
  }

  @override
  String syncOpSnooze(String ref) {
    return '$ref: snooze';
  }

  @override
  String syncOpCreate(String title) {
    return 'New task: $title';
  }

  @override
  String syncOpComment(String ref) {
    return '$ref: comment';
  }

  @override
  String syncOpTagAdd(String ref, String tag) {
    return '$ref: add #$tag';
  }

  @override
  String syncOpTagRemove(String ref, String tag) {
    return '$ref: remove #$tag';
  }

  @override
  String syncOpDependency(String ref, String other) {
    return '$ref: waiting on $other';
  }

  @override
  String syncOpArtifact(String ref) {
    return '$ref: attachment';
  }

  @override
  String syncOpRestore(String ref) {
    return '$ref: restore';
  }

  @override
  String get syncDiscardTitle => 'Discard this change?';

  @override
  String get syncDiscard => 'Discard';

  @override
  String syncRefused(String reason) {
    return 'The server refused it: $reason';
  }

  @override
  String get syncCheckBody =>
      'The answer was lost, so this task may already exist. Look at the project, then send it or drop it.';

  @override
  String get syncSendAnyway => 'Send anyway';

  @override
  String get syncAlreadyThere => 'It\'s already there';

  @override
  String get syncRetry => 'Try again';

  @override
  String get syncKeptMine => 'Kept mine';

  @override
  String get syncKeptTheirs => 'Kept theirs';

  @override
  String get syncKeptEdited => 'Sent an edit';

  @override
  String get syncKeptRestored => 'Restored and applied';

  @override
  String get syncKeptDiscarded => 'Discarded mine';

  @override
  String syncByPolicy(String what) {
    return '$what, by your setting';
  }

  @override
  String get syncReverse => 'Reverse';

  @override
  String syncBannerWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes wait to sync.',
      one: '1 change waits to sync.',
    );
    return '$_temp0';
  }

  @override
  String get syncBannerConflict => 'Your offline changes need a decision.';

  @override
  String get syncBannerDraft =>
      'Created offline. It gets its reference when it syncs.';

  @override
  String get syncResolve => 'Resolve';

  @override
  String syncBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflicts to resolve',
      one: '1 conflict to resolve',
    );
    return '$_temp0';
  }

  @override
  String get syncPolicyLabel => 'When a change conflicts';

  @override
  String get syncPolicyHelp =>
      'For changes made offline that someone else also changed. Every conflict is kept under Conflicts, where it can be reversed.';

  @override
  String get syncPolicyAsk => 'Ask';

  @override
  String get syncPolicyMine => 'Keep mine';

  @override
  String get syncPolicyTheirs => 'Keep theirs';

  @override
  String get syncOpenConflicts => 'Conflicts and unsynced changes';

  @override
  String get syncDiscardAll => 'Discard all unsynced changes';

  @override
  String get syncDiscardAllTitle => 'Discard every unsynced change?';

  @override
  String syncDiscardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes made offline are dropped and never sent. Drafts disappear.',
      one: '1 change made offline is dropped and never sent. Drafts disappear.',
    );
    return '$_temp0';
  }

  @override
  String syncUnsentLost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes made offline have not been sent yet and will be lost.',
      one: '1 change made offline has not been sent yet and will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get syncStateUnreadable =>
      'The changes waiting on this device could not be read. They are kept untouched and are not sent.';

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get settingsAdbControl => 'Allow control over ADB';

  @override
  String get settingsAdbControlHelp =>
      'Lets a computer connected with USB debugging switch context, add tasks and change settings in tix. Reading the app\'s state and opening tix:// links work without it.';

  @override
  String get linkNotRecognised => 'Link not recognised';

  @override
  String get linkPickContextTitle => 'Open this link in which context?';

  @override
  String get linkPickContextBody =>
      'The link fits more than one of your contexts.';

  @override
  String get notifActionDone => 'Done';

  @override
  String get notifActionSnooze => 'Snooze';

  @override
  String get notifActionReply => 'Reply';

  @override
  String get notifReplyLabel => 'Write a comment';

  @override
  String get notifActionFailedDone => 'Couldn\'t mark it done';

  @override
  String get notifActionFailedSnooze => 'Couldn\'t snooze it';

  @override
  String get notifActionFailedReply => 'Couldn\'t send your reply';

  @override
  String get notifActionFailedBody => 'Open tix to try again.';

  @override
  String get pinToHome => 'Add to home screen';

  @override
  String get pinFailed => 'Couldn\'t add it to the home screen';

  @override
  String get trayOpen => 'Open tix';

  @override
  String trayInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inbox ($count unread)',
      one: 'Inbox (1 unread)',
      zero: 'Inbox',
    );
    return '$_temp0';
  }

  @override
  String get trayQuit => 'Quit tix';

  @override
  String get trayStatusSignedOut => 'tix · not signed in';

  @override
  String trayStatusHeadline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tix · $count instances connected',
      one: 'tix · 1 instance connected',
    );
    return '$_temp0';
  }

  @override
  String trayStatusInstance(String name, String place, String state) {
    return '$name ($place): $state';
  }

  @override
  String trayStatusInstanceQuiet(String name, String place) {
    return '$name ($place)';
  }

  @override
  String get trayStatusLocal => 'local';

  @override
  String get trayStatusLive => 'live';

  @override
  String get trayStatusConnecting => 'connecting';

  @override
  String get trayStatusSyncing => 'syncing';

  @override
  String get trayStatusOffline => 'offline';

  @override
  String trayStatusSynced(String ago) {
    return 'synced $ago';
  }

  @override
  String trayStatusQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes queued',
      one: '1 change queued',
    );
    return '$_temp0';
  }

  @override
  String trayStatusMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more',
      one: '+1 more',
    );
    return '$_temp0';
  }

  @override
  String trayStatusUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread in inbox',
      one: '1 unread in inbox',
    );
    return '$_temp0';
  }

  @override
  String get settingsDesktop => 'Desktop';

  @override
  String get settingsDesktopHelp =>
      'How tix behaves on this computer: the tray icon, starting at login and a shortcut that works in any app.';

  @override
  String get settingsCloseToTray => 'Keep running in the tray';

  @override
  String get settingsCloseToTrayHelp =>
      'Closing the window hides it, and sync and notifications carry on. Quit from the tray icon\'s menu.';

  @override
  String get settingsCloseToTrayNone =>
      'This desktop shows no tray icons, so closing the window quits tix.';

  @override
  String get settingsAutostart => 'Start at login';

  @override
  String get settingsAutostartHelp =>
      'tix starts when you sign in to this computer.';

  @override
  String get settingsAutostartFailed => 'Could not change start at login';

  @override
  String get settingsHotkey => 'Quick add from any app';

  @override
  String settingsHotkeyHelp(String keys) {
    return '$keys opens quick add, even while tix is in the background.';
  }

  @override
  String settingsHotkeyTaken(String keys) {
    return '$keys is taken by another app';
  }

  @override
  String get goWatch => 'Go to Activity';

  @override
  String get watchTitle => 'Live events';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get goStats => 'Go to Statistics';

  @override
  String get statsIntro =>
      'Throughput, lead time and who moved the work, over a window that ends now.';

  @override
  String get statsInfo =>
      'Completed counts tasks that reached a terminal state in the window, cancelled ones included; created counts tasks made in it. Lead time runs from a task\'s creation to its terminal state; slowest is the longest of those. The window always ends now.';

  @override
  String get statsWindow => 'Window';

  @override
  String statsDays(int days) {
    return '$days days';
  }

  @override
  String get statsProject => 'Project';

  @override
  String get statsEveryProject => 'Every project';

  @override
  String get statsShortProjects =>
      'This picker does not list every project in this tenant, so a project missing from it cannot be chosen here. The figures below are unaffected.';

  @override
  String get statsCompleted => 'completed';

  @override
  String get statsCreated => 'created';

  @override
  String get statsMedianLead => 'median lead time';

  @override
  String get statsSlowest => 'slowest';

  @override
  String get statsPerDay => 'Completed per day';

  @override
  String get statsPerDayInfo =>
      'Tasks that reached a terminal state, by the UTC day it happened. A task reopened since then is not counted, and only its latest completion is.';

  @override
  String get statsPerDayLabel => 'Tasks completed per day';

  @override
  String statsDayCompleted(String day, int count) {
    return '$day: $count completed';
  }

  @override
  String get statsNoneCompleted => 'Nothing was completed in this window.';

  @override
  String get statsWhere => 'Where the work is';

  @override
  String get statsWhereInfo =>
      'How many tasks sit in each state category right now, whatever the window. Done and cancelled are kept apart, so abandoned work never reads as finished work.';

  @override
  String get statsSpread => 'How the tasks are spread across states';

  @override
  String get statsNoTasks => 'No tasks yet.';

  @override
  String get statsActive => 'Most active';

  @override
  String get statsActiveInfo =>
      'People and agents ranked by how many tasks they moved to a terminal state, read from the audit log. It is not a measure of effort. A move older than the audit retention window counts for nobody.';

  @override
  String statsCounting(String measure) {
    return 'Counting $measure.';
  }

  @override
  String get statsMeasureMoved => 'tasks moved to a terminal state';

  @override
  String get statsNobody =>
      'Nobody moved a task to a terminal state in this window.';

  @override
  String get statsWaiting => 'Waiting longest';

  @override
  String get statsWaitingInfo =>
      'The oldest tasks that have not reached a terminal state, whatever the window. Age counts from when the task was created.';

  @override
  String get statsNothingWaiting =>
      'Nothing is waiting: every task has reached a terminal state.';

  @override
  String statsAge(String age) {
    return 'age $age';
  }

  @override
  String get watchSubtitle =>
      'The tenant\'s events as they happen, newest first.';

  @override
  String get watchPause => 'Pause';

  @override
  String get watchResume => 'Resume';

  @override
  String get watchClear => 'Clear the list';

  @override
  String get watchPaused => 'Paused.';

  @override
  String watchPausedNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paused, $count new events.',
      one: 'Paused, 1 new event.',
    );
    return '$_temp0';
  }

  @override
  String watchFilterSince(int seq) {
    return 'after #$seq';
  }

  @override
  String get watchKeyReplay => 'Replay';

  @override
  String get watchReplayNow => 'Follow from now';

  @override
  String get watchAddSearch => 'Search people, projects, event types';

  @override
  String get watchAddHelp =>
      'Projects and types go to the server; people are matched on this device. Type a pattern such as task.* or a handle such as @pax to add it.';

  @override
  String get watchAsTyped => 'as typed';

  @override
  String get watchReplay => 'Replay from sequence number';

  @override
  String get watchReplayHelp =>
      'Shows the events after this number again, then follows live. Empty starts from now.';

  @override
  String get watchDetails => 'Details';

  @override
  String get watchOpen => 'Open';

  @override
  String get watchSeq => 'Sequence';

  @override
  String get watchType => 'Type';

  @override
  String get watchProject => 'Project';

  @override
  String get watchEventId => 'Event id';

  @override
  String get watchPayload => 'Payload';

  @override
  String get watchEmpty => 'Waiting for events';

  @override
  String get watchEmptyBody =>
      'Changes in this tenant show up here as they happen. Earlier ones are not shown unless you replay from a sequence number.';

  @override
  String get watchNoMatch => 'Nothing matches yet';

  @override
  String get watchNoMatchBody => 'Events arrive, but none match these filters.';

  @override
  String get watchConnecting => 'Connecting to the event stream';

  @override
  String get watchOffline => 'Offline';

  @override
  String get watchOfflineBody =>
      'The server cannot be reached. Live events carry on from where they stopped once it can.';

  @override
  String get watchNoContext => 'No context is active';

  @override
  String get watchRefused => 'This connection cannot follow events';

  @override
  String get watchRefusedBody =>
      'Following events needs the event:subscribe scope. Use a token that has it, or ask an administrator for it.';

  @override
  String get watchFilterRefused => 'The server refused this filter';

  @override
  String get watchUnsupported =>
      'This server cannot stream events to the app right now, so Live events stays empty. It picks up again once live updates work.';

  @override
  String watchExpired(int seq) {
    return 'Events after #$seq are no longer kept on the server. Showing new events from now.';
  }

  @override
  String get watchMissed =>
      'The connection came back without a cursor, so some events may be missing.';

  @override
  String get watchDismiss => 'Dismiss';

  @override
  String watchKeeping(int count) {
    return 'Keeping the latest $count events; older ones are dropped.';
  }

  @override
  String watchFor(String holder) {
    return 'for $holder';
  }

  @override
  String watchLease(String duration) {
    return 'lease $duration';
  }

  @override
  String watchHeldBy(String holder) {
    return 'held by $holder';
  }

  @override
  String watchRevertedTo(String status) {
    return 'reverted to $status';
  }

  @override
  String watchChanged(String fields) {
    return 'changed $fields';
  }

  @override
  String get watchRestored => 'restored';

  @override
  String get watchCommentDeleted => 'comment deleted';

  @override
  String get watchLeaseRenewed => 'lease renewed';

  @override
  String watchTagRemoved(String tag) {
    return 'tag removed: $tag';
  }

  @override
  String watchDependencyRemoved(String ref) {
    return 'dependency removed: $ref';
  }

  @override
  String watchSyncedFrom(String system) {
    return 'synced from $system';
  }

  @override
  String get settingsUpdates => 'Updates';

  @override
  String get settingsUpdatesHelp =>
      'tix looks for new releases on GitHub. Updates are checked before they are installed: the download has to match the checksums the release signed.';

  @override
  String get settingsUpdateCheck => 'Check for updates';

  @override
  String get settingsUpdateCheckHelp =>
      'When tix starts and every few hours, with a notification when a new version is out.';

  @override
  String get settingsUpdateAuto => 'Install updates automatically';

  @override
  String get settingsUpdateAutoHelp =>
      'A downloaded update is installed when you quit tix.';

  @override
  String get updateCheckNow => 'Check now';

  @override
  String get updateIdle => 'Not checked yet.';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String updateCurrent(String version) {
    return 'tix $version is the latest version.';
  }

  @override
  String updateAvailable(String version) {
    return 'Update available: tix $version';
  }

  @override
  String get updateAvailableHelp => 'Download it from the release page.';

  @override
  String updateDownloading(String version, int percent) {
    return 'Downloading tix $version… $percent%';
  }

  @override
  String updateReady(String version) {
    return 'tix $version is ready to install.';
  }

  @override
  String get updateReadyAuto =>
      'It installs when you quit tix, or now with a restart.';

  @override
  String get updateRestart => 'Restart to update';

  @override
  String get updateDownload => 'Download';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateFailedNetwork =>
      'Couldn\'t reach GitHub to check for updates.';

  @override
  String updateFailedRateLimited(String time) {
    return 'GitHub is limiting update checks from this network. The app will try again after $time.';
  }

  @override
  String updateFailedHttp(int status) {
    return 'GitHub answered the update check with an error (HTTP $status). Try again later.';
  }

  @override
  String get updateFailedVerify =>
      'The update couldn\'t be verified, so it wasn\'t installed.';

  @override
  String get updateFailedInstall => 'The update couldn\'t be installed.';

  @override
  String get updateNoAsset =>
      'There is no download for this system in the release.';

  @override
  String trayUpdateAvailable(String version) {
    return 'Update available ($version)';
  }

  @override
  String get settingsUpdatesStoreHelp =>
      'tix asks the App Store whether a newer version is out. The App Store installs it.';

  @override
  String get updateStoreHelp => 'Update it from the App Store.';

  @override
  String get updateOpenStore => 'Open the App Store';

  @override
  String get updateFailedStore =>
      'Couldn\'t reach the App Store to check for updates.';

  @override
  String updateNoteTitle(String version) {
    return 'tix $version is available';
  }

  @override
  String get updateNoteBody => 'Tap to see the update and download it.';

  @override
  String get updateNoteStoreBody => 'Tap to update from the App Store.';

  @override
  String updateNoteReadyTitle(String version) {
    return 'tix $version is ready to install';
  }

  @override
  String get updateNoteReadyBody =>
      'Tap to update: tix restarts into the new version.';

  @override
  String get updateNoteReadyAutoBody =>
      'It installs when you quit tix. Tap to update now.';

  @override
  String trayRestartToUpdate(String version) {
    return 'Restart to update ($version)';
  }

  @override
  String get trayWatch => 'Activity';

  @override
  String watchVia(String channel) {
    return 'via $channel';
  }

  @override
  String watchViaNamed(String channel, String name) {
    return 'via $channel ($name)';
  }

  @override
  String viaToken(String name) {
    return 'via token $name';
  }

  @override
  String viaChannelToken(String channel, String name) {
    return 'via $channel (token $name)';
  }

  @override
  String get watchChannelWeb => 'web';

  @override
  String get watchChannelApi => 'API';

  @override
  String get watchChannelCli => 'CLI';

  @override
  String get watchChannelSsh => 'SSH';

  @override
  String get watchChannelMcp => 'MCP';

  @override
  String get watchChannelSync => 'sync';

  @override
  String get watchChannelImport => 'import';

  @override
  String get watchChannelSystem => 'system';

  @override
  String get watchChannelUnknown => 'an unknown channel';

  @override
  String get watchFieldTitle => 'title';

  @override
  String get watchFieldBody => 'description';

  @override
  String get watchFieldPriority => 'priority';

  @override
  String get watchFieldAssignee => 'assignee';

  @override
  String get watchFieldTags => 'tags';

  @override
  String get watchFieldDue => 'due date';

  @override
  String get watchFieldRecurrence => 'repeat rule';

  @override
  String get watchFieldCustom => 'custom fields';

  @override
  String get watchFieldParent => 'parent';

  @override
  String get watchCommentEdited => 'edited';

  @override
  String watchCommentBy(String author, String text) {
    return '$author: $text';
  }

  @override
  String get boardPriorityTo => 'Priority…';

  @override
  String get boardDueTo => 'Due date…';

  @override
  String get boardTagAdd => 'Add tag…';

  @override
  String boardPrioritySet(String ref) {
    return '$ref priority changed';
  }

  @override
  String boardDueSet(String ref) {
    return '$ref due date set';
  }

  @override
  String boardDueCleared(String ref) {
    return '$ref due date cleared';
  }

  @override
  String boardTagged(String ref, String tag) {
    return '$ref tagged $tag';
  }

  @override
  String get sidebarCollapse => 'Collapse sidebar';

  @override
  String get sidebarExpand => 'Expand sidebar';

  @override
  String get sidebarResize => 'Resize sidebar';

  @override
  String get paneCollapsed => 'Collapsed';

  @override
  String get paneResizeHint =>
      'Drag, or use the arrow keys. Enter or a double click resets the width.';

  @override
  String get taskPanelClose => 'Close task';

  @override
  String get taskPanelResize => 'Resize task panel';

  @override
  String get keysNextRow => 'Next row';

  @override
  String get keysPreviousRow => 'Previous row';

  @override
  String get keysFirstRow => 'First row';

  @override
  String get keysLastRow => 'Last row';

  @override
  String get keysPageDown => 'Page down';

  @override
  String get keysPageUp => 'Page up';

  @override
  String get keysOpenRow => 'Open the focused row';

  @override
  String get keysBack => 'Go back';

  @override
  String get keysLeaveField => 'Leave the text field';

  @override
  String get keysFirstTask => 'First task';

  @override
  String get keysLastTask => 'Last task';

  @override
  String get settingsKeyboard => 'Keyboard';

  @override
  String get settingsKeyboardHelp =>
      'For a hardware keyboard, on any device. Keys typed into a text field always stay in the field.';

  @override
  String get settingsShortcutsHelp =>
      'Off turns every shortcut off, Ctrl K for the palette included. Tab, Enter and Esc keep working.';

  @override
  String get settingsKeymap => 'Key preset';

  @override
  String get keymapDefault => 'Default';

  @override
  String get keymapVim => 'Vim';

  @override
  String get keymapEmacs => 'Emacs';

  @override
  String get keymapOff => 'Off';

  @override
  String get keymapDefaultHelp =>
      'The key table tix web shares: j and k move, g i opens Inbox, d marks done, Ctrl 1 to 7 switch destinations.';

  @override
  String get keymapVimHelp =>
      'Vim reflexes: gg and G jump, o adds, i renames, dd deletes after asking, h goes back.';

  @override
  String get keymapEmacsHelp =>
      'Emacs reflexes outside text fields: C-n and C-p move, C-s filters, C-g cancels, M-x opens the palette.';

  @override
  String get keymapOffHelp =>
      'No single key runs anything. Chords held with Ctrl, Alt or ⌘ still work.';

  @override
  String get settingsKeyBindings => 'Active bindings';

  @override
  String get settingsKeyBindingsOff => 'Keyboard shortcuts are off.';

  @override
  String get keyGroupNavigate => 'Navigate';

  @override
  String get keyGroupLists => 'Lists';

  @override
  String get keyGroupTask => 'Task';

  @override
  String get keyGroupGeneral => 'General';

  @override
  String get keyHelpPalette => 'Open the command palette';

  @override
  String get keyHelpHelp => 'Show this help';

  @override
  String get keyHelpGoInbox => 'Go to Inbox';

  @override
  String get keyHelpGoMyWork => 'Go to My work';

  @override
  String get keyHelpGoTasks => 'Go to Tasks';

  @override
  String get keyHelpGoProjects => 'Go to Projects';

  @override
  String get keyHelpGoActivity => 'Go to Activity';

  @override
  String get keyHelpGoManage => 'Go to Manage';

  @override
  String get keyHelpGoSettings => 'Go to Settings';

  @override
  String get keyHelpNext => 'Move selection down';

  @override
  String get keyHelpPrevious => 'Move selection up';

  @override
  String get keyHelpFirst => 'Jump to the first task';

  @override
  String get keyHelpLast => 'Jump to the last task';

  @override
  String get keyHelpPageDown => 'Page down';

  @override
  String get keyHelpPageUp => 'Page up';

  @override
  String get keyHelpOpen => 'Open the selected task';

  @override
  String get keyHelpBack => 'Go back';

  @override
  String get keyHelpSelect => 'Select or unselect the focused task';

  @override
  String get keyHelpExtendDown => 'Extend the selection down';

  @override
  String get keyHelpExtendUp => 'Extend the selection up';

  @override
  String get keyHelpSelectAll => 'Select every task in the list';

  @override
  String get keyHelpClear => 'Clear the selection';

  @override
  String get keyHelpFilter => 'Focus the filter field';

  @override
  String get keyHelpRefresh => 'Refresh';

  @override
  String get keyHelpView => 'Switch view';

  @override
  String get keyHelpNew => 'New task';

  @override
  String get keyHelpDone => 'Mark done';

  @override
  String get keyHelpRename => 'Edit the title';

  @override
  String get keyHelpDescribe => 'Edit the description';

  @override
  String get keyHelpMove => 'Move to another status';

  @override
  String get keyHelpComment => 'Comment';

  @override
  String get keyHelpTag => 'Add a tag';

  @override
  String get keyHelpStar => 'Star or unstar';

  @override
  String get keyHelpPriority => 'Set the priority';

  @override
  String get keyHelpAssign => 'Assign';

  @override
  String get keyHelpDue => 'Set the due date';

  @override
  String get keyHelpSnooze => 'Snooze or unsnooze';

  @override
  String get keyHelpCopyRef => 'Copy the reference';

  @override
  String get keyHelpDelete => 'Delete';

  @override
  String get taskHandoff => 'Hand to an agent';

  @override
  String get taskHandoffNote =>
      'The agent needs tix connected first: the tix CLI or the tix MCP tools, with a token of its own. Nothing here carries a token. Setting it up: docs/agents.md';

  @override
  String get taskHandoffPrompt => 'Prompt';

  @override
  String get taskHandoffClient => 'Start it from your client';

  @override
  String get taskHandoffRunHere =>
      'Run this in the repository the work is in. It is quoted for sh, bash and zsh.';

  @override
  String taskHandoffPasteInto(String client) {
    return '$client has no command that starts it with a prompt. Paste this into its chat; it uses the tix MCP tools:';
  }

  @override
  String get taskHandoffMcp => 'With the tix MCP tools';

  @override
  String get taskHandoffKeywords => 'agent ai claude codex prompt mcp delegate';

  @override
  String get taskShare => 'Share';

  @override
  String taskShareTitle(String ref) {
    return 'Share $ref';
  }

  @override
  String get taskShareNative => 'Share…';

  @override
  String get taskShareCopyLink => 'Copy link';

  @override
  String get taskShareCopyMarkdown => 'Copy as Markdown';

  @override
  String get taskShareCopyText => 'Copy key and title';

  @override
  String get taskShareLinkCopied => 'Link copied';

  @override
  String get taskShareMarkdownCopied => 'Markdown link copied';

  @override
  String get taskShareTextCopied => 'Key and title copied';

  @override
  String get taskShareKeywords => 'share link url copy markdown';

  @override
  String get taskDetailHistoryRaw => 'Raw';

  @override
  String get taskDetailHistoryRawTitle => 'Raw entry';

  @override
  String get taskDetailHistoryCopyAll => 'Copy all as JSON';

  @override
  String get taskDetailHistoryCopyTip => 'Copy this entry as JSON';

  @override
  String get taskDetailReactionAdd => 'Add reaction';

  @override
  String get taskDetailReactionPick => 'React';

  @override
  String taskDetailReactionLabel(String emoji, String count) {
    return '$emoji reaction, $count';
  }

  @override
  String taskDetailReactionWho(String emoji) {
    return 'Reacted with $emoji';
  }

  @override
  String taskDetailReactionLabelMine(String emoji, String count) {
    return '$emoji reaction, $count, you reacted';
  }

  @override
  String get taskDetailReactionUnsupported =>
      'This server does not support reactions.';

  @override
  String get taskDetailReactionOther => 'Any emoji';

  @override
  String get taskDetailReactionOtherHelp => 'Type or paste one emoji.';

  @override
  String get taskDetailReactionOneEmoji => 'Enter a single emoji.';

  @override
  String get rowHeld => 'held';

  @override
  String rowHeldBy(String holder) {
    return 'held · $holder';
  }

  @override
  String rowHeldTip(String holder) {
    return 'Held by $holder';
  }

  @override
  String rowHeldUntil(String holder, String time) {
    return 'Held by $holder until $time';
  }

  @override
  String get rowClaimSomeone => 'someone';

  @override
  String get rowClaimExpired => 'claim expired';

  @override
  String rowAgo(String span) {
    return '$span ago';
  }

  @override
  String rowClaims(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count claims',
      one: '1 claim',
    );
    return '$_temp0';
  }

  @override
  String rowClaimExpiredTip(String holder, String span, String time) {
    return '$holder let the claim run out $span ago, at $time; the task is claimable again';
  }

  @override
  String rowRepeats(String rule) {
    return 'Repeats $rule';
  }

  @override
  String rowChecklist(int done, int total) {
    return '$done of $total checklist items done';
  }

  @override
  String rowWaitingOn(String ref) {
    return 'waiting on $ref';
  }

  @override
  String rowWaitingOnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'waiting on $count tasks',
      one: 'waiting on 1 task',
    );
    return '$_temp0';
  }

  @override
  String rowWaitingTip(String refs) {
    return 'Waiting on $refs';
  }

  @override
  String get importOpen => 'Open the import';

  @override
  String get importProjectHelp =>
      'Read a file or a pasted list into this project, choosing what its columns and values become first.';

  @override
  String importStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'source': 'Upload',
      'columns': 'Map columns',
      'valueMap': 'Map values',
      'preview': 'Preview',
      'result': 'Result',
      'other': 'Import',
    });
    return '$_temp0';
  }

  @override
  String importStepOf(int number, String name) {
    return 'Step $number of 5: $name';
  }

  @override
  String get importFewTitle => 'Only a few tasks?';

  @override
  String get importFewBody =>
      'Add them with quick add, or paste them below, one per line. No mapping needed. The mapping is optional: tix reads its own exports and the usual headers of Jira, GitHub, Trello and Linear as they are, so you can go straight to the preview.';

  @override
  String get importFileTitle => 'A file';

  @override
  String get importFileHelp =>
      'CSV, JSON or NDJSON: a tix export, an export from Jira, GitHub, Trello or Linear, or any spreadsheet saved as CSV.';

  @override
  String get importFileNone => 'No file chosen';

  @override
  String get importFileRemove => 'Remove the file';

  @override
  String get importPasteTitle => 'Or paste a list';

  @override
  String get importPasteLabel => 'Tasks, one per line';

  @override
  String get importPasteHint => 'Fix login due:fri #bug !high';

  @override
  String get importPasteHelp =>
      'Written the way quick add reads it: #tag, !priority, @person, due:date, ^parent. Used when no file is chosen.';

  @override
  String get importNextColumns => 'Next: map columns';

  @override
  String get importNextValues => 'Next: map values';

  @override
  String get importNextPreview => 'Next: preview';

  @override
  String get importSkipToPreview => 'Skip to preview';

  @override
  String get importConfidentTitle => 'Every column was recognised.';

  @override
  String get importConfidentBody =>
      'The suggested mapping works as it is, so you can go straight to the preview.';

  @override
  String importRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return '$_temp0';
  }

  @override
  String importLooksLike(String source) {
    return 'looks like a $source export';
  }

  @override
  String get importColumnsHelp =>
      'tix chose a field for every column; change any you like.';

  @override
  String importColumnField(String header) {
    return 'Field for $header';
  }

  @override
  String get importSuggested => 'suggested';

  @override
  String importTarget(String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'title': 'Title',
      'body': 'Description',
      'status': 'Status',
      'priority': 'Priority',
      'assignee': 'Assignee',
      'tags': 'Tags',
      'due': 'Due',
      'parent': 'Parent',
      'depends_on': 'Depends on',
      'recurrence': 'Repeat',
      'external_id': 'External ID',
      'alias': 'Other ID',
      'ref': 'tix reference',
      'append_body': 'Append to description',
      'ignore': 'Ignore',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get importValuesHelp =>
      'Each value of the file and what it becomes. A suggestion is tix\'s guess; change it or leave it.';

  @override
  String get importValuesNone => 'No column fills this field.';

  @override
  String importValueBecomes(String value) {
    return '$value becomes';
  }

  @override
  String get importNoMapping => 'No mapping';

  @override
  String get importHandleHint => 'tix handle';

  @override
  String get importUnknown => 'A value with no mapping';

  @override
  String importPolicy(String policy) {
    String _temp0 = intl.Intl.selectLogic(policy, {
      'default': 'Use the default',
      'ignore': 'Leave it empty',
      'skip_row': 'Skip the row',
      'error': 'Stop with an error',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String importToCreate(int count) {
    return '$count to create';
  }

  @override
  String importToUpdate(int count) {
    return '$count to update';
  }

  @override
  String importToSkip(int count) {
    return '$count to skip';
  }

  @override
  String importInError(int count) {
    return '$count in error';
  }

  @override
  String get importFailedNote =>
      'Nothing is written while any row is in error. Go back to change the mapping, or fix the file and choose it again.';

  @override
  String get importErrorsTitle => 'Rows in error';

  @override
  String get importErrorsDownload => 'Download the error report';

  @override
  String get importPreviewTitle => 'The first rows as tix will write them';

  @override
  String get importPreviewNone => 'No rows to show.';

  @override
  String importAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'create': 'Create',
      'update': 'Update',
      'skip': 'Skip',
      'error': 'Error',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String importLine(int line) {
    return 'Line $line';
  }

  @override
  String get importModeTitle => 'When a row was imported before';

  @override
  String get importModeHelp =>
      'A row is matched by the column mapped to External ID, or by a tix reference.';

  @override
  String importMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'upsert': 'Update tasks already imported, create the rest',
      'create': 'Create every row as a new task',
      'skip': 'Leave tasks already imported alone, create the rest',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get importFixFirst => 'Fix the rows in error first';

  @override
  String get importNothing => 'Nothing to import';

  @override
  String get importDoneTitle => 'Imported.';

  @override
  String importDoneBody(int created, int updated, int skipped) {
    return '$created created, $updated updated, $skipped skipped.';
  }

  @override
  String get importRolledBackTitle => 'Nothing was imported.';

  @override
  String get importRolledBackBody =>
      'Some rows are in error, so the whole file was rolled back.';

  @override
  String get importAnother => 'Import another file';

  @override
  String get importOpenProject => 'Open the project';

  @override
  String get myWorkIncludeHeld => 'Include tasks I hold';

  @override
  String myWorkOverdueBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue tasks',
      one: '1 overdue task',
    );
    return '$_temp0';
  }

  @override
  String get markdownFormatting => 'Formatting';

  @override
  String get markdownBold => 'Bold';

  @override
  String get markdownItalic => 'Italic';

  @override
  String get markdownStrike => 'Strikethrough';

  @override
  String get markdownHeading => 'Heading';

  @override
  String get markdownBullets => 'Bulleted list';

  @override
  String get markdownNumbers => 'Numbered list';

  @override
  String get markdownChecklist => 'Checklist';

  @override
  String get markdownQuote => 'Quote';

  @override
  String get markdownCode => 'Code';

  @override
  String get markdownLink => 'Link';

  @override
  String get markdownTable => 'Table';

  @override
  String get markdownLinkAddress => 'Link address';

  @override
  String get markdownLinkAdd => 'Add link';

  @override
  String get settingsUpdatesPlayHelp =>
      'tix asks Google Play whether a newer version is out. Google Play installs it.';

  @override
  String get updatePlayHelp => 'Update it from Google Play.';

  @override
  String get updateOpenPlay => 'Update from Google Play';

  @override
  String get updateFailedPlay =>
      'Couldn\'t reach Google Play to check for updates.';

  @override
  String get updateNotePlayBody => 'Tap to update from Google Play.';

  @override
  String signedOutNoteTitle(String server) {
    return 'Signed out of $server';
  }

  @override
  String get signedOutNoteBody =>
      'Your session ended and syncing stopped. Tap to sign in again.';

  @override
  String get signedOutExplained =>
      'Your session on this server ended, so this device stopped syncing. Sign in again to carry on.';

  @override
  String tokenRefusedNoteTitle(String server) {
    return 'The token for $server was refused';
  }

  @override
  String get tokenRefusedNoteBody =>
      'Syncing stopped. Tap to paste a new token or sign in.';

  @override
  String get tokenRefusedExplained =>
      'This server refused the saved API token, so this device stopped syncing. Paste a new token or sign in to carry on. Your data on this device is kept.';

  @override
  String get widgetSignInAgain => 'Sign in again to show this';

  @override
  String get connectionSignedOut => 'Signed out, sign in again';

  @override
  String get connectionTokenRefused => 'Token refused';

  @override
  String connectionAttention(String state) {
    return 'Needs attention: $state';
  }

  @override
  String ssoSignInWith(String provider) {
    return 'Sign in with $provider';
  }

  @override
  String get ssoOpensBrowser => 'Opens in your browser';

  @override
  String get ssoOr => 'or sign in with your email and password';

  @override
  String get ssoWaiting =>
      'Finish signing in in your browser, then come back here.';

  @override
  String get ssoPasswordDisabled =>
      'This server does not take passwords. Use an API token to connect.';

  @override
  String get errorSsoFailed =>
      'Signing in with the provider did not finish. Try again.';

  @override
  String get errorSsoStateMismatch =>
      'This sign-in could not be verified, so nothing was saved. Try again.';

  @override
  String get errorSsoRejected =>
      'The server did not accept this sign-in. It may have taken too long. Try again.';

  @override
  String get errorSsoNotLinked =>
      'Your account with this provider is not linked to anyone on this server. Ask an administrator to add you, or sign in another way.';

  @override
  String get errorSsoDenied =>
      'The sign-in was declined or refused. If you didn\'t cancel it, ask your tenant\'s admin.';

  @override
  String get errorSsoExpired =>
      'The sign-in took too long and expired. Try again.';

  @override
  String get errorSsoInterrupted =>
      'The sign-in was interrupted before it finished. Try again.';

  @override
  String get errorSsoNoHandler =>
      'Sign-in links can\'t reach this app yet: it could not register itself as their handler. Install the tix package or Flatpak, or pair instead: in tix on the web, open Settings > Mobile app and scan the QR code or paste its link here with Scan QR code.';

  @override
  String get davTitle => 'Tasks in other apps';

  @override
  String get davSubtitle => 'Reminders, DAVx5 and Thunderbird over CalDAV';

  @override
  String get davSetUp => 'Set up on this device';

  @override
  String get davLead =>
      'Other apps can show this account\'s tix tasks as to-do lists over CalDAV: Apple Reminders, tasks.org or jtx Board through DAVx5, Thunderbird and Evolution. This app keeps syncing through the tix API as before.';

  @override
  String get davLeadRead =>
      'For now the lists are read only: changes made in the other app do not come back to tix.';

  @override
  String get davLeadWrite =>
      'Changes made in the other app, such as completing, renaming, due dates, priority and new tasks, come back to tix. tix\'s workflow still decides whether a task may be completed.';

  @override
  String get davPrivacy =>
      'Setting up asks your server for an app password and hands it to the app you choose: Reminders through a configuration profile, DAVx5, or the clipboard. This app does not keep it.';

  @override
  String get davLocalTitle => 'Needs a tix server';

  @override
  String get davLocalBody =>
      'Other apps cannot reach a database on this device. Use a tix server.';

  @override
  String get davOldTitle => 'Not offered by this server';

  @override
  String davOldBody(String version) {
    return 'This server does not offer CalDAV yet. It needs tix $version or later.';
  }

  @override
  String get davOffTitle => 'CalDAV is turned off on this server';

  @override
  String get davOffBody =>
      'Ask the server\'s administrator to turn it on. App passwords made before can still be revoked here.';

  @override
  String get davForbiddenTitle => 'Not for this credential';

  @override
  String get davForbiddenBody =>
      'The server refused to set up CalDAV for this connection.';

  @override
  String get davForbiddenToken =>
      'An app password belongs to a person. Sign in as yourself on this server to set it up.';

  @override
  String get davDetails => 'For setting up by hand';

  @override
  String get davDetailsInfo =>
      'Give another app this address and user name, and an app password from Set up. Your account password does not work there.';

  @override
  String get davAddress => 'Address';

  @override
  String get davUsername => 'User name';

  @override
  String get davPassword => 'Password';

  @override
  String get davCopyAddress => 'Copy address';

  @override
  String get davCopyUsername => 'Copy user name';

  @override
  String get davCopyPassword => 'Copy password';

  @override
  String get davShowPassword => 'Show password';

  @override
  String get davHidePassword => 'Hide password';

  @override
  String get davPasswordHidden => 'Hidden';

  @override
  String get davCopiedExpires =>
      'Password copied. It clears from the clipboard in 2 minutes.';

  @override
  String get davCopiedHidden =>
      'Password copied. It is hidden in the clipboard preview.';

  @override
  String get davCopiedPlain =>
      'Password copied. Clear the clipboard after pasting it.';

  @override
  String get davPasswords => 'App passwords';

  @override
  String get davPasswordsInfo =>
      'Each app gets a password of its own. Revoke one when you remove the account from that app or lose the device.';

  @override
  String get davPasswordsEmpty => 'No app passwords yet';

  @override
  String get davStateLive => 'Active';

  @override
  String get davStateExpired => 'Expired';

  @override
  String get davStateRevoked => 'Revoked';

  @override
  String get davReadOnly => 'Read only';

  @override
  String get davReadOnlyHelp =>
      'The other app shows the tasks but cannot change them.';

  @override
  String get davListsAssigned => 'Assigned to me';

  @override
  String get davListsProjects => 'One list per project';

  @override
  String get davListsAll => 'Assigned to me and every project';

  @override
  String get davListsAssignedHelp =>
      'Your own work in one list. Best on a phone.';

  @override
  String get davListsProjectsHelp =>
      'Every project you can read as a list of its own. Best on a desktop.';

  @override
  String get davListsAllHelp =>
      'Both, so a task assigned to you shows in two lists.';

  @override
  String get davLists => 'Lists';

  @override
  String get davListsChangeHelp =>
      'Changing this later means a new password, because other apps keep the list of lists.';

  @override
  String get davName => 'Name';

  @override
  String get davNameHelp => 'So the list says which device and app this is.';

  @override
  String davDefaultName(String platform, String day) {
    return 'tix app, $platform, $day';
  }

  @override
  String get davExpiry => 'Expires';

  @override
  String get davExpiryNever => 'Never';

  @override
  String get davExpiry30 => 'In 30 days';

  @override
  String get davExpiry90 => 'In 90 days';

  @override
  String get davExpiryYear => 'In a year';

  @override
  String get davExpiryHelp =>
      'An app whose password expires stops syncing that day without asking.';

  @override
  String get davCreate => 'Create password';

  @override
  String get davHandoffTitle => 'Hand it to the other app';

  @override
  String get davOnce =>
      'This password is shown only now. If it is lost, revoke it and set up again.';

  @override
  String get davIosStep1 =>
      'Safari asks to download a configuration profile: tap Allow.';

  @override
  String get davIosStep2 =>
      'Open Settings and tap Profile Downloaded near the top.';

  @override
  String get davIosStep3 =>
      'Tap Install, enter your passcode, then tap Install again.';

  @override
  String get davAppleStepLast => 'Reminders shows the account under tix.';

  @override
  String get davIosUnsigned =>
      'The profile is marked Not Verified because it is not signed. That is expected.';

  @override
  String get davIosLimits =>
      'Install it within 8 minutes or iOS drops it. Remove it later in Settings, General, VPN & Device Management. A managed device may block profiles; then use the details in Settings, Calendar, Accounts, Add Account, Other, Add CalDAV Account.';

  @override
  String get davOpenSafari => 'Open in Safari';

  @override
  String get davOpenedSafari => 'Opened Safari';

  @override
  String get davNotFetched =>
      'Safari did not fetch the profile. Save it to Files and open it from there.';

  @override
  String get davSaveProfile => 'Save the profile';

  @override
  String get davMacStep1 =>
      'System Settings shows Profile Downloaded, or open Privacy & Security, Profiles.';

  @override
  String get davMacStep2 =>
      'Double-click the tix profile, click Install and confirm with your password.';

  @override
  String get davMacUnsigned =>
      'It is marked Unverified because it is not signed. That is expected. Without the profile, use the details in System Settings, Internet Accounts, Add Other Account, CalDAV account.';

  @override
  String get davOpenProfile => 'Open the profile';

  @override
  String get davOpenedSettings => 'Opened System Settings';

  @override
  String get davOpenFailed => 'It did not open. Use the details below.';

  @override
  String get davDavx5Body =>
      'DAVx5 opens with the address, user name and password filled in. It finds the lists and asks which task app shows them.';

  @override
  String get davOpenDavx5 => 'Open DAVx5';

  @override
  String get davOpenedDavx5 => 'Opened DAVx5';

  @override
  String get davNoDavx5 =>
      'DAVx5 does the syncing and a task app such as tasks.org or jtx Board shows the tasks. Install DAVx5, then set it up with the details below.';

  @override
  String get davGetDavx5 => 'Get DAVx5';

  @override
  String get davGetTasksOrg => 'Get tasks.org';

  @override
  String get davGetJtx => 'Get jtx Board';

  @override
  String get davThunderbirdSteps =>
      'Thunderbird: New Calendar, On the Network, enter the address and user name, then the password when asked. The tasks show in the Tasks tab.';

  @override
  String get davEvolutionSteps =>
      'Evolution: New, Task List, type CalDAV, enter the address and user name, then the password when asked.';

  @override
  String get davWindowsNote =>
      'Windows has no built-in app for CalDAV tasks. Thunderbird shows them.';

  @override
  String get davDone => 'Done';

  @override
  String get davRevoke => 'Revoke';

  @override
  String davRevokeTitle(String name) {
    return 'Revoke $name?';
  }

  @override
  String get davRevokeBody =>
      'The app signed in with it stops syncing on its next try. Your own sign-in in this app is not affected.';

  @override
  String davRevokeNamed(String name) {
    return 'Revoke $name';
  }

  @override
  String davRevokedToast(String name) {
    return '$name revoked';
  }

  @override
  String get davReplace => 'Replace';

  @override
  String davReplaceRevokeTitle(String name) {
    return 'Revoke $name now?';
  }

  @override
  String get davReplaceRevokeBody =>
      'The new password is set up, so the read-only one can go. Remove its account from the other app too.';

  @override
  String davCreatedOn(String day) {
    return 'Created $day';
  }

  @override
  String davExpiresOn(String day) {
    return 'Expires $day';
  }

  @override
  String get davNeverExpires => 'Never expires';

  @override
  String davLastUsed(String when) {
    return 'Last used $when';
  }

  @override
  String get davNotUsed => 'Not used yet';

  @override
  String get davGuides => 'Guides for each app';

  @override
  String get davGuideReminders => 'Apple Reminders';

  @override
  String get davGuideDavx5 => 'DAVx5 and tasks.org';

  @override
  String get davGuideThunderbird => 'Thunderbird';

  @override
  String get davGuideEvolution => 'Evolution';

  @override
  String get davGuideTroubleshooting => 'Troubleshooting';

  @override
  String davProfileAccount(String name) {
    return 'tix: $name';
  }

  @override
  String get davProfileName => 'tix tasks';

  @override
  String get davProfileDescription =>
      'Adds your tix tasks to Reminders over CalDAV, signed in with an app password you can revoke in the tix app.';

  @override
  String get settingsOtherAppsHelp =>
      'Reminders, DAVx5 and Thunderbird over CalDAV';

  @override
  String get calendarTaskApps =>
      'The feed shows due dates in calendar apps. For the tasks themselves in Reminders or a task app, use Tasks in other apps.';

  @override
  String taskStillWaits(String ref, String status, String open) {
    return '$ref is $status but still waits on $open';
  }

  @override
  String get tickLockFinishDependencies =>
      'finishing it waits on open dependencies';

  @override
  String get tickLockReopenDependencies =>
      'reopening it waits on open dependencies';

  @override
  String get taskDetailMoveWaitsOnDependencies => 'Waits on open dependencies';

  @override
  String get taskDetailMoveNeedsDependencies => 'Needs dependencies done';

  @override
  String get workflowNeedsDependencies => 'Dependencies done first';

  @override
  String get workflowNeedsDependenciesHelp =>
      'The move is refused while the task waits on a task that is neither finished nor deleted.';

  @override
  String get taskDetailDependencyOpen => 'Open';

  @override
  String get taskDetailDependencyFinished => 'Finished';

  @override
  String taskDetailDependencyRow(
    String ref,
    String title,
    String status,
    String state,
  ) {
    return '$ref, $title, $status, $state';
  }

  @override
  String get taskDetailGraph => 'Graph';

  @override
  String get taskDetailGraphTooltip => 'Dependency graph';

  @override
  String dependencyGraphTitle(String ref) {
    return 'Dependency graph of $ref';
  }

  @override
  String get dependencyGraphInfo =>
      'Every task this one waits on, through every step, is drawn to its left, and every task waiting on it to its right. An arrow runs from a task to the one waiting on it. Tasks you cannot read are left out.';

  @override
  String get dependencyGraphAlone =>
      'This task waits on nothing, and nothing waits on it.';

  @override
  String get dependencyGraphTruncated =>
      'More tasks are connected than can be drawn; only the nearest are shown.';

  @override
  String get dependencyGraphEdges => 'Dependencies in the graph';

  @override
  String dependencyGraphEdge(String task, String dependsOn) {
    return '$task waits on $dependsOn';
  }

  @override
  String get dependencyGraphWaiting => 'waiting';

  @override
  String get signUpOffer => 'Create an account';

  @override
  String get signUpIntro => 'This server lets you create your own account.';

  @override
  String signUpRole(String role) {
    return 'New accounts start as $role.';
  }

  @override
  String signUpDomains(String domains) {
    return 'Only addresses at $domains are accepted.';
  }

  @override
  String get signUpHandleLabel => 'Handle (optional)';

  @override
  String get signUpHandleHelp =>
      'Left empty, it comes from your address. A taken one gets a number added.';

  @override
  String get helpHandleBody =>
      'Your short name on this server, used in mentions and assignments. Letters, digits, dots, dashes and underscores.';

  @override
  String get signUpDisplayNameLabel => 'Your name (optional)';

  @override
  String get signUpPasswordHelp => 'The server says if it is too short.';

  @override
  String get signUpPasswordAgain => 'Password again';

  @override
  String get signUpSubmit => 'Create account';

  @override
  String get signUpHaveAccount => 'I already have an account';

  @override
  String get errorSignUpFailed => 'Could not create the account.';

  @override
  String get errorSignedUpNotSignedIn =>
      'The sign-up was sent, but signing in with it did not work.';

  @override
  String errorTaskGone(String ref) {
    return '$ref is gone, or no longer shared with you.';
  }

  @override
  String errorProjectGone(String project) {
    return 'The project $project is gone, or no longer shared with you.';
  }

  @override
  String get projectViewOnly =>
      'You can view this project. Ask a manager of it to change your role.';

  @override
  String get projectAccessTitle => 'Access';

  @override
  String get projectAccessOpen => 'Who may use this project';

  @override
  String get projectAccessOpenHelp =>
      'Restrict the project and give people or groups a role in it.';

  @override
  String get projectAccessRestricted => 'Restricted';

  @override
  String get projectAccessRestrictedHelp =>
      'Only tenant admins and the people and groups below see this project.';

  @override
  String projectAccessRestrictedOn(String project) {
    return 'Only admins and the grants below see $project now.';
  }

  @override
  String projectAccessRestrictedOff(String project) {
    return 'Everyone in the tenant sees $project now.';
  }

  @override
  String get projectAccessGrants => 'Grants';

  @override
  String get projectAccessEmpty =>
      'Nobody has a grant here. Everyone in the tenant uses the project with their tenant role.';

  @override
  String get projectAccessGrant => 'Grant access';

  @override
  String projectAccessGrantTitle(String project) {
    return 'Grant access to $project';
  }

  @override
  String get projectAccessPerson => 'Person';

  @override
  String get projectAccessGroup => 'Group';

  @override
  String get projectAccessFindPerson => 'Find a person';

  @override
  String get projectAccessNoMatch => 'Nobody matches.';

  @override
  String get projectAccessGroupName => 'Group name';

  @override
  String get projectAccessGroupHelp =>
      'As your identity provider or SCIM names it, such as Ops.';

  @override
  String get projectAccessGrantButton => 'Grant';

  @override
  String get projectAccessChangeRole => 'Change role';

  @override
  String get projectAccessRemove => 'Remove';

  @override
  String projectAccessRemoveTitle(String subject) {
    return 'Remove the grant of $subject?';
  }

  @override
  String get projectAccessRemoveBody =>
      'They go back to what their tenant role gives them here, or lose the project when it is restricted.';

  @override
  String projectAccessGranted(String subject, String role) {
    return '$subject is now $role here.';
  }

  @override
  String projectAccessRemoved(String subject) {
    return 'Removed the grant of $subject.';
  }

  @override
  String projectAccessGroupRow(String role) {
    return 'Group · $role';
  }

  @override
  String get projectAccessRole => 'Role in this project';

  @override
  String get projectRoleNone => 'no access';

  @override
  String get projectRoleViewer => 'viewer';

  @override
  String get projectRoleMember => 'member';

  @override
  String get projectRoleMaintainer => 'maintainer';

  @override
  String get projectRoleManager => 'manager';

  @override
  String get projectRoleNoneHelp => 'Keeps the project out of their sight.';

  @override
  String get projectRoleViewerHelp => 'Reads its tasks and comments.';

  @override
  String get projectRoleMemberHelp =>
      'Also creates, edits, moves and claims tasks, comments and attaches.';

  @override
  String get projectRoleMaintainerHelp => 'Also deletes and imports tasks.';

  @override
  String get projectRoleManagerHelp =>
      'Also changes the project, its fields and who may use it.';

  @override
  String get rename => 'Rename';

  @override
  String get renameInstanceTitle => 'Rename instance';

  @override
  String get renameInstanceName => 'Name';

  @override
  String get renameInstanceHelp =>
      'Only this device uses this name. Nothing on the server changes.';

  @override
  String get renameInstanceEmpty => 'Enter a name.';

  @override
  String renameTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get renameConnectionTitle => 'Rename connection';

  @override
  String get renameConnectionLabel => 'Label';

  @override
  String renameConnectionHelp(String fallback) {
    return 'Leave it empty to show $fallback.';
  }

  @override
  String renameInstanceCommand(String name) {
    return 'Rename $name';
  }

  @override
  String get filterTermNot => 'not';

  @override
  String get activityKeyPerson => 'Person';

  @override
  String get activityKeyProject => 'Project';

  @override
  String get activityKeyTask => 'Task';

  @override
  String get activityKeyKind => 'Kind';

  @override
  String get activityKeyAction => 'Action';

  @override
  String get activityKeyChannel => 'Channel';

  @override
  String get activityKeyToken => 'Token';

  @override
  String get activityKeySince => 'Since';

  @override
  String get activityKeyUntil => 'Until';

  @override
  String get activityMe => 'Me';

  @override
  String activityLast(String age) {
    String _temp0 = intl.Intl.selectLogic(age, {
      'hour': 'Last hour',
      'day': 'Last 24 hours',
      'week': 'Last 7 days',
      'month': 'Last 30 days',
      'other': '$age',
    });
    return '$_temp0';
  }

  @override
  String get activityThisWeek => 'This week';

  @override
  String get activityAnyTime => 'Any time';

  @override
  String get activityCustomRange => 'Custom range';

  @override
  String activitySince(String when) {
    return 'Since $when';
  }

  @override
  String activityUntil(String when) {
    return 'Until $when';
  }

  @override
  String activityNarrowTo(String name) {
    return 'Show only $name; hold to leave it out';
  }

  @override
  String activityRunEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get activityKindsWork => 'Work';

  @override
  String get activityKindsPeople => 'People and access';

  @override
  String get activityKindsSettings => 'Settings and integrations';

  @override
  String get activityAddFilter => 'Add filter';

  @override
  String get activityAddSearch => 'Search people, projects, kinds, actions';

  @override
  String activityExclude(String name) {
    return 'Leave out $name';
  }

  @override
  String get activityAddNone => 'Nothing matches.';

  @override
  String get activityDone => 'Done';

  @override
  String get activityTime => 'Time';

  @override
  String get activityRefused => 'tix cannot read this filter.';

  @override
  String get activityRefusedBody =>
      'Fix or remove the marked term, or clear the filter.';

  @override
  String get activityNoMatchBody => 'Nothing in the log matches every term.';

  @override
  String activityDrop(String term) {
    return 'Remove $term';
  }

  @override
  String get activityFilterHint => 'actor:me -kind:session since:7d';

  @override
  String get activityInclude => 'Include it instead';

  @override
  String get activityExcludeTerm => 'Exclude it instead';

  @override
  String get activityClearAll => 'Clear all';

  @override
  String get activityMine => 'Mine';

  @override
  String get activityPeopleOnly => 'People only';

  @override
  String activityProjectPreset(String name) {
    return 'Project $name';
  }

  @override
  String get activityAll => 'All activity';

  @override
  String get activityOpen => 'Activity';

  @override
  String get levelPublic => 'public';

  @override
  String get levelInternal => 'internal';

  @override
  String get levelConfidential => 'confidential';

  @override
  String get levelRestricted => 'restricted';

  @override
  String levelMarkTip(String level) {
    return 'Access level: $level';
  }

  @override
  String get visibilityGrant => 'by grants';

  @override
  String get visibilityClaimable => 'claimable only';

  @override
  String get visibilityAssigned => 'assigned only';

  @override
  String get verdictAllowed => 'Allowed';

  @override
  String get verdictRefused => 'Refused';

  @override
  String get verdictHidden => 'Hidden';

  @override
  String verdictSays(String verdict, String question) {
    return '$verdict: $question';
  }

  @override
  String get outcomeAllows => 'allows';

  @override
  String get outcomePasses => 'passes';

  @override
  String get outcomeRefuses => 'refuses';

  @override
  String get outcomeNotes => 'notes';

  @override
  String get outcomeOff => 'off';

  @override
  String factorFrom(String source) {
    return 'from $source';
  }

  @override
  String refusedBy(String factor) {
    return 'Refused by $factor';
  }

  @override
  String get wouldChangeIt => 'Would change it';

  @override
  String get explainWhy => 'Why?';

  @override
  String get explainWhoCanSee => 'Who can see this?';

  @override
  String get explainWhyCant => 'Why can\'t I…?';

  @override
  String get explainIntro =>
      'tix answers as the real request would, with every grant, ceiling, mode and token setting that decided it.';

  @override
  String get explainAction => 'Can I';

  @override
  String get explainActionRead => 'see it';

  @override
  String get explainActionUpdate => 'edit it';

  @override
  String get explainActionTransition => 'move it';

  @override
  String get explainActionClaim => 'claim it';

  @override
  String get explainActionComment => 'comment';

  @override
  String get explainActionDelete => 'delete it';

  @override
  String get explainActionLevel => 'change its level';

  @override
  String explainedAs(String credential) {
    return 'Explained as $credential.';
  }

  @override
  String get explainFactors => 'What decided it';

  @override
  String get explainAccess => 'Access';

  @override
  String get fieldLevel => 'Access level';

  @override
  String get levelInfo =>
      'Who reads this task. A reader whose ceiling is below its level does not find it at all.';

  @override
  String get levelPickTitle => 'Set access level';

  @override
  String get levelPickHelp =>
      'Levels above your own ceiling in this project are not offered.';

  @override
  String levelSaved(String level) {
    return 'Access level set to $level';
  }

  @override
  String levelUpTo(String level) {
    return 'up to $level';
  }

  @override
  String get addDetailsLevelHelp =>
      'Only levels up to your ceiling in this project';

  @override
  String get addDetailsLevelDefault => 'Project default';

  @override
  String addDetailsLevelDefaultIs(String level) {
    return 'Project default ($level)';
  }

  @override
  String get accountCeiling => 'Reads tasks';

  @override
  String get accountCeilingInfo =>
      'The highest access level you read. A project grant can set another ceiling in one project.';

  @override
  String get accountVisibility => 'Visibility';

  @override
  String get accountVisibilityInfo =>
      'What this credential is held to. Under a narrow mode it still sees the tasks it holds a claim on and those it created.';

  @override
  String get agentVisibility => 'Visibility';

  @override
  String get agentVisibilityInfo =>
      'By grants sees whatever its grants and ceilings allow. Claimable only sees the tasks open to a claim right now, assigned only the tasks assigned to it. Under either narrow mode it also sees the tasks it holds a claim on and those it created. Only its owner or a tenant admin changes it.';

  @override
  String get visibilitySaved => 'Visibility saved';

  @override
  String get tokensVisibility => 'Visibility';

  @override
  String get tokensVisibilityInfo =>
      'Keeps the token to the tasks it could claim, or to those assigned to it. Fixed once the token is issued.';

  @override
  String accountCeilingElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'other ceilings in $count projects',
      one: 'another ceiling in 1 project',
    );
    return '$_temp0';
  }
}
