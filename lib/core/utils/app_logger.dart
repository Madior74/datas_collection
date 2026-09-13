import 'package:flutter/material.dart';

class AppLogger {
  static void e(String message, [Object? error, StackTrace? stackTrace]) {
    debugPrint('[ERROR] $message\nError: $error\nStackTrace: $stackTrace');
  }
  static void i(String message) {
    debugPrint('[INFO] $message');
  }
}
