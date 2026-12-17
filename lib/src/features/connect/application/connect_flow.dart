// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/clock/clock.dart';
import 'package:tix_mobile/src/core/config/server_url.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/l10n/durations.dart';
import 'package:tix_mobile/src/core/platform/sso_browser.dart';
import 'package:tix_mobile/src/core/platform/sso_pending.dart';
import 'package:tix_mobile/src/core/session/local.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/local/in_place.dart';
import 'package:tix_mobile/src/data/local/local_engine.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/auth.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/data/models/invite_link.dart';
import 'package:tix_mobile/src/data/models/membership.dart';
import 'package:tix_mobile/src/data/models/pairing_link.dart';
import 'package:tix_mobile/src/data/models/sso.dart';

part 'connect_flow.g.dart';

/// Whether [policy] offers a remembered session longer than an ordinary one.
/// A tix without the policy offers none, and is never sent the request.
bool rememberOffered(SessionPolicy? policy) {
  if (policy == null) return false;
  final kept = parseGoDuration(policy.rememberTtl);
  final ordinary = parseGoDuration(policy.ttl);
  return kept != null && ordinary != null && kept > ordinary;
}

/// The database file name a new local instance starts with.
const defaultLocalDatabase = 'tix';

/// The key a new local tenant starts with.
const defaultLocalTenantKey = 'local';

/// The kind the add-instance screen starts on: this device for a plain
/// first run when local databases are [offered], a server otherwise.
InstanceKind defaultInstanceKind({
  required bool offered,
  required bool firstInstance,
  required bool plain,
}) => offered && firstInstance && plain
    ? InstanceKind.local
    : InstanceKind.remote;

/// The key to suggest for a new tenant beside [tenants], or null when the
/// default is taken.
String? suggestedLocalTenantKey(List<TenantRef> tenants) =>
    tenants.any((t) => t.key == defaultLocalTenantKey)
    ? null
    : defaultLocalTenantKey;

/// What the sign-in step at [url] offers. Provider sign-in is left out
/// where the platform has no external user agent.
@riverpod
Future<SignInOptions> signInOptions(Ref ref, String url) async {
  final baseUrl = normalizeServerUrl(url);
  if (baseUrl == null) return noSignInOptions;
  final browser = ref.watch(ssoBrowserProvider);
  final options = await ref
      .watch(authRepositoryProvider)
      .signInOptions(baseUrl);
  if (await browser.supported()) return options;
  return options.copyWith(appSignIn: false);
}

/// A provider sign-in an earlier run of the app left unfinished, and the
/// redirect that came back while nothing waited for it; either may be gone.
typedef SsoLeftOver = ({PendingSso? pending, Uri? redirect});

/// Where adding an instance or a connection has got to.
@immutable
sealed class ConnectStep {
  const ConnectStep();
}

/// Filling in the form.
final class ConnectForm extends ConnectStep {
  /// The form.
  const ConnectForm();
}

/// A sign-in in progress at [baseUrl].
@immutable
class SignInDraft {
  /// Creates a draft.
  const SignInDraft({
    required this.baseUrl,
    required this.email,
    this.name = '',
    this.replacing,
    this.pinned,
    this.remember = false,
    this.tenant = '',
  });

  /// The server.
  final String baseUrl;

  /// Who is signing in.
  final String email;

  /// The name for a new instance.
  final String name;

  /// The connection a repeated sign-in keeps.
  final String? replacing;

  /// Whether the connection being replaced was pinned.
  final bool? pinned;

  /// Whether the step that completes the sign-in asks to be remembered.
  final bool remember;

  /// The tenant the sign-in is for, when it named one: no tenant is asked
  /// for then.
  final String tenant;
}

/// The server asked for a second factor code.
final class ConnectCode extends ConnectStep {
  /// Asks for a code for [ticket], or for switching to [tenant] in [session].
  const ConnectCode(
    this.draft, {
    this.ticket = '',
    this.tenant = '',
    this.session = '',
    this.pinned = false,
  });

  /// The sign-in.
  final SignInDraft draft;

  /// The login challenge's ticket, empty when a switch asked.
  final String ticket;

