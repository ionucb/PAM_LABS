/// Exceptii tehnice aruncate doar in stratul Data.
/// Repository-ul le prinde si le transforma in `Failure`.
library;

class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class ServerException implements Exception {
  const ServerException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class ParsingException implements Exception {
  const ParsingException(this.message);

  final String message;

  @override
  String toString() => 'ParsingException: $message';
}
