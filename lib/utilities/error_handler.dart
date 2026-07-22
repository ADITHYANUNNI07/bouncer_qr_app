import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/core/core.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class ErrorHandler {
  static AppError handleError(dynamic error, StackTrace stackTrace) {
    // Log the error (you can implement a more sophisticated logging mechanism)
    _logError(error, stackTrace);

    if (error is NetworkError) {
      return AppError(error.message, statusCode: error.statusCode);
    } else if (error is ApiError) {
      return AppError(error.message, statusCode: error.statusCode);
    } else {
      return AppError('An unexpected error occurred: $error', statusCode: 500);
    }
  }

  static void _logError(dynamic error, StackTrace stackTrace) {
    // Implement logging logic here (e.g., send to a logging service)
    AppLog.error('Error logged: $error', stackTrace);
    AppLog.info(error);
  }

  static void showAppError({
    required AppError? appError,
    String? message,
    BuildContext? context,
    ErrorViewType errorViewType = ErrorViewType.dialog,
    bool isNeedToShowError = false,
  }) {
    if (isNeedToShowError || appError is NetworkError) {
      Utility.showAppError(
        message: message ?? appError?.message ?? '',
        errorViewType: errorViewType,
      );
    }
  }
}
