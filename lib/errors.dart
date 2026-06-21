class AppError implements Exception {
  final String message;

  const AppError(this.message);

  @override
  String toString() {
    return "AppError: $message";
  }
}

class InvalidCredentialsError extends AppError {
  const InvalidCredentialsError(super.message);

  @override
  String toString() {
    return "InvalidCredentialsError: $message";
  }
}

class UserAlreadyCreatedError extends AppError {
  const UserAlreadyCreatedError(super.message);

  @override
  String toString() {
    return "UserAlreadyCreatedError: $message";
  }
}

class AuthTokensNotFoundError extends AppError {
  const AuthTokensNotFoundError(super.message);

  @override
  String toString() {
    return "AuthTokensNotFoundError: $message";
  }
}
