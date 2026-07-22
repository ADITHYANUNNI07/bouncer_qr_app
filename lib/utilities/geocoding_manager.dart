import 'package:geocoding/geocoding.dart';
import 'package:bouncer_qr_app/utilities/app_log.dart';

class GeoCodingManager {
  static Future<Placemark?> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      var addressCoordinates = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (addressCoordinates.isNotEmpty) {
        return addressCoordinates.first;
      } else {
        return null;
      }
    } catch (_, st) {
      AppLog.error(st);
    }
    return null;
  }
}
