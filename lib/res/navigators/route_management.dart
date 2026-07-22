import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bouncer_qr_app/data/models/event_model.dart';
import 'package:bouncer_qr_app/res/res.dart';

/// Route Management Helper Class
/// നാവിഗേഷനായി സഹായകരമായ methods നൽകുന്നു
abstract class RouteManagement {
  RouteManagement._();

  /// Go to a specific route
  /// നിർദ്ദിഷ്ട route ലേക്ക് പോകുക
  static void goTo(BuildContext context, String path, {Object? extra}) {
    context.push(path, extra: extra);
  }

  /// Replace current route with new route
  /// നിലവിലെ route പുതിയ route കൊണ്ട് മാറ്റിസ്ഥാപിക്കുക
  static void goToReplacement(
    BuildContext context,
    String path, {
    Object? extra,
  }) {
    context.pushReplacement(path, extra: extra);
  }

  /// Go back to previous route
  /// മുമ്പത്തെ route ലേക്ക് മടങ്ങുക
  static void goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    }
  }

  /// Go to login screen
  /// Login screen ലേക്ക് പോകുക
  static void goToLogin(BuildContext context) {
    context.pushReplacement(RoutesPath.loginScreen);
  }

  /// Go to dashboard screen
  /// Dashboard screen ലേക്ക് പോകുക
  static void goToDashboard(BuildContext context) {
    context.pushReplacement(RoutesPath.dashboardScreen);
  }

  static void goToEventDetail(BuildContext context, EventModel event) {
    context.push(RoutesPath.eventDetailScreen, extra: event);
  }

  /// Go to scanner screen
  /// Scanner screen ലേക്ക് പോകുക
  static void goToScanner(BuildContext context) {
    context.push(RoutesPath.scannerScreen);
  }

  /// Clear all routes and go to specific route
  /// എല്ലാ routes ഉം clear ചെയ്ത് നിർദ്ദിഷ്ട route ലേക്ക് പോകുക
  static void goToAndClearAll(BuildContext context, String path) {
    context.go(path);
  }
}
