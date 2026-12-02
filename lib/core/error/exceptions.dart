/// Data layer ki exceptions. Repository inhe Failure mein convert karti hai.

class ServerException implements Exception {
  const ServerException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class ParsingException implements Exception {
  const ParsingException([this.message = 'Invalid data received from server']);

  final String message;

  @override
  String toString() => 'ParsingException: $message';
}
