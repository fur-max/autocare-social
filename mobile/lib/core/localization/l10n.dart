import 'package:flutter/widgets.dart';

import '../errors/app_exception.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

/// Maps any error to a user-facing, localised sentence. Never shows raw exception text.
String describeError(AppLocalizations l, Object error) {
  if (error is! AppException) return l.errorUnknown;
  final mileageDecrease = error.fields.where((f) => f.message.startsWith('MILEAGE_DECREASE:')).firstOrNull;
  if (mileageDecrease != null) return l.errorMileageDecrease(mileageDecrease.message.split(':').last);
  final inconsistent = error.fields.where((f) => f.message.startsWith('MILEAGE_INCONSISTENT:')).firstOrNull;
  if (inconsistent != null) return l.errorMileageInconsistent(inconsistent.message.split(':').last);
  if (error.hasDetail('DUPLICATE_RECORD')) return l.errorDuplicateRecord;
  if (error.hasDetail('FUTURE_DATE')) return l.errorFutureDate;
  if (error.kind == AppErrorKind.conflict && error.fields.any((f) => f.field.endsWith('username'))) return l.errorUsernameTaken;
  return switch (error.kind) {
    AppErrorKind.network => l.errorNetwork,
    AppErrorKind.timeout => l.errorTimeout,
    AppErrorKind.unauthenticated => l.errorUnauthenticated,
    AppErrorKind.forbidden => l.errorForbidden,
    AppErrorKind.restricted => l.errorRestricted,
    AppErrorKind.notFound => l.errorNotFound,
    AppErrorKind.validation => l.errorValidation,
    AppErrorKind.conflict => l.errorConflict,
    AppErrorKind.rateLimited => l.errorRateLimited,
    AppErrorKind.tooLarge => l.errorTooLarge,
    AppErrorKind.unsupportedFile => l.errorUnsupportedFile,
    AppErrorKind.server => l.errorServer,
    AppErrorKind.emailExists => l.errorEmailExists,
    AppErrorKind.invalidCredentials => l.errorInvalidCredentials,
    AppErrorKind.weakPassword => l.errorWeakPassword,
    AppErrorKind.tooManyAttempts => l.errorTooManyAttempts,
    AppErrorKind.userDisabled => l.errorUserDisabled,
    AppErrorKind.emailNotVerified => l.errorEmailNotVerified,
    AppErrorKind.profileRequired || AppErrorKind.unknown => l.errorUnknown,
  };
}

bool isOfflineError(Object e) => e is AppException && (e.kind == AppErrorKind.network || e.kind == AppErrorKind.timeout);
