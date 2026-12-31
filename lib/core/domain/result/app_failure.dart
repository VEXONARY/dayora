/// Base sealed failure type for domain/application error handling.
sealed class AppFailure {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType($message)';
}

/// Invalid input, malformed payload, or incompatible data version.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}

/// Requested entity does not exist (e.g. stale widget action target).
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message, {super.cause});
}

/// Conflicting operation (e.g. duplicate apply without confirmation).
final class ConflictFailure extends AppFailure {
  const ConflictFailure(super.message, {super.cause});
}

/// Required OS permission was denied or unavailable.
final class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message, {super.cause});
}

/// Local storage/read/write failure (SQLite, file system, preferences).
final class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.cause});
}

/// Remote network failure (optional backup/sync surfaces only).
final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.cause});
}

/// Authentication/session failure (optional Supabase flows only).
final class AuthFailure extends AppFailure {
  const AuthFailure(super.message, {super.cause});
}
