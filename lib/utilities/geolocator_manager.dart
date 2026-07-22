import 'package:geolocator/geolocator.dart';

class GeolocatorManager {
  /// Get Current Position Method
  Future<Position> getCurrentPosition() async =>
      await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

  /// Check Location Permission
  Future<LocationPermission> checkPermission() async =>
      await Geolocator.checkPermission();

  /// Request Location Permission
  Future<LocationPermission> requestPermission() async =>
      await Geolocator.requestPermission();
}