  /// The tenant a switch is moving to.
  final String tenant;

  /// The session being switched.
  final String session;

  /// Whether to pin once switched.
  final bool pinned;
}

/// The account must choose a new password before the sign-in goes on.
final class ConnectPasswordChange extends ConnectStep {
  /// Asks for a new password for [draft]'s account.
  const ConnectPasswordChange(this.draft);

  /// The sign-in.
  final SignInDraft draft;
}

/// The tenant requires a second factor the account lacks: [enrolment] goes
/// into an authenticator, and its code completes the challenge [ticket].
final class ConnectEnrol extends ConnectStep {
  /// Sets up [enrolment] for [ticket].
  const ConnectEnrol(
    this.draft, {
    required this.ticket,
    required this.enrolment,
  });

  /// The sign-in.
  final SignInDraft draft;

  /// The login challenge's ticket.
  final String ticket;

  /// The secret to add, shown only on this step.
  final TOTPEnrolment enrolment;
}

/// Signed in by enrolling: [codes] are shown once, and the sign-in goes on
/// with [session] only once the person has saved them.
final class ConnectRecoveryCodes extends ConnectStep {
  /// Shows [codes] before going on with [session].
  const ConnectRecoveryCodes(
    this.draft, {
    required this.session,
    required this.codes,
  });

  /// The sign-in.
  final SignInDraft draft;

  /// The session the enrolment completed.
  final AuthSession session;

  /// The recovery codes, never stored.
  final List<String> codes;
}

/// Signed in; the person chooses a tenant and whether to pin it.
final class ConnectTenants extends ConnectStep {
  /// Offers [me]'s memberships.
  const ConnectTenants(this.draft, {required this.session, required this.me});

  /// The sign-in.
  final SignInDraft draft;

  /// The session as signed in.
  final String session;

  /// Who signed in, with their memberships.
  final Actor me;

  /// The tenants [me] belongs to.
  List<Membership> get memberships => [
    for (final m in me.memberships) Membership.fromAccount(m),
  ];
}

/// A local database is open; the person picks or creates a tenant.
final class LocalTenants extends ConnectStep {
  /// Offers the [tenants] of [dbPath], served by [handle].
  const LocalTenants({
    required this.dbPath,
    required this.handle,
    required this.tenants,
    this.name = '',
    this.inPlace = false,
    this.bookmark = '',
    this.findings = SyncFindings.none,
  });

  /// The database file.
  final String dbPath;

  /// Whether the file is used where it is.
  final bool inPlace;

  /// The bookmark of the file's folder, on iOS and macOS.
  final String bookmark;

  /// Conflict copies and a leftover log found next to a file used in place.
  final SyncFindings findings;

  /// The engine serving it.
  final LocalHandle handle;

  /// Its tenants.
  final List<TenantRef> tenants;

  /// The name for the instance.
  final String name;
}

/// Saved and active.
final class ConnectDone extends ConnectStep {
  /// Done.
  const ConnectDone();
}

/// The connect flow a pairing's sign-in goes on in, when it asks for a
/// second factor or more.
const pairingFlowKey = 'pairing';

/// Adding an instance or a connection, one step at a time; one flow per
/// connect screen, named by [key].
@riverpod
class ConnectFlow extends _$ConnectFlow {
  LocalHandle? _pending;
  Instance? _pendingAccess;
  int _ssoRun = 0;

  @override
  ConnectStep build(String key) {
    final engines = ref.read(localEnginesProvider);
    ref.onDispose(() => unawaited(_release(engines)));
    return const ConnectForm();
  }

  /// Stops an engine opened only for this flow and ends its file access.
  Future<void> _release(LocalEngines engines) async {
    final pending = _pending;
    final access = _pendingAccess;
    _pending = null;
    _pendingAccess = null;
    if (pending != null) await engines.engine.stop(pending);
    if (access != null) await engines.access.close(access);
  }

  /// Back to the form, stopping an engine opened only for this flow.
  Future<void> restart() async {
    await _release(ref.read(localEnginesProvider));
    state = const ConnectForm();
  }

