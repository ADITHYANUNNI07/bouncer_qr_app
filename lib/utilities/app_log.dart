import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

/// Class for logging messages in different modes.
class AppLog {
  /// Logs an error message along with stack trace in debug mode.
  AppLog.error(this.message, [this.stackTrace]) {
    if (kDebugMode) {
      log(
        '\x1B[31m[${StringConstants.appName}] - $message\x1B[0m',
        stackTrace: stackTrace,
        name: 'Error',
        level: 1200,
      );
    }
  }

  /// Logs a success message along with stack trace in debug mode.
  AppLog.success(this.message, [this.stackTrace]) {
    if (kDebugMode) {
      log(
        '\x1B[32m[${StringConstants.appName}] - $message\x1B[0m',
        stackTrace: stackTrace,
        name: 'Success',
        level: 800,
      );
    }
  }

  /// Logs an info message along with stack trace in debug mode.
  AppLog.info(this.message, [this.stackTrace]) {
    if (kDebugMode) {
      log(
        '\x1B[33m[${StringConstants.appName}] - $message\x1B[0m',
        stackTrace: stackTrace,
        name: 'Info',
        level: 900,
      );
    }
  }

  ///logs a message, optionally with stack trace, in debug mode.
  AppLog(this.message, [this.stackTrace]) {
    if (kDebugMode) {
      log(
        '\x1B[37m[${StringConstants.appName}] - $message\x1B[0m',
        stackTrace: stackTrace,
        level: 700,
      );
    }
  }
  final dynamic message;
  final StackTrace? stackTrace;
}
