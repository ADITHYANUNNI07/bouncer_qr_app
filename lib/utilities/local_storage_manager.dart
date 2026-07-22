import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageManager {
  static LocalStorageManager? _instance;
  SharedPreferences? _prefs;

  static LocalStorageManager get instance {
    _instance ??= LocalStorageManager._internal();
    return _instance!;
  }

  LocalStorageManager._internal();

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<AuthResponseData?> getAuthResponse() async {
    await init();
    // Return mock data or implement actual auth response logic
    return null;
  }
}

// Mock classes for auth response
class AuthResponseData {
  final UserData? user;
  AuthResponseData({this.user});
}

class UserData {
  final LocationData? location;
  UserData({this.location});
}

class LocationData {
  final double latitude;
  final double longitude;

  LocationData({required this.latitude, required this.longitude});
}
