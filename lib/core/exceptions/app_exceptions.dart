class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

class MyFirebaseException extends AppException {
  MyFirebaseException({required String message}) : super(message);
}

class NotFoundException extends AppException {
  NotFoundException(String message) : super(message);
}

class NetworkException extends AppException {
  NetworkException(String message) : super(message);
}

class DuplicateException extends AppException {
  DuplicateException(String message) : super(message);
}