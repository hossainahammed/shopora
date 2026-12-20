/// Base exception type for predictable error handling across layers.
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when the device has no active internet connection or DNS fails.
class NoInternetException extends AppException {
  const NoInternetException([
    super.message =
        'No internet connection. Please check your network and try again.',
  ]);
}

/// Thrown when an HTTP request exceeds its timeout threshold.
class RequestTimeoutException extends AppException {
  const RequestTimeoutException([
    super.message = 'Request timed out. Please try again.',
  ]);
}

/// Thrown when the remote server returns a non-success response or invalid data.
class ServerException extends AppException {
  const ServerException([
    super.message = 'Something went wrong while communicating with the server.',
    this.statusCode,
  ]);

  final int? statusCode;
}
