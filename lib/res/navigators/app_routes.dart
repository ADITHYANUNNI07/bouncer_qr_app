part of 'app_pages.dart';

abstract class RoutesPath {
  const RoutesPath._();

  // QR Scanner App Routes
  static const splashScreen = '/splash';
  static const loginScreen = '/${RoutesNames.loginScreen}';
  static const dashboardScreen = '/${RoutesNames.dashboardScreen}';
  static const scannerScreen = '/${RoutesNames.scannerScreen}';
}

abstract class RoutesNames {
  const RoutesNames._();

  // QR Scanner App Route Names
  static const String splashScreen = 'splash';
  static const String loginScreen = 'login';
  static const String dashboardScreen = 'dashboard';
  static const String scannerScreen = 'scanner';
}
