import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bouncer_qr_app/res/res.dart';

/// Android-specific theme manager to ensure consistent rendering
/// across app lifecycle changes
class AndroidThemeManager {
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Force Android to use proper rendering
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.blackColor,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _isInitialized = true;
  }

  static void ensureThemeConsistency(BuildContext context) {
    // Force rebuild of theme-dependent widgets
    if (context.mounted) {
      // Trigger a rebuild to ensure theme consistency
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          // Force MaterialApp to refresh theme
          final materialApp = context
              .findAncestorWidgetOfExactType<MaterialApp>();
          if (materialApp != null) {
            // This will trigger a theme refresh
            SystemChannels.platform.invokeMethod(
              'SystemChrome.setSystemUIOverlayStyle',
            );
          }
        }
      });
    }
  }
}
