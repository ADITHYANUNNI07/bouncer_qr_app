class FcmTokenValidator {
  static final RegExp _fcmTokenRegex = RegExp(r'^[a-zA-Z0-9-_.~%]{1,900}$');

  /// Validates if the FCM token format is correct
  /// Returns true if valid, false otherwise
  static bool isValidFcmToken(String? fcmToken) {
    if (fcmToken == null || fcmToken.isEmpty) {
      return false;
    }

    return _fcmTokenRegex.hasMatch(fcmToken);
  }

  /// Validates FCM token and returns error message if invalid
  /// Returns null if valid, error message if invalid
  static String? validateFcmToken(String? fcmToken) {
    if (fcmToken == null) {
      return 'FCM token cannot be null';
    }

    if (fcmToken.isEmpty) {
      return 'FCM token cannot be empty';
    }

    if (fcmToken.length > 900) {
      return 'FCM token length cannot exceed 900 characters';
    }

    if (!_fcmTokenRegex.hasMatch(fcmToken)) {
      return 'FCM token contains invalid characters. Only alphanumeric, hyphens, underscores, dots, tildes, and percent signs are allowed';
    }

    return null; // Valid
  }

  /// Sanitizes FCM token by removing invalid characters
  /// Returns sanitized token or null if token is completely invalid
  static String? sanitizeFcmToken(String? fcmToken) {
    if (fcmToken == null || fcmToken.isEmpty) {
      return null;
    }

    // Remove invalid characters (keep only alphanumeric, hyphens, underscores, dots, tildes, and percent signs)
    final sanitized = fcmToken.replaceAll(RegExp(r'[^a-zA-Z0-9-_.~%]'), '');

    // Check if sanitized token is valid
    if (sanitized.isNotEmpty && sanitized.length <= 900) {
      // If the token was modified, log it for debugging
      if (sanitized != fcmToken) {
        print('🔧 FCM Token sanitized: "$fcmToken" -> "$sanitized"');
      }
      return sanitized;
    }

    return null;
  }
}
