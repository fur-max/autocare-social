/// Single error type surfaced to the UI. The message is resolved through localisation
/// ([describeError]) so raw server/debug text never reaches the screen.
enum AppErrorKind {
  network,
  timeout,
  unauthenticated,
  forbidden,
  restricted,
  notFound,
  validation,
  conflict,
  rateLimited,
  tooLarge,
  unsupportedFile,
  profileRequired,
  emailNotVerified,
  server,
  // Firebase Auth specific
  emailExists,
  invalidCredentials,
  weakPassword,
  tooManyAttempts,
  userDisabled,
  unknown,
}

class FieldError {
  const FieldError(this.field, this.message);
  final String field;
  final String message;
}

class AppException implements Exception {
  const AppException(this.kind, {this.code, this.fields = const [], this.statusCode});

  final AppErrorKind kind;
  final String? code;
  final List<FieldError> fields;
  final int? statusCode;

  /// Machine-readable detail such as `MILEAGE_DECREASE:28500` or `DUPLICATE_RECORD`.
  String? detailFor(String fieldSuffix) {
    for (final f in fields) {
      if (f.field.endsWith(fieldSuffix)) return f.message;
    }
    return null;
  }

  bool hasDetail(String prefix) => fields.any((f) => f.message.startsWith(prefix));

  @override
  String toString() => 'AppException($kind, code: $code, status: $statusCode)';
}
