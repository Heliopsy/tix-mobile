// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/widgets.dart';
import 'package:tix_mobile/l10n/generated/app_localizations.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/models/dependency.dart';

export 'package:tix_mobile/l10n/generated/app_localizations.dart';

/// Short access to the app's strings.
extension L10nContext on BuildContext {
  /// The strings for this context's locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The first of [preferred] the app speaks, by language, or English when it
/// speaks none of them.
Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final p in preferred ?? const <Locale>[]) {
    for (final s in supported) {
      if (s.languageCode == p.languageCode) return s;
    }
  }
  return const Locale('en');
}

/// What to say when a move finished a task that still waits on open work,
/// worded as tix's CLI and web say it.
String stillWaitsMessage(AppLocalizations l10n, StillWaiting waits) =>
    l10n.taskStillWaits(waits.ref, waits.status, waits.openList);

/// [errorMessage], with the server's own words added where the kind's
/// text leaves them out: what a form shows above itself after a refusal.
String errorDetail(AppLocalizations l10n, Object error) {
  final text = errorMessage(l10n, error);
  if (error is! TixException || error.message.isEmpty) return text;
  return text.contains(error.message) ? text : '$text ${error.message}';
}

/// What to tell a person about [error].
String errorMessage(AppLocalizations l10n, Object error) {
  if (error is! TixException) return l10n.errorUnknown;
  final message = error.message;
  return switch (error.kind) {
    TixErrorKind.invalid =>
      message.isEmpty ? l10n.errorUnknown : l10n.errorInvalid(message),
    TixErrorKind.unauthenticated => l10n.errorUnauthenticated,
    TixErrorKind.forbidden => l10n.errorForbidden,
    TixErrorKind.notFound when error.task != null => l10n.errorTaskGone(
      error.task!,
    ),
    TixErrorKind.notFound when error.project != null => l10n.errorProjectGone(
      error.project!,
    ),
    TixErrorKind.notFound || TixErrorKind.noTaskAvailable =>
      message.isEmpty ? l10n.errorNotFound : '${l10n.errorNotFound} $message',
    TixErrorKind.conflict || TixErrorKind.leaseExpired => l10n.errorConflict,
    TixErrorKind.preconditionFailed =>
      message.isEmpty ? l10n.errorUnknown : l10n.errorPrecondition(message),
    TixErrorKind.upstream || TixErrorKind.internal =>
      error.requestId == null
          ? l10n.errorServer
          : '${l10n.errorServer} ${l10n.errorRequestId(error.requestId!)}',
    TixErrorKind.network => l10n.errorNetwork,
    TixErrorKind.timeout => l10n.errorTimeout,
    TixErrorKind.notTix => l10n.errorNotTix,
    TixErrorKind.badUrl => l10n.errorBadUrl,
    TixErrorKind.tokenRequired => l10n.errorTokenRequired,
    TixErrorKind.badCredentials => l10n.errorBadCredentials,
    TixErrorKind.emailRequired => l10n.errorEmailRequired,
    TixErrorKind.passwordRequired => l10n.errorPasswordRequired,
    TixErrorKind.codeRequired => l10n.errorCodeRequired,
    TixErrorKind.secondFactorSetup => l10n.errorSecondFactorSetup,
    TixErrorKind.newPasswordRequired => l10n.errorNewPasswordRequired,
    TixErrorKind.passwordMismatch => l10n.errorPasswordMismatch,
    TixErrorKind.tenantRequired => l10n.errorTenantRequired,
    TixErrorKind.engineUnavailable => l10n.errorEngineUnavailable,
    TixErrorKind.localNotUsable => switch (error.details['reason']) {
      'folderNotWritable' => l10n.localInstanceErrorFolder,
      'notLockable' => l10n.localInstanceErrorLock,
      'notDownloaded' => l10n.localInstanceErrorNotDownloaded,
      _ => l10n.localInstanceErrorNotDatabase,
    },
    TixErrorKind.localAccessDenied => l10n.localInstanceErrorAccess,
    TixErrorKind.badInviteLink => l10n.errorBadInviteLink,
    TixErrorKind.secretStorageUnavailable => l10n.errorSecretStorage,
    TixErrorKind.ssoFailed => l10n.errorSsoFailed,
    TixErrorKind.ssoStateMismatch => l10n.errorSsoStateMismatch,
    TixErrorKind.ssoRejected => l10n.errorSsoRejected,
    TixErrorKind.ssoNotLinked => l10n.errorSsoNotLinked,
    TixErrorKind.ssoDenied => l10n.errorSsoDenied,
    TixErrorKind.ssoExpired => l10n.errorSsoExpired,
    TixErrorKind.ssoInterrupted => l10n.errorSsoInterrupted,
    TixErrorKind.ssoNoHandler => l10n.errorSsoNoHandler,
    TixErrorKind.badPairingLink => l10n.errorBadPairingLink,
    TixErrorKind.pairingVersion => l10n.errorPairingVersion,
    TixErrorKind.pairingRefused =>
      message.isEmpty
          ? l10n.errorPairingRefused
          : '${l10n.errorPairingRefused} $message',
    TixErrorKind.pairingUnsupported => l10n.errorPairingUnsupported,
    TixErrorKind.rateLimited =>
      message.isEmpty
          ? l10n.errorRateLimited
          : '${l10n.errorRateLimited} $message',
    TixErrorKind.signUpFailed => _withCause(
      l10n,
      l10n.errorSignUpFailed,
      error.cause,
    ),
    TixErrorKind.signedUpNotSignedIn => _withCause(
      l10n,
      [
        l10n.errorSignedUpNotSignedIn,
        if (message.isNotEmpty) message,
      ].join(' '),
      error.cause,
    ),
    TixErrorKind.unknown =>
      message.isEmpty ? l10n.errorUnknown : '${l10n.errorUnknown} $message',
  };
}

/// [headline], then what [cause] says when it is a failure the app explains.
String _withCause(AppLocalizations l10n, String headline, Object? cause) =>
    cause is TixException ? '$headline ${errorDetail(l10n, cause)}' : headline;
