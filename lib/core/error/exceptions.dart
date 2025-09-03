class ServerException implements Exception {
  final String? message;
  const ServerException([this.message]);
}

class LocalDBException implements Exception {
  final String? message;
  const LocalDBException([this.message]);
}
