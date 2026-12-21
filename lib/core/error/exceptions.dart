abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NoInternetException extends AppException {
  const NoInternetException([
    super.message =
        'No internet connection. Please check your network and try again.',
  ]);
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException([
    super.message = 'Request timed out. Please try again.',
  ]);
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'Something went wrong while communicating with the server.',
    this.statusCode,
  ]);

  final int? statusCode;
}
