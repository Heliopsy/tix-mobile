// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/config/server_url.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/platform/attachments.dart';
import 'package:tix_mobile/src/core/platform/deep_links.dart';
import 'package:tix_mobile/src/core/platform/files.dart';
import 'package:tix_mobile/src/core/platform/local_access.dart';
import 'package:tix_mobile/src/core/platform/share_intake.dart';
import 'package:tix_mobile/src/core/quick/quick_add.dart';
import 'package:tix_mobile/src/core/router/router.dart';
import 'package:tix_mobile/src/core/session/local.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/core/widgets/sync_findings_note.dart';
import 'package:tix_mobile/src/core/widgets/tix_mark.dart';
import 'package:tix_mobile/src/data/local/local_engine.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/data/models/invite_link.dart';
import 'package:tix_mobile/src/data/models/membership.dart';
import 'package:tix_mobile/src/data/models/pairing_link.dart';
import 'package:tix_mobile/src/data/models/sso.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart';
import 'package:tix_mobile/src/features/connect/presentation/in_place_browser.dart';

/// How a remote connection proves who it is.
enum ConnectMethod {
  /// An API token.
  token,

  /// Email and password.
  signIn,

  /// An invite link, accepted here.
  invite,
}

/// Add an instance, or a connection to one: a server address or a database
/// file, then a token, a sign-in or a tenant.
class ConnectScreen extends ConsumerStatefulWidget {
  /// Creates the screen; [adding] when another instance is already active.
  const ConnectScreen({
    this.adding = false,
    this.instanceId,
    this.connectionId,
    this.url = '',
    this.email = '',
    this.invite = '',
    this.flow = '',
    super.key,
  });

  /// Whether this adds beside the active context, which gives the screen a
  /// way back.
  final bool adding;

  /// The saved instance a connection is added to.
  final String? instanceId;

  /// The sign-in connection to sign in again.
  final String? connectionId;

  /// An address to start from.
  final String url;

  /// An email to sign in with.
  final String email;

  /// An invite link to accept.
  final String invite;

  /// A connect flow already under way to go on with, such as a pairing's
  /// sign-in asking for a second factor; empty for a new one.
  final String flow;

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  late final _url = TextEditingController(
    text: normalizeServerUrl(widget.url) ?? widget.url,
  );
  final _token = TextEditingController();
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();
  final _dbName = TextEditingController(text: defaultLocalDatabase);
  final _tenantKey = TextEditingController();
  final _tenantName = TextEditingController();
  late final _inviteLink = TextEditingController(text: widget.invite);
  final _displayName = TextEditingController();
  final _handle = TextEditingController();
  ({InviteLink link, InvitePreview preview})? _invite;
  StreamSubscription<SharedText>? _shares;
  InstanceKind _kind = InstanceKind.remote;
  late ConnectMethod _method = widget.invite.isNotEmpty
      ? ConnectMethod.invite
      : _replacingToken
      ? ConnectMethod.token
      : widget.email.isNotEmpty || _replacing != null
      ? ConnectMethod.signIn
      : ConnectMethod.token;
  bool _busy = false;
  bool _showSecret = false;
  bool _pinned = false;
  bool _remember = true;
  bool _accessRefused = false;
  bool _signingUp = false;
  String? _tenant;
  Object? _error;
  String? _optionsUrl;
  Timer? _optionsSettle;
  String? _ssoWaiting;
  String? _ssoLast;
  String? _localName;

  /// How long the address must stay unchanged before its sign-in options
  /// are read.
  static const _optionsDelay = Duration(milliseconds: 600);

  String? get _replacing => widget.connectionId;

  late final bool _replacingToken =
      ref
          .read(instancesRepositoryProvider)
          .connection(_replacing ?? '')
          ?.kind ==
      ConnectionKind.token;

  ConnectFlowProvider get _provider => connectFlowProvider(
    widget.flow.isNotEmpty
        ? widget.flow
        : [
            widget.adding,
            widget.instanceId,
            widget.connectionId,
            widget.url,
            widget.email,
            widget.invite,
          ].join('|'),
  );

