import '../../l10n/generated/app_localizations.dart';
import 'failures.dart';

/// Resolves a [Failure] to a user-facing, localized message at render time.
///
/// Keeps the domain/data layers locale-agnostic: repositories produce typed
/// [Failure]s (carrying a status code where relevant) and the presentation
/// layer translates them against the active [AppLocalizations].
extension FailureL10n on Failure {
  String localizedMessage(AppLocalizations l10n) {
    final failure = this;
    return switch (failure) {
      NetworkFailure() => l10n.failure_network,
      NotFoundFailure() => l10n.failure_not_found,
      ServerFailure() => _serverMessage(l10n, failure.statusCode),
      CacheFailure() => l10n.failure_unexpected,
      LocationFailure() => l10n.failure_unexpected,
      UnexpectedFailure() => l10n.failure_unexpected,
    };
  }
}

String _serverMessage(AppLocalizations l10n, int? statusCode) {
  return switch (statusCode) {
    400 => l10n.failure_server_400,
    401 => l10n.failure_server_401,
    403 => l10n.failure_server_403,
    404 => l10n.failure_server_404,
    409 => l10n.failure_server_409,
    422 => l10n.failure_server_422,
    429 => l10n.failure_server_429,
    final code when code != null && code >= 500 => l10n.failure_server_500,
    _ => l10n.failure_server_generic,
  };
}