  /// Connects with an API token, in place of the connection [replacing]
  /// when given.
  Future<void> token({
    required String url,
    required String token,
    String name = '',
    String? instanceId,
    String? replacing,
  }) async {
    await ref
        .read(sessionControllerProvider.notifier)
        .connect(
          url: url,
          token: token,
          name: name,
          instanceId: instanceId,
          replacing: replacing,
        );
    state = const ConnectDone();
  }

  /// Signs in with [email] and [password], at [url] or at the instance of
  /// [instanceId] or of the connection [replacing]. With [remember] it asks
  /// for a remembered session where the server offers one.
  Future<void> signIn({
    required String url,
    required String email,
    required String password,
    String name = '',
    String? instanceId,
    String? replacing,
    bool remember = false,
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final auth = ref.read(authRepositoryProvider);
    final old = replacing == null ? null : repo.connection(replacing);
    final instance = repo.instance(old?.instanceId ?? instanceId ?? '');
    final baseUrl = await auth.checkServer(instance?.baseUrl ?? url);
    final keep = remember && rememberOffered(await auth.sessionPolicy(baseUrl));
    final result = await auth.login(
      baseUrl,
      email: email,
      password: password,
      remember: keep,
    );
    await _signedIn(
      SignInDraft(
        baseUrl: baseUrl,
        email: email.trim(),
        name: name,
        replacing: old?.id,
        pinned: old?.pinned,
        remember: keep,
      ),
      result,
    );
  }

  /// Creates an account at [url], or at the instance of [instanceId], and
  /// signs in with it as [signIn] would. tix signs no one in on sign-up and
  /// answers alike whether the address was free, so a failure of that
  /// sign-in becomes [TixErrorKind.signedUpNotSignedIn], carrying the
  /// server's message and the address in its `email` detail.
  Future<void> signUp({
    required String url,
    required String email,
    required String password,
    required String confirm,
    String handle = '',
    String displayName = '',
    String name = '',
    String? instanceId,
    bool remember = false,
  }) async {
    if (password.isNotEmpty && password != confirm) {
      throw const TixException(TixErrorKind.passwordMismatch);
    }
    final auth = ref.read(authRepositoryProvider);
    final instance = ref
        .read(instancesRepositoryProvider)
        .instance(instanceId ?? '');
    final baseUrl = await auth.checkServer(instance?.baseUrl ?? url);
    final receipt = await auth.signUp(
      baseUrl,
      email: email,
      password: password,
      handle: handle,
      displayName: displayName,
    );
    final address = receipt.email.isEmpty ? email.trim() : receipt.email;
    try {
      await signIn(
        url: baseUrl,
        email: address,
        password: password,
        name: name,
        instanceId: instanceId,
        remember: remember,
      );
    } on TixException catch (e) {
      throw TixException(
        TixErrorKind.signedUpNotSignedIn,
        message: receipt.message,
        details: {'email': address},
        cause: e,
      );
    }
  }

  /// Signs in through [provider] in the system browser, at [url] or at the
  /// instance of [instanceId] or of the connection [replacing], and saves it
  /// as a password sign-in would. Returns quietly when the person cancels
  /// here or closes the browser. The attempt is kept in secure storage while
  /// the browser is open, for [resumeSso] after a restart.
  Future<void> sso({
    required String url,
    required String provider,
    String name = '',
    String? instanceId,
    String? replacing,
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final auth = ref.read(authRepositoryProvider);
    final old = replacing == null ? null : repo.connection(replacing);
    final instance = repo.instance(old?.instanceId ?? instanceId ?? '');
    final run = ++_ssoRun;
    final baseUrl = await auth.checkServer(instance?.baseUrl ?? url);
    if (run != _ssoRun) return;
    final attempt = auth.startSso(baseUrl, provider);
    final pending = ref.read(pendingSsoProvider);
    await pending.save(
      PendingSso(
        attempt: attempt,
        startedAt: ref.read(clockProvider)(),
        name: name,
        instanceId: instanceId,
        replacing: replacing,
      ),
    );
    try {
      if (run != _ssoRun) return;
      final redirect = await ref.read(ssoBrowserProvider).authenticate(attempt);
      if (redirect == null || run != _ssoRun) return;
      await _finishSso(
        run,
        attempt,
        redirect,
        SignInDraft(
          baseUrl: baseUrl,
          email: old?.email ?? '',
          name: name,
          replacing: old?.id,
          pinned: old?.pinned,
        ),
      );
    } finally {
      await pending.clear(attempt.state);
    }
  }

  /// The provider sign-in an earlier run of the app left in the browser,
  /// with the redirect that came back for it; null when neither is there
  /// or this run has a sign-in of its own under way.
  Future<SsoLeftOver?> leftOverSso() async {
    final store = ref.read(pendingSsoProvider);
    if (store.live) return null;
    final pending = await store.take();
    final redirect = await ref.read(ssoBrowserProvider).leftOver();
    if (pending == null && redirect == null) return null;
    return (pending: pending, redirect: redirect);
  }

  /// Finishes [left] when its redirect carries the kept attempt's state, as
  /// [sso] would have; says the sign-in was interrupted otherwise.
  Future<void> resumeSso(SsoLeftOver left) async {
    final (:pending, :redirect) = left;
    if (pending == null ||
        redirect == null ||
        ssoStateOf(redirect) != pending.attempt.state) {
      throw const TixException(TixErrorKind.ssoInterrupted);
    }
    final replacing = pending.replacing;
    final old = replacing == null
        ? null
        : ref.read(instancesRepositoryProvider).connection(replacing);
    await _finishSso(
      ++_ssoRun,
      pending.attempt,
      redirect,
      SignInDraft(
        baseUrl: pending.attempt.baseUrl,
        email: old?.email ?? '',
        name: pending.name,
        replacing: old?.id,
        pinned: old?.pinned,
      ),
    );
  }

  Future<void> _finishSso(
    int run,
    SsoAttempt attempt,
    Uri redirect,
    SignInDraft draft,
  ) async {
    final result = await ref
        .read(authRepositoryProvider)
        .finishSso(attempt, redirect);
    if (run != _ssoRun) return;
    await _signedIn(draft, result);
  }

  /// Gives up on the provider sign-in waiting in the browser, or on the
  /// exchange of its code.
  Future<void> cancelSso() async {
    _ssoRun++;
    await ref.read(ssoBrowserProvider).cancel();
  }

  /// Reads the invite link in [text] and what it admits to.
  Future<({InviteLink link, InvitePreview preview})> previewInvite(
    String text,
  ) async {
    final link = InviteLink.parse(text);
    if (link == null) throw const TixException(TixErrorKind.badInviteLink);
    final auth = ref.read(authRepositoryProvider);
    await auth.checkServer(link.baseUrl);
    return (link: link, preview: await auth.previewInvite(link));
  }

  /// Accepts the invite [link] for [email] and saves the sign-in it
  /// starts, adding the server as an instance when it is new.
  Future<void> acceptInvite(
    InviteLink link, {
    required String email,
    required String password,
    String displayName = '',
    String code = '',
    String name = '',
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .acceptInvite(
          link,
          password: password,
          displayName: displayName,
          code: code,
        );
    await _signedIn(
      SignInDraft(baseUrl: link.baseUrl, email: email, name: name),
      result,
    );
  }

  /// Redeems the pairing [link], confirmed by the person, and saves what
  /// it gives: an API token as the token form saves one, or a sign-in in
  /// the link's tenant, through any second factor step it asks for.
  Future<void> pair(PairingLink link) async {
    final paired = await ref.read(authRepositoryProvider).redeemPairing(link);
    if (paired.mintedToken.isNotEmpty) {
      await ref
          .read(sessionControllerProvider.notifier)
          .connect(url: link.baseUrl, token: paired.mintedToken);
      state = const ConnectDone();
      return;
    }
    await _signedIn(
      SignInDraft(
        baseUrl: link.baseUrl,
        email: '',
        pinned: true,
        tenant: paired.tenantKey.isEmpty ? link.tenant : paired.tenantKey,
      ),
      paired.signIn,
    );
  }

  /// Answers a required password change with [newPassword], typed again as
  /// [confirm], sending the [password] the sign-in began with once more.
  /// tix decides whether the new one will do; only the match is checked
  /// here, because tix never sees [confirm].
  Future<void> changePassword({
    required String password,
    required String newPassword,
    required String confirm,
  }) async {
    final step = state;
    if (step is! ConnectPasswordChange) return;
    if (newPassword.isEmpty) {
      throw const TixException(TixErrorKind.newPasswordRequired);
    }
    if (newPassword != confirm) {
      throw const TixException(TixErrorKind.passwordMismatch);
    }
    final result = await ref
        .read(authRepositoryProvider)
        .login(
          step.draft.baseUrl,
          email: step.draft.email,
          password: password,
          newPassword: newPassword,
          remember: step.draft.remember,
        );
    await _signedIn(step.draft, result);
  }

  /// Goes on with the sign-in once its recovery codes are saved.
  Future<void> codesSaved() async {
    final step = state;
    if (step is! ConnectRecoveryCodes) return;
    await _signedIn(step.draft, LoginResult(session: step.session));
  }

  /// Sends the second factor [code] the server asked for, or the first code
  /// of an enrolment.
  Future<void> code(String code) async {
    final step = state;
    if (step is ConnectEnrol) {
      final result = await ref
          .read(authRepositoryProvider)
          .loginCode(
            step.draft.baseUrl,
            ticket: step.ticket,
            code: code,
            remember: step.draft.remember,
          );
      await _signedIn(step.draft, result);
      return;
    }
    if (step is! ConnectCode) return;
    if (step.ticket.isNotEmpty) {
      final result = await ref
          .read(authRepositoryProvider)
          .loginCode(
            step.draft.baseUrl,
            ticket: step.ticket,
            code: code,
            remember: step.draft.remember,
          );
      await _signedIn(step.draft, result);
      return;
    }
    if (code.trim().isEmpty) {
      throw const TixException(TixErrorKind.codeRequired);
    }
    await _switchAndSave(
      step.draft,
      session: step.session,
      tenant: step.tenant,
      pinned: step.pinned,
      code: code,
    );
  }

  /// Opens [tenant], pinned to it or switchable.
  Future<void> chooseTenant(Membership tenant, {required bool pinned}) async {
    final step = state;
    if (step is! ConnectTenants) return;
    if (tenant.tenantKey == step.me.tenantKey) {
      await _save(step.draft, step.session, step.me, pinned: pinned);
      return;
    }
    await _switchAndSave(
      step.draft,
      session: step.session,
      tenant: tenant.tenantKey,
      pinned: pinned,
    );
  }

  Future<void> _signedIn(SignInDraft draft, LoginResult result) async {
    final session = result.session;
    if (session == null) {
      final challenge = result.challenge;
      final enrolment = challenge?.enrolment;
      state = switch (challenge?.kind) {
        TOTPChallengeKind.passwordChange => ConnectPasswordChange(draft),
        TOTPChallengeKind.enrol when enrolment != null => ConnectEnrol(
          draft,
          ticket: challenge!.ticket,
          enrolment: enrolment,
        ),
        _ => ConnectCode(draft, ticket: challenge?.ticket ?? ''),
      };
      return;
    }
    if (result.recoveryCodes.isNotEmpty) {
      state = ConnectRecoveryCodes(
        draft,
        session: session,
        codes: result.recoveryCodes,
      );
      return;
    }
    final me = await ref
        .read(authRepositoryProvider)
        .whoami(draft.baseUrl, SessionCredential(session.token));
    if (me.memberships.length > 1 && draft.tenant.isEmpty) {
      state = ConnectTenants(draft, session: session.token, me: me);
      return;
    }
    await _save(draft, session.token, me, pinned: draft.pinned ?? true);
  }

  Future<void> _switchAndSave(
    SignInDraft draft, {
    required String session,
    required String tenant,
    required bool pinned,
    String? code,
  }) async {
    final auth = ref.read(authRepositoryProvider);
    final result = await auth.switchTenant(
      draft.baseUrl,
      session: session,
      tenant: tenant,
      code: code,
    );
    final next = result.session;
    if (next == null) {
      state = ConnectCode(
        draft,
        tenant: tenant,
        session: session,
        pinned: pinned,
      );
      return;
    }
    final me = await auth.whoami(draft.baseUrl, SessionCredential(next.token));
    await _save(draft, next.token, me, pinned: pinned);
  }

  Future<void> _save(
    SignInDraft draft,
    String session,
    Actor me, {
    required bool pinned,
  }) async {
    await ref
        .read(sessionControllerProvider.notifier)
        .saveSignIn(
          baseUrl: draft.baseUrl,
          email: draft.email.isEmpty ? me.email : draft.email,
          session: session,
          me: me,
          pinned: pinned,
          name: draft.name,
          replacing: draft.replacing,
        );
    state = const ConnectDone();
  }

  /// Opens the database at [path], creating it when [create], and lists its
  /// tenants. With [instanceId] it opens that saved local instance. A file
  /// used [inPlace] is reached through [bookmark] where one is needed and
  /// checked first: one SQLite cannot use safely is refused.
  Future<void> openLocal({
    String path = '',
    bool create = false,
    String name = '',
    String? instanceId,
    bool inPlace = false,
    String bookmark = '',
  }) async {
    final engines = ref.read(localEnginesProvider);
    final saved = ref
        .read(instancesRepositoryProvider)
        .instance(instanceId ?? '');
    if (saved != null) {
      final handle = await engines.ensure(saved);
      final tenants = await engines.engine.tenants(handle);
      final status = engines.statuses[saved.id];
      state = LocalTenants(
        dbPath: status?.dbPath ?? saved.dbPath,
        handle: handle,
        tenants: tenants,
        name: saved.name,
        inPlace: saved.inPlace,
        findings: status?.findings ?? SyncFindings.none,
      );
      return;
    }
    await _release(engines);
    var dbPath = path;
    var found = SyncFindings.none;
    if (inPlace) {
      final pending = Instance(
        id: '',
        name: name,
        kind: InstanceKind.local,
        dbPath: path,
        inPlace: true,
        bookmark: bookmark,
        createdAt: DateTime.now(),
      );
      final grant = await engines.access.open(pending);
      _pendingAccess = pending.copyWith(dbPath: grant.dbPath);
      dbPath = grant.dbPath;
      await engines.access.checkUsable(dbPath, create: create);
      found = await engines.access.findings(dbPath);
    }
    final handle = await engines.engine.start(
      dbPath: dbPath,
      initIfMissing: create,
    );
    _pending = handle;
    final tenants = await engines.engine.tenants(handle);
    state = LocalTenants(
      dbPath: dbPath,
      handle: handle,
      tenants: tenants,
      name: name,
      inPlace: inPlace,
      bookmark: bookmark,
      findings: found,
    );
  }

  /// Mints a token for [tenant] of the open database and saves it.
  Future<void> openLocalTenant(TenantRef tenant) async {
    final step = state;
    if (step is! LocalTenants) return;
    final engine = ref.read(localEnginesProvider).engine;
    final token = await engine.token(
      step.handle,
      tenant: tenant.key,
      name: 'tix-mobile',
    );
    await ref
        .read(sessionControllerProvider.notifier)
        .saveLocal(
          dbPath: step.dbPath,
          handle: step.handle,
          tenant: tenant,
          token: token,
          name: step.name,
          inPlace: step.inPlace,
          bookmark: step.bookmark,
          found: step.findings,
        );
    _pending = null;
    _pendingAccess = null;
    state = const ConnectDone();
  }

  /// Creates the tenant [key] named [name] in the open database and opens it.
  Future<void> createLocalTenant({
    required String key,
    String name = '',
  }) async {
    final step = state;
    if (step is! LocalTenants) return;
    if (key.trim().isEmpty) {
      throw const TixException(TixErrorKind.tenantRequired);
    }
    final tenant = await ref
        .read(localEnginesProvider)
        .engine
        .createTenant(step.handle, key: key.trim(), name: name.trim());
    await openLocalTenant(tenant);
  }
}