  @override
  void initState() {
    super.initState();
    final repo = ref.read(instancesRepositoryProvider);
    final old = repo.connection(widget.connectionId ?? '');
    if (old != null) _email.text = old.email;
    final saved = repo.instance(widget.instanceId ?? '');
    _kind =
        saved?.kind ??
        defaultInstanceKind(
          offered: ref.read(localInstancesEnabledProvider),
          firstInstance: repo.instances().isEmpty,
          plain:
              widget.url.isEmpty &&
              widget.email.isEmpty &&
              widget.invite.isEmpty &&
              widget.flow.isEmpty &&
              old == null &&
              widget.connectionId == null,
        );
    final known = repo.instance(old?.instanceId ?? widget.instanceId ?? '');
    _optionsUrl = known?.baseUrl ?? normalizeServerUrl(_url.text);
    _url.addListener(_urlEdited);
    _inviteLink.addListener(_inviteEdited);
    if (widget.invite.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _previewInvite().ignore();
      });
    }
    if (!widget.adding) _takeShares();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_resumeSso());
    });
  }

  /// Finishes, or reports, a provider sign-in the platform cut short by
  /// ending the app while the browser was open.
  Future<void> _resumeSso() async {
    final SsoLeftOver? left;
    try {
      left = await _flow.leftOverSso();
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    if (left == null || !mounted) return;
    final pending = left.pending;
    if (pending != null) {
      setState(() {
        _method = ConnectMethod.signIn;
        _ssoLast = pending.attempt.provider;
      });
      if (_url.text.trim().isEmpty) _url.text = pending.attempt.baseUrl;
      _urlSettled();
    }
    await _run(() => _flow.resumeSso(left!));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_localName != null) return;
    _localName = context.l10n.localDefaultName;
    if (_kind == InstanceKind.local && widget.instanceId == null) {
      _prefillLocalName();
    }
  }

  void _prefillLocalName() {
    if (_name.text.isEmpty) _name.text = _localName!;
  }

  void _chooseKind(InstanceKind kind) {
    setState(() {
      _kind = kind;
      _error = null;
    });
    if (kind == InstanceKind.local) {
      _prefillLocalName();
    } else if (_name.text == _localName) {
      _name.clear();
    }
  }

  void _prefillTenant(ConnectStep? previous, ConnectStep next) {
    if (next is! LocalTenants || previous is LocalTenants) return;
    final key = suggestedLocalTenantKey(next.tenants);
    if (key == null) return;
    if (_tenantKey.text.isEmpty) _tenantKey.text = key;
    if (_tenantName.text.isEmpty) _tenantName.text = _localName!;
  }

  void _takeShares() {
    final intake = ref.read(shareIntakeProvider);
    _shares = intake.shares.listen((share) {
      final line = sharedLine(share);
      final shared = Uri.tryParse(line.trim());
      if (shared != null && isPairingLink(shared)) {
        if (!mounted) return;
        unawaited(context.push(Routes.pair, extra: line.trim()));
        return;
      }
      if (InviteLink.parse(line) == null) {
        ref.read(quickAddDraftsProvider.notifier).open(text: line);
        return;
      }
      _chooseKind(InstanceKind.remote);
      setState(() => _method = ConnectMethod.invite);
      _inviteLink.text = line;
      _previewInvite().ignore();
    });
    unawaited(intake.start());
    unawaited(ref.read(deepLinkIntakeProvider).start());
  }

  void _urlEdited() {
    _optionsSettle?.cancel();
    _optionsSettle = Timer(_optionsDelay, _urlSettled);
  }

  void _urlSettled() {
    _optionsSettle?.cancel();
    final url = normalizeServerUrl(_url.text);
    if (mounted && url != _optionsUrl) setState(() => _optionsUrl = url);
  }

  void _inviteEdited() {
    final link = _invite?.link;
    if (link != null && InviteLink.parse(_inviteLink.text) != link) {
      setState(() => _invite = null);
    }
  }

  @override
  void dispose() {
    unawaited(_shares?.cancel());
    _optionsSettle?.cancel();
    for (final c in [
      _url,
      _token,
      _email,
      _password,
      _name,
      _code,
      _newPassword,
      _confirm,
      _dbName,
      _tenantKey,
      _tenantName,
      _inviteLink,
      _displayName,
      _handle,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  ConnectFlow get _flow => ref.read(_provider.notifier);

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (!mounted) return;
      if (ref.read(_provider) is ConnectDone && widget.adding) {
        context.go(Routes.projects);
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitRemote() {
    if (_signingUp && _method == ConnectMethod.signIn) return _signUp();
    final url = normalizeServerUrl(_url.text);
    if (url != null && url != _url.text) _url.text = url;
    _urlSettled();
    return _run(
      () => _method == ConnectMethod.token
          ? _flow.token(
              url: _url.text,
              token: _token.text,
              name: _name.text,
              instanceId: widget.instanceId,
              replacing: _replacing,
            )
          : _flow.signIn(
              url: _url.text,
              email: _email.text,
              password: _password.text,
              name: _name.text,
              instanceId: widget.instanceId,
              replacing: _replacing,
              remember: _remember,
            ),
    );
  }

  Future<void> _signUp() async {
    final url = normalizeServerUrl(_url.text);
    if (url != null && url != _url.text) _url.text = url;
    _urlSettled();
    await _run(
      () => _flow.signUp(
        url: _url.text,
        email: _email.text,
        password: _password.text,
        confirm: _confirm.text,
        handle: _handle.text,
        displayName: _displayName.text,
        name: _name.text,
        instanceId: widget.instanceId,
        remember: _remember,
      ),
    );
    final error = _error;
    if (!mounted || error is! TixException) return;
    if (error.kind == TixErrorKind.signedUpNotSignedIn) {
      setState(() {
        _signingUp = false;
        _email.text = '${error.details['email'] ?? _email.text}';
        _confirm.clear();
      });
    } else if (error.kind == TixErrorKind.signUpFailed &&
        error.cause is TixException &&
        (error.cause! as TixException).kind == TixErrorKind.notFound &&
        _optionsUrl != null) {
      setState(() => _signingUp = false);
      ref.invalidate(signInOptionsProvider(_optionsUrl!));
    }
  }

  void _toggleSignUp() => setState(() {
    _signingUp = !_signingUp;
    _error = null;
    _confirm.clear();
  });

  /// The field of the sign-up form [error] is about, null when it names
  /// none the form draws.
  String? _signUpField(Object? error) {
    if (!_signingUp || error is! TixException) return null;
    return switch (error.kind) {
      TixErrorKind.invalid => switch (error.details['field']) {
        final String f when signUpFields.contains(f) => f,
        _ => null,
      },
      TixErrorKind.emailRequired => 'email',
      TixErrorKind.passwordRequired => 'password',
      TixErrorKind.passwordMismatch => 'confirm',
      _ => null,
    };
  }

  /// What to show under the sign-up field [field], null when nothing.
  String? _fieldError(BuildContext context, String field) {
    final error = _error;
    if (_signUpField(error) != field || error is! TixException) return null;
    return error.kind == TixErrorKind.invalid && error.message.isNotEmpty
        ? error.message
        : errorMessage(context.l10n, error);
  }

  Future<void> _signInWith(SsoProviderOption provider) async {
    final url = normalizeServerUrl(_url.text);
    if (url != null && url != _url.text) _url.text = url;
    _urlSettled();
    setState(() {
      _ssoWaiting = provider.key;
      _ssoLast = provider.key;
    });
    await _run(
      () => _flow.sso(
        url: _url.text,
        provider: provider.key,
        name: _name.text,
        instanceId: widget.instanceId,
        replacing: _replacing,
      ),
    );
    if (mounted) setState(() => _ssoWaiting = null);
  }

  Future<void> _previewInvite() => _run(() async {
    final found = await _flow.previewInvite(_inviteLink.text);
    if (!mounted) return;
    setState(() {
      _invite = found;
      _displayName.text = found.preview.displayName;
      _password.clear();
    });
  });

  Future<void> _acceptInvite() {
    final invite = _invite;
    if (invite == null) return _previewInvite();
    return _run(
      () => _flow.acceptInvite(
        invite.link,
        email: invite.preview.email,
        password: _password.text,
        displayName: invite.preview.existingAccount ? '' : _displayName.text,
        code: _code.text,
        name: _name.text,
      ),
    );
  }

  Future<void> _pasteInvite() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (text.isEmpty || !mounted) return;
    _inviteLink.text = text.trim();
    await _previewInvite();
  }

  Future<void> _openFile() async {
    final files = ref.read(filePickingProvider);
    final path = files.opensInPlace
        ? await files.openDatabase()
        : await files.importDatabase();
    if (path == null) return;
    await _run(() => _flow.openLocal(path: path, name: _name.text));
  }

  Future<void> _newFile() async {
    final files = ref.read(filePickingProvider);
    final path = files.opensInPlace
        ? await files.newDatabase(_dbName.text)
        : await files.documentsDatabase(_dbName.text);
    if (path == null) return;
    await _run(
      () => _flow.openLocal(path: path, create: true, name: _name.text),
    );
  }

  Future<void> _openInPlace(InPlaceKind kind) async {
    final access = ref.read(localFileAccessProvider);
    setState(() {
      _error = null;
      _accessRefused = false;
    });
    switch (kind) {
      case InPlaceKind.none:
        return;
      case InPlaceKind.dialogs:
        final path = await ref.read(filePickingProvider).openDatabase();
        if (path == null) return;
        await _run(
          () => _flow.openLocal(path: path, name: _name.text, inPlace: true),
        );
      case InPlaceKind.sharedStorage:
        if (!await access.hasPermission()) {
          if (!mounted || !await _explainPermission()) return;
          if (!await access.requestPermission()) {
            if (mounted) setState(() => _accessRefused = true);
            return;
          }
        }
        final root = await access.sharedRoot();
        if (!mounted) return;
        final pick = await showInPlaceBrowser(context, root: root);
        if (pick == null) return;
        await _run(
          () => _flow.openLocal(
            path: pick.path,
            create: pick.create,
            name: _name.text,
            inPlace: true,
          ),
        );
      case InPlaceKind.bookmark:
        final folder = await access.pickFolder();
        if (folder == null || !mounted) return;
        final pick = await showInPlaceBrowser(context, root: folder.path);
        await access.release(folder);
        if (pick == null) return;
        await _run(
          () => _flow.openLocal(
            path: pick.path,
            create: pick.create,
            name: _name.text,
            inPlace: true,
            bookmark: folder.bookmark,
          ),
        );
    }
  }

  Future<bool> _explainPermission() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.localInstancePermissionTitle),
        content: Text(l10n.localInstancePermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('connect.permissionContinue'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.localInstancePermissionContinue),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  void _back() {
    final step = ref.read(_provider);
    if (step is! ConnectForm && step is! ConnectDone) {
      setState(() => _error = null);
      for (final c in [_code, _newPassword, _confirm]) {
        c.clear();
      }
      _flow.restart().ignore();
      return;
    }
    context.go(
      _replacing != null && ref.read(sessionControllerProvider).value == null
          ? Routes.connect
          : widget.instanceId != null || widget.connectionId != null
          ? Routes.instances
          : Routes.settings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = ref.watch(_provider);
    ref.listen(_provider, _prefillTenant);
    final optionsOnEveryStep = _options;
    final error = _error;
    final repo = ref.read(instancesRepositoryProvider);
    final saved = repo.instance(
      widget.instanceId ??
          repo.connection(widget.connectionId ?? '')?.instanceId ??
          '',
    );
    final canGoBack =
        (widget.adding || step is! ConnectForm) &&
        step is! ConnectRecoveryCodes;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          saved != null
              ? saved.name
              : widget.adding
              ? l10n.connectAddTitle
              : l10n.connectTitle,
        ),
        leading: canGoBack ? BackButton(onPressed: _back) : null,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AutofillGroup(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...switch (step) {
                      ConnectForm() || ConnectDone() => _form(context, saved),
                      ConnectCode() => _codeStep(context),
                      ConnectPasswordChange() => _passwordStep(context, step),
                      ConnectEnrol() => _enrolStep(context, step),
                      ConnectRecoveryCodes() => _codesStep(context, step),
                      ConnectTenants() => _tenantStep(context, step),
                      LocalTenants() => _localStep(context, step),
                    },
                    if (error != null && _signUpField(error) == null) ...[
                      const SizedBox(height: 16),
                      Text(
                        step is ConnectEnrol &&
                                error is TixException &&
                                error.kind == TixErrorKind.badCredentials
                            ? l10n.totpWrongCode
                            : errorMessage(l10n, error),
                        key: const Key('connect.error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      if (_ssoRetry(error, optionsOnEveryStep)
                          case final provider?) ...[
                        const SizedBox(height: TixSpace.s2),
                        OutlinedButton.icon(
                          key: const Key('connect.sso.retry'),
                          onPressed: _busy ? null : () => _signInWith(provider),
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.retry),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  SignInOptions get _options {
    final url = _optionsUrl;
    if (url == null) return noSignInOptions;
    return ref.watch(signInOptionsProvider(url)).value ?? noSignInOptions;
  }

  /// The provider to try again after [error] ended a provider sign-in.
  SsoProviderOption? _ssoRetry(Object error, SignInOptions options) {
    if (error is! TixException ||
        ref.read(_provider) is! ConnectForm ||
        !const {
          TixErrorKind.ssoFailed,
          TixErrorKind.ssoStateMismatch,
          TixErrorKind.ssoRejected,
          TixErrorKind.ssoExpired,
          TixErrorKind.ssoInterrupted,
        }.contains(error.kind)) {
      return null;
    }
    return options.appProviders.where((p) => p.key == _ssoLast).firstOrNull;
  }

  List<Widget> _ssoButtons(
    BuildContext context,
    List<SsoProviderOption> providers,
  ) {
    final l10n = context.l10n;
    final waiting = _ssoWaiting;
    return [
      for (final p in providers) ...[
        MergeSemantics(
          child: Semantics(
            hint: l10n.ssoOpensBrowser,
            child: OutlinedButton.icon(
              key: Key('connect.sso.${p.key}'),
              onPressed: _busy ? null : () => _signInWith(p),
              icon: waiting == p.key
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login),
              label: Text(l10n.ssoSignInWith(p.label)),
            ),
          ),
        ),
        const SizedBox(height: TixSpace.s2),
      ],
      if (waiting != null)
        Semantics(
          liveRegion: true,
          child: Row(
            key: const Key('connect.sso.waiting'),
            children: [
              Expanded(child: Text(l10n.ssoWaiting)),
              TextButton(
                key: const Key('connect.sso.cancel'),
                onPressed: () => unawaited(_flow.cancelSso()),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _spinnerOr(String label) => _busy
      ? const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      : Text(label);

  List<Widget> _form(BuildContext context, Instance? saved) {
    final l10n = context.l10n;
    final localEnabled = ref.watch(localInstancesEnabledProvider);
    return [
      if (saved == null) ...[
        const Center(child: TixMark()),
        const SizedBox(height: 24),
        Text(l10n.connectIntro),
        const SizedBox(height: TixSpace.s4),
        _Helped(
          help: HelpButton(
            key: const Key('connect.help.scan'),
            title: l10n.connectScanQr,
            body: l10n.connectScanQrHelp,
          ),
          child: TixButton(
            key: const Key('connect.scanQr'),
            label: l10n.connectScanQr,
            icon: Icons.qr_code_scanner,
            expand: true,
            onPressed: _busy
                ? null
                : () => unawaited(context.push(Routes.pair)),
          ),
        ),
        const SizedBox(height: 24),
        _Helped(
          help: HelpButton(
            key: const Key('connect.help.kind'),
            title: l10n.helpKindTitle,
            body: l10n.helpKindBody,
          ),
          child: SegmentedButton<InstanceKind>(
            key: const Key('connect.kind'),
            segments: [
              ButtonSegment(
                value: InstanceKind.remote,
                label: Text(l10n.instanceRemote),
                icon: const Icon(Icons.cloud_outlined),
              ),
              ButtonSegment(
                value: InstanceKind.local,
                label: Text(l10n.instanceLocal),
                icon: const Icon(Icons.storage_outlined),
                enabled: localEnabled,
              ),
            ],
            selected: {_kind},
            onSelectionChanged: _busy ? null : (s) => _chooseKind(s.first),
          ),
        ),
        if (!localEnabled) ...[
          const SizedBox(height: 8),
          Text(
            l10n.localUnavailableNote,
            key: const Key('connect.localNote'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 24),
      ],
      ...switch (_kind) {
        InstanceKind.remote => _remoteForm(context, saved),
        InstanceKind.local => _localForm(context, saved),
      },
    ];
  }

  List<Widget> _remoteForm(BuildContext context, Instance? saved) {
    final l10n = context.l10n;
    final reauth = _replacing != null && !_replacingToken;
    final signedOut =
        _replacing != null &&
        ref.watch(sessionControllerProvider).value == null;
    final options = _options;
    final providers = options.appProviders;
    final passwords = options.passwordAllowed;
    final offer = reauth ? null : options.signUpOffered;
    final signingUp = _signingUp && offer != null;
    return [
      if (saved == null && _method != ConnectMethod.invite)
        _Helped(
          help: HelpButton(
            key: const Key('connect.help.server'),
            title: l10n.serverUrlLabel,
            body: l10n.helpServerBody,
          ),
          child: TextField(
            key: const Key('connect.url'),
            controller: _url,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            autofillHints: const [AutofillHints.url],
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.serverUrlLabel,
              hintText: l10n.serverUrlHint,
              border: const OutlineInputBorder(),
            ),
          ),
        )
      else if (saved != null)
        Text(saved.baseUrl, key: const Key('connect.instanceUrl')),
      if (saved != null || _method != ConnectMethod.invite)
        const SizedBox(height: 16),
      if (signedOut && _replacingToken) ...[
        Text(
          l10n.tokenRefusedExplained,
          key: const Key('connect.tokenRefused'),
        ),
        const SizedBox(height: TixSpace.s4),
      ] else if (signedOut) ...[
        Text(l10n.signedOutExplained, key: const Key('connect.signedOut')),
        const SizedBox(height: TixSpace.s4),
      ],
      if (!reauth) ...[
        _Helped(
          help: HelpButton(
            key: const Key('connect.help.method'),
            title: l10n.helpMethodTitle,
            body: [
              l10n.helpMethodSignIn,
              l10n.helpMethodToken,
              if (saved == null) l10n.helpMethodInvite,
            ].join('\n\n'),
          ),
          child: SegmentedButton<ConnectMethod>(
            key: const Key('connect.method'),
            segments: [
              ButtonSegment(
                value: ConnectMethod.token,
                label: Text(l10n.methodToken),
                icon: const Icon(Icons.key),
              ),
              ButtonSegment(
                value: ConnectMethod.signIn,
                label: Text(l10n.methodSignIn),
                icon: const Icon(Icons.person_outline),
              ),
              if (saved == null)
                ButtonSegment(
                  value: ConnectMethod.invite,
                  label: Text(l10n.methodInvite),
                  icon: const Icon(Icons.mail_outline),
                ),
            ],
            selected: {_method},
            onSelectionChanged: _busy
                ? null
                : (s) => setState(() {
                    _method = s.first;
                    _error = null;
                  }),
          ),
        ),
        const SizedBox(height: 16),
      ],
      if (_method == ConnectMethod.invite)
        ..._inviteForm(context)
      else if (_method == ConnectMethod.token) ...[
        _Helped(
          help: HelpButton(
            key: const Key('connect.help.token'),
            title: l10n.tokenLabel,
            body: l10n.helpTokenBody,
          ),
          child: _SecretField(
            fieldKey: const Key('connect.token'),
            controller: _token,
            enabled: !_busy,
            label: l10n.tokenLabel,
            helper: l10n.tokenHelp,
            visible: _showSecret,
            onToggle: () => setState(() => _showSecret = !_showSecret),
          ),
        ),
        const SizedBox(height: TixSpace.s2),
        Text(
          l10n.tokenTenantNote,
          key: const Key('connect.tokenTenant'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ] else ...[
        if (providers.isNotEmpty) ...[
          ..._ssoButtons(context, providers),
          if (passwords) ...[
            const SizedBox(height: TixSpace.s2),
            Text(
              l10n.ssoOr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: TixSpace.s4),
          ],
        ] else if (!passwords)
          Text(l10n.ssoPasswordDisabled, key: const Key('connect.noPassword')),
        if (signingUp)
          ..._signUpForm(context, offer)
        else if (passwords) ...[
          _Helped(
            help: HelpButton(
              key: const Key('connect.help.email'),
              title: l10n.emailLabel,
              body: l10n.helpEmailBody,
            ),
            child: TextField(
              key: const Key('connect.email'),
              controller: _email,
              enabled: !_busy,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _Helped(
            help: HelpButton(
              key: const Key('connect.help.password'),
              title: l10n.passwordLabel,
              body: l10n.helpPasswordBody,
            ),
            child: _SecretField(
              fieldKey: const Key('connect.password'),
              controller: _password,
              enabled: !_busy,
              label: l10n.passwordLabel,
              helper: l10n.signInHelp,
              visible: _showSecret,
              onToggle: () => setState(() => _showSecret = !_showSecret),
            ),
          ),
          const SizedBox(height: 8),
          _Helped(
            help: HelpButton(
              key: const Key('connect.help.remember'),
              title: l10n.staySignedIn,
              body: l10n.helpRememberBody,
            ),
            child: SwitchListTile(
              key: const Key('connect.remember'),
              value: _remember,
              onChanged: _busy ? null : (v) => setState(() => _remember = v),
              title: Text(l10n.staySignedIn),
              subtitle: Text(l10n.staySignedInHelp),
            ),
          ),
        ],
      ],
      if (saved == null && _method != ConnectMethod.invite) ...[
        const SizedBox(height: 16),
        _NameField(
          controller: _name,
          enabled: !_busy,
          onSubmitted: _busy ? null : _submitRemote,
        ),
      ],
      if (_method == ConnectMethod.token ||
          (_method == ConnectMethod.signIn && passwords)) ...[
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('connect.submit'),
          onPressed: _busy ? null : _submitRemote,
          child: _spinnerOr(
            _method == ConnectMethod.token
                ? l10n.connectButton
                : signingUp
                ? l10n.signUpSubmit
                : l10n.signInButton,
          ),
        ),
      ],
      if (_method == ConnectMethod.signIn && offer != null) ...[
        const SizedBox(height: TixSpace.s2),
        TextButton(
          key: Key(signingUp ? 'connect.signUpCancel' : 'connect.signUp'),
          onPressed: _busy ? null : _toggleSignUp,
          child: Text(signingUp ? l10n.signUpHaveAccount : l10n.signUpOffer),
        ),
      ],
    ];
  }

  List<Widget> _signUpForm(BuildContext context, SignUpOffer offer) {
    final l10n = context.l10n;
    final role = switch (offer.role) {
      Role.viewer => l10n.roleViewer,
      Role.member => l10n.roleMember,
      _ => null,
    };
    return [
      Text(l10n.signUpIntro, key: const Key('connect.signUpIntro')),
      if (role != null) ...[
        const SizedBox(height: TixSpace.s2),
        Text(
          l10n.signUpRole(role),
          key: const Key('connect.signUpRole'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
      if (offer.domains.isNotEmpty) ...[
        const SizedBox(height: TixSpace.s2),
        Text(
          l10n.signUpDomains(offer.domains.join(', ')),
          key: const Key('connect.signUpDomains'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
      const SizedBox(height: 16),
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.email'),
          title: l10n.emailLabel,
          body: l10n.helpEmailBody,
        ),
        child: TextField(
          key: const Key('connect.email'),
          controller: _email,
          enabled: !_busy,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.emailLabel,
            errorText: _fieldError(context, 'email'),
            errorMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
      const SizedBox(height: 16),
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.handle'),
          title: l10n.signUpHandleLabel,
          body: l10n.helpHandleBody,
        ),
        child: TextField(
          key: const Key('connect.signUpHandle'),
          controller: _handle,
          enabled: !_busy,
          autofillHints: const [AutofillHints.newUsername],
          autocorrect: false,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.signUpHandleLabel,
            helperText: l10n.signUpHandleHelp,
            helperMaxLines: 3,
            errorText: _fieldError(context, 'handle'),
            errorMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        key: const Key('connect.signUpDisplayName'),
        controller: _displayName,
        enabled: !_busy,
        autofillHints: const [AutofillHints.name],
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: l10n.signUpDisplayNameLabel,
          errorText: _fieldError(context, 'display_name'),
          errorMaxLines: 3,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      _SecretField(
        fieldKey: const Key('connect.password'),
        controller: _password,
        enabled: !_busy,
        label: l10n.passwordLabel,
        helper: l10n.signUpPasswordHelp,
        error: _fieldError(context, 'password'),
        visible: _showSecret,
        onToggle: () => setState(() => _showSecret = !_showSecret),
        newPassword: true,
      ),
      const SizedBox(height: 16),
      _SecretField(
        fieldKey: const Key('connect.signUpConfirm'),
        controller: _confirm,
        enabled: !_busy,
        label: l10n.signUpPasswordAgain,
        error: _fieldError(context, 'confirm'),
        visible: _showSecret,
        onToggle: () => setState(() => _showSecret = !_showSecret),
        newPassword: true,
      ),
    ];
  }

  List<Widget> _inviteForm(BuildContext context) {
    final l10n = context.l10n;
    final invite = _invite;
    final preview = invite?.preview;
    final expires = preview?.expiresAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return [
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.invite'),
          title: l10n.inviteLinkLabel,
          body: l10n.helpInviteBody,
        ),
        child: TextField(
          key: const Key('connect.inviteLink'),
          controller: _inviteLink,
          enabled: !_busy,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _busy ? null : _previewInvite(),
          decoration: InputDecoration(
            labelText: l10n.inviteLinkLabel,
            hintText: l10n.inviteLinkHint,
            helperText: l10n.inviteLinkHelp,
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              key: const Key('connect.invitePaste'),
              tooltip: l10n.invitePaste,
              icon: const Icon(Icons.content_paste),
              onPressed: _busy ? null : _pasteInvite,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      if (invite == null || preview == null)
        FilledButton(
          key: const Key('connect.invitePreview'),
          onPressed: _busy ? null : _previewInvite,
          child: _spinnerOr(l10n.inviteCheck),
        )
      else ...[
        Card(
          key: const Key('connect.inviteSummary'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InviteHeadline(
                  tenant: preview.tenantName,
                  host: Uri.parse(invite.link.baseUrl).authority,
                ),
                const SizedBox(height: 4),
                Text(l10n.inviteAs(preview.email)),
                Text(
                  invite.link.baseUrl,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (expires != null)
                  Text(
                    l10n.inviteExpires(
                      DateFormat.yMMMd(locale)
                          .add_Hm()
                          .format(expires.toLocal()),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (preview.existingAccount) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.inviteExistingAccount,
                    key: const Key('connect.inviteExisting'),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!preview.existingAccount) ...[
          TextField(
            key: const Key('connect.inviteDisplayName'),
            controller: _displayName,
            enabled: !_busy,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.inviteDisplayName,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
        ],
        _SecretField(
          fieldKey: const Key('connect.invitePassword'),
          controller: _password,
          enabled: !_busy,
          label: preview.existingAccount
              ? l10n.passwordLabel
              : l10n.inviteNewPassword,
          helper: preview.existingAccount
              ? l10n.inviteExistingPasswordHelp
              : l10n.inviteNewPasswordHelp,
          visible: _showSecret,
          onToggle: () => setState(() => _showSecret = !_showSecret),
        ),
        if (preview.codeRequired) ...[
          const SizedBox(height: 16),
          TextField(
            key: const Key('connect.inviteCode'),
            controller: _code,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.codeLabel,
              helperText: l10n.inviteCodeHelp,
              helperMaxLines: 3,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _NameField(
          controller: _name,
          enabled: !_busy,
          onSubmitted: _busy ? null : _acceptInvite,
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('connect.inviteAccept'),
          onPressed: _busy ? null : _acceptInvite,
          child: _spinnerOr(l10n.inviteAccept),
        ),
      ],
    ];
  }

  List<Widget> _localForm(BuildContext context, Instance? saved) {
    final l10n = context.l10n;
    if (saved != null) {
      return [
        Text(saved.dbPath, key: const Key('connect.instancePath')),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('connect.openSaved'),
          onPressed: _busy
              ? null
              : () => _run(() => _flow.openLocal(instanceId: saved.id)),
          child: _spinnerOr(l10n.localListTenants),
        ),
      ];
    }
    final desktop = ref.watch(filePickingProvider).opensInPlace;
    final inPlace =
        ref.watch(localInPlaceKindProvider).value ?? InPlaceKind.none;
    return [
      Text(desktop ? l10n.localInstanceDesktopIntro : l10n.localIntroImport),
      const SizedBox(height: 16),
      _NameField(controller: _name, enabled: !_busy),
      const SizedBox(height: 24),
      if (!desktop) ...[
        TextField(
          key: const Key('connect.dbName'),
          controller: _dbName,
          enabled: !_busy,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.dbNameLabel,
            helperText: l10n.dbNameHelp,
            suffixText: '.db',
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
      ],
      FilledButton.icon(
        key: const Key('connect.newDb'),
        onPressed: _busy ? null : _newFile,
        icon: const Icon(Icons.add),
        label: Text(desktop ? l10n.localNewFile : l10n.localCreate),
      ),
      if (!desktop) ...[
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('connect.openDb'),
          onPressed: _busy ? null : _openFile,
          icon: const Icon(Icons.file_download_outlined),
          label: Text(l10n.localImportFile),
        ),
      ],
      if (inPlace != InPlaceKind.none) ...[
        const SizedBox(height: 32),
        Text(
          l10n.localInstanceAdvancedTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Text(l10n.localInstanceAdvancedBody),
        const SizedBox(height: 8),
        Text(
          l10n.localInstanceSyncWarning,
          key: const Key('connect.syncWarning'),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('connect.inPlace'),
          onPressed: _busy ? null : () => _openInPlace(inPlace),
          icon: const Icon(Icons.folder_open),
          label: Text(
            inPlace == InPlaceKind.dialogs
                ? l10n.localOpenFile
                : l10n.localInstanceOpenInPlace,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.localOpenInPlace,
          key: const Key('connect.inPlaceNote'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_accessRefused) ...[
          const SizedBox(height: 12),
          Text(
            l10n.localInstancePermissionRefused,
            key: const Key('connect.accessRefused'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('connect.importInstead'),
            onPressed: _busy ? null : _openFile,
            icon: const Icon(Icons.file_download_outlined),
            label: Text(l10n.localInstanceImportInstead),
          ),
        ],
      ],
    ];
  }

  List<Widget> _codeStep(BuildContext context) {
    final l10n = context.l10n;
    return [
      Text(l10n.codeIntro),
      const SizedBox(height: 16),
      TextField(
        key: const Key('connect.code'),
        controller: _code,
        enabled: !_busy,
        autofocus: true,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        autocorrect: false,
        onSubmitted: (_) => _busy ? null : _run(() => _flow.code(_code.text)),
        decoration: InputDecoration(
          labelText: l10n.codeLabel,
          helperText: l10n.codeHelp,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('connect.verify'),
        onPressed: _busy ? null : () => _run(() => _flow.code(_code.text)),
        child: _spinnerOr(l10n.verifyButton),
      ),
    ];
  }

  Future<void> _changePassword() => _run(() async {
    await _flow.changePassword(
      password: _password.text,
      newPassword: _newPassword.text,
      confirm: _confirm.text,
    );
    if (ref.read(_provider) is ConnectPasswordChange) return;
    for (final c in [_password, _newPassword, _confirm]) {
      c.clear();
    }
  });

  List<Widget> _passwordStep(BuildContext context, ConnectPasswordChange step) {
    final l10n = context.l10n;
    return [
      Text(
        l10n.passwordChangeTitle,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      Text(l10n.passwordChangeIntro),
      const SizedBox(height: 8),
      Text(
        l10n.passwordChangeAs(step.draft.email),
        key: const Key('connect.changeAs'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 16),
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.newPassword'),
          title: l10n.passwordChangeTitle,
          body: l10n.helpNewPasswordBody,
        ),
        child: _SecretField(
          fieldKey: const Key('connect.newPassword'),
          controller: _newPassword,
          enabled: !_busy,
          label: l10n.inviteNewPassword,
          helper: l10n.newPasswordHelp,
          visible: _showSecret,
          onToggle: () => setState(() => _showSecret = !_showSecret),
          newPassword: true,
        ),
      ),
      const SizedBox(height: 16),
      _SecretField(
        fieldKey: const Key('connect.confirmPassword'),
        controller: _confirm,
        enabled: !_busy,
        label: l10n.newPasswordAgainLabel,
        visible: _showSecret,
        onToggle: () => setState(() => _showSecret = !_showSecret),
        newPassword: true,
        onSubmitted: _busy ? null : _changePassword,
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('connect.changePassword'),
        onPressed: _busy ? null : _changePassword,
        child: _spinnerOr(l10n.passwordChangeSubmit),
      ),
    ];
  }

  List<Widget> _enrolStep(BuildContext context, ConnectEnrol step) {
    final l10n = context.l10n;
    final enrolment = step.enrolment;
    final uri = Uri.tryParse(enrolment.uri);
    return [
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.secondFactor'),
          title: l10n.enrolTitle,
          body: l10n.helpSecondFactorBody,
        ),
        child: Text(
          l10n.enrolTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: 8),
      Text(l10n.enrolIntro),
      const SizedBox(height: 16),
      OneTimeSecret(
        key: const Key('connect.enrolSecret'),
        heading: l10n.totpSecretHeading,
        note: l10n.totpSecretNote(enrolment.account, enrolment.issuer),
        values: [enrolment.secret],
      ),
      if (uri != null && enrolment.uri.isNotEmpty) ...[
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TixButton.quiet(
            key: const Key('connect.enrolOpenApp'),
            label: l10n.totpOpenApp,
            icon: Icons.open_in_new,
            onPressed: () =>
                unawaited(ref.read(attachmentsProvider).openLink(uri)),
          ),
        ),
      ],
      const SizedBox(height: 16),
      TextField(
        key: const Key('connect.enrolCode'),
        controller: _code,
        enabled: !_busy,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        autocorrect: false,
        onSubmitted: (_) => _busy ? null : _run(() => _flow.code(_code.text)),
        decoration: InputDecoration(
          labelText: l10n.codeLabel,
          helperText: l10n.enrolCodeHelp,
          helperMaxLines: 3,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('connect.enrolConfirm'),
        onPressed: _busy ? null : () => _run(() => _flow.code(_code.text)),
        child: _spinnerOr(l10n.totpConfirm),
      ),
    ];
  }

  List<Widget> _codesStep(BuildContext context, ConnectRecoveryCodes step) {
    final l10n = context.l10n;
    return [
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.recoveryCodes'),
          title: l10n.totpCodesHeading,
          body: l10n.helpRecoveryCodesBody,
        ),
        child: Text(l10n.signInCodesIntro),
      ),
      const SizedBox(height: 16),
      OneTimeSecret(
        key: const Key('connect.recoveryCodes'),
        heading: l10n.totpCodesHeading,
        note: l10n.totpCodesNote,
        values: step.codes,
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('connect.codesSaved'),
        onPressed: _busy ? null : () => _run(_flow.codesSaved),
        child: _spinnerOr(l10n.totpCodesSaved),
      ),
    ];
  }

  List<Widget> _tenantStep(BuildContext context, ConnectTenants step) {
    final l10n = context.l10n;
    final base = Uri.parse(step.draft.baseUrl);
    final here = [
      for (final m in step.memberships)
        if (!m.servedElsewhere(base.host)) m,
    ];
    final elsewhere = [
      for (final m in step.memberships)
        if (m.servedElsewhere(base.host)) m,
    ];
    final chosen = _tenant ?? step.me.tenantKey;
    final selected = here.where((m) => m.tenantKey == chosen).firstOrNull;
    return [
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.tenant'),
          title: l10n.helpTenantTitle,
          body: l10n.helpTenantBody,
        ),
        child: Text(l10n.chooseTenantIntro),
      ),
      const SizedBox(height: 8),
      for (final m in here)
        ListTile(
          key: Key('connect.tenant.${m.tenantKey}'),
          leading: Icon(
            m.tenantKey == chosen
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
          ),
          title: Text(m.tenantName.isEmpty ? m.tenantKey : m.tenantName),
          subtitle: Text('${m.tenantKey} · @${m.handle} · ${m.role}'),
          selected: m.tenantKey == chosen,
          onTap: _busy ? null : () => setState(() => _tenant = m.tenantKey),
        ),
      for (final m in elsewhere)
        _ElsewhereTile(
          membership: m,
          onAdd: () => context.go(
            Routes.addInstanceAt(
              '${base.scheme}://${m.host}',
              email: step.draft.email,
            ),
          ),
        ),
      const SizedBox(height: 8),
      SwitchListTile(
        key: const Key('connect.pin'),
        value: _pinned,
        onChanged: _busy ? null : (v) => setState(() => _pinned = v),
        title: Text(l10n.pinLabel),
        subtitle: Text(_pinned ? l10n.pinOnHelp : l10n.pinOffHelp),
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('connect.openTenant'),
        onPressed: _busy || selected == null
            ? null
            : () => _run(() => _flow.chooseTenant(selected, pinned: _pinned)),
        child: _spinnerOr(l10n.openButton),
      ),
    ];
  }

  List<Widget> _localStep(BuildContext context, LocalTenants step) {
    final l10n = context.l10n;
    return [
      Text(step.dbPath, style: Theme.of(context).textTheme.bodySmall),
      if (step.inPlace)
        SyncFindingsNote(
          findings: step.findings,
          key: const Key('connect.findings'),
        ),
      const SizedBox(height: 16),
      _Helped(
        help: HelpButton(
          key: const Key('connect.help.tenant'),
          title: l10n.helpTenantTitle,
          body: l10n.helpTenantBody,
        ),
        child: Text(l10n.localTenantsIntro),
      ),
      const SizedBox(height: 8),
      for (final TenantRef t in step.tenants)
        ListTile(
          key: Key('connect.localTenant.${t.key}'),
          leading: const Icon(Icons.workspaces_outline),
          title: Text(t.name),
          subtitle: Text(t.key),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : () => _run(() => _flow.openLocalTenant(t)),
        ),
      const SizedBox(height: 24),
      Text(l10n.newTenantTitle, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 12),
      TextField(
        key: const Key('connect.tenantKey'),
        controller: _tenantKey,
        enabled: !_busy,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: l10n.tenantKeyLabel,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('connect.tenantName'),
        controller: _tenantName,
        enabled: !_busy,
        decoration: InputDecoration(
          labelText: l10n.tenantNameLabel,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.tonal(
        key: const Key('connect.createTenant'),
        onPressed: _busy
            ? null
            : () => _run(
                () => _flow.createLocalTenant(
                  key: _tenantKey.text,
                  name: _tenantName.text,
                ),
              ),
        child: _spinnerOr(l10n.createTenantButton),
      ),
    ];
  }
}

class _SecretField extends StatelessWidget {
  const _SecretField({
    required this.fieldKey,
    required this.controller,
    required this.enabled,
    required this.label,
    required this.visible,
    required this.onToggle,
    this.helper,
    this.error,
    this.newPassword = false,
    this.onSubmitted,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final bool enabled;
  final String label;
  final String? helper;
  final String? error;
  final bool visible;
  final VoidCallback onToggle;
  final bool newPassword;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    key: fieldKey,
    controller: controller,
    enabled: enabled,
    obscureText: !visible,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [
      if (newPassword) AutofillHints.newPassword else AutofillHints.password,
    ],
    textInputAction: onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 3,
      errorText: error,
      errorMaxLines: 3,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
        onPressed: onToggle,
      ),
    ),
  );
}

class _NameField extends StatelessWidget {
  const _NameField({
    required this.controller,
    required this.enabled,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final submit = onSubmitted;
    return _Helped(
      help: HelpButton(
        key: const Key('connect.help.name'),
        title: l10n.contextNameLabel,
        body: l10n.helpNameBody,
      ),
      child: TextField(
        key: const Key('connect.name'),
        controller: controller,
        enabled: enabled,
        textInputAction: TextInputAction.done,
        onSubmitted: submit == null ? null : (_) => submit(),
        decoration: InputDecoration(
          labelText: l10n.contextNameLabel,
          helperText: l10n.contextNameHelp,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// [child] with its (i) [help] on the right, at the top so it stays beside
/// a field whose helper text wraps.
class _Helped extends StatelessWidget {
  const _Helped({required this.help, required this.child});

  final HelpButton help;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: child),
      const SizedBox(width: TixSpace.s1),
      Padding(
        padding: const EdgeInsets.only(top: TixSpace.s1),
        child: help,
      ),
    ],
  );
}

class _ElsewhereTile extends StatelessWidget {
  const _ElsewhereTile({required this.membership, required this.onAdd});

  final Membership membership;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = membership;
    return ListTile(
      key: Key('connect.elsewhere.${m.tenantKey}'),
      leading: const Icon(Icons.open_in_new),
      title: Text(m.tenantName.isEmpty ? m.tenantKey : m.tenantName),
      subtitle: Text(l10n.servedAt(m.host)),
      trailing: TextButton(onPressed: onAdd, child: Text(l10n.addAsInstance)),
    );
  }
}

/// The invite preview's headline: "Join Acme on tix.example.com", with the
/// host emphasised. The tenant's name comes from the server and could
/// imitate another host, so only the [host] the password goes to is ever
/// emphasised, wherever the language puts it in the sentence.
class InviteHeadline extends StatelessWidget {
  /// Names [tenant] on [host]; [host] alone when [tenant] is empty.
  const InviteHeadline({required this.tenant, required this.host, super.key});

  /// The tenant's name, as the server gives it.
  final String tenant;

  /// Where the invite link points: host and port.
  final String host;

  static const _tenantMark = '\u0000tenant\u0000';
  static const _hostMark = '\u0000host\u0000';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.titleMedium;
    final template = tenant.isEmpty
        ? l10n.inviteJoinServer(_hostMark)
        : l10n.inviteJoin(_tenantMark, _hostMark);
    final spans = <InlineSpan>[];
    for (final (i, part) in template.split(_hostMark).indexed) {
      if (i > 0) {
        spans.add(
          TextSpan(
            text: host,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.underline,
            ),
          ),
        );
      }
      spans.add(TextSpan(text: part.replaceAll(_tenantMark, tenant)));
    }
    return Text.rich(
      TextSpan(children: spans),
      key: const Key('connect.inviteHeadline'),
      style: style,
    );
  }
}
