/// Base type for recoverable, user-surfaceable errors.
///
/// Data-layer code maps exceptions (Postgrest, auth, network) into one of
/// these so the presentation layer can show a calm, plain-language message in
/// Moneta's voice rather than a raw stack trace.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'We could not verify your account.']);
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Something went wrong on our side. Please try again.',
  ]);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}
