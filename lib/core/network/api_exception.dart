sealed class ApiException implements Exception {
  const ApiException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException(super.message, [super.cause]);
}

class ServerException extends ApiException {
  const ServerException(super.message, [super.cause]);
}

class DataParsingException extends ApiException {
  const DataParsingException(super.message, [super.cause]);
}

class UnexpectedException extends ApiException {
  const UnexpectedException(super.message, [super.cause]);
}
