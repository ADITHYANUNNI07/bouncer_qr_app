import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class LocationPermissionHandler {
  /// Request location permission on app start (without UI dialogs)
  static Future<bool> requestLocationPermissionOnStart() async {
    try {
      await Geolocator.requestPermission();
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      // Check current permission status
      LocationPermission permission = await Geolocator.checkPermission();

      // If permission is denied, request it
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      // Return true if permission is granted
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      print('Location permission request error: $e');
      return false;
    }
  }

  /// Handle location permission with UI dialogs for user interaction
  static Future<bool> handleLocationPermission(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Utility.showAppDialog(
        message:
            'Location services are disabled. Please enable location services.',
        positiveButtonText: 'Settings',
        onPressPositiveButton: () async {
          await Geolocator.openLocationSettings();
        },
      );
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Utility.showAppDialog(
          message:
              'Location permissions are denied. Please enable location permissions to use this feature.',
          positiveButtonText: 'Settings',
          onPressPositiveButton: () async {
            await Geolocator.openAppSettings();
          },
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Utility.showAppDialog(
        message:
            'Location permissions are permanently denied. Please enable location permissions in settings to use this feature.',
        positiveButtonText: 'Settings',
        onPressPositiveButton: () async {
          await Geolocator.openAppSettings();
        },
      );
      return false;
    }

    return true;
  }

  static Future<Position?> getCurrentLocation(BuildContext context) async {
    try {
      final hasPermission = await handleLocationPermission(context);
      if (!hasPermission) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      Utility.showAppError(
        message: 'Error getting location: ${e.toString()}',
        errorViewType: ErrorViewType.snackBar,
      );
      return null;
    }
  }
}
