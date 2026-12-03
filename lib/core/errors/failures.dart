sealed class Failure implements Exception {
  const Failure(this.message, {this.cause, this.reason});

  final String message;

  final Object? cause;

  final String? reason;

  @override
  String toString() => message;
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message, {this.code, super.cause});

  final String? code;
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.cause});
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.cause, super.reason});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.cause, super.reason});
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode, super.cause});

  final int? statusCode;
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.cause});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.cause, super.reason});
}
