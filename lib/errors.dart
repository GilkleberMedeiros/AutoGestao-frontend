class AppError implements Exception {
  final String message;

  const AppError(this.message);

  @override
  String toString() {
    return "AppError: $message";
  }
}

class AuthError extends AppError {
  const AuthError(super.message);

  @override
  String toString() {
    return "AuthError: $message";
  }
}

class ServerError extends AppError {
  const ServerError(super.message);

  @override
  String toString() {
    return "ServerError: $message";
  }
}

class UnauthenticatedError extends AuthError {
  const UnauthenticatedError(super.message);

  @override
  String toString() {
    return "UnauthenticatedError: $message";
  }
}

class InvalidCredentialsError extends AuthError {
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

class AuthTokensNotFoundError extends AuthError {
  const AuthTokensNotFoundError(super.message);

  @override
  String toString() {
    return "AuthTokensNotFoundError: $message";
  }
}
