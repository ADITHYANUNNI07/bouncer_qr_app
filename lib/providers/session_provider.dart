import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager extends ChangeNotifier {
  static SessionManager? _instance;
  SharedPreferences? _prefs;

  static SessionManager get instance {
    _instance ??= SessionManager._internal();
    return _instance!;
  }

  SessionManager._internal();

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Location methods
  Future<String> getLat() async {
    await init();
    return _prefs?.getString('latitude') ?? '';
  }

  Future<String> getlng() async {
    await init();
    return _prefs?.getString('longitude') ?? '';
  }

  Future<String> city() async {
    await init();
    return _prefs?.getString('city') ?? '';
  }

  Future<String> getCountry() async {
    await init();
    return _prefs?.getString('country') ?? '';
  }

  Future<String> getState() async {
    await init();
    return _prefs?.getString('state') ?? '';
  }

  // Save methods
  void savelat(String lat) async {
    await init();
    await _prefs?.setString('latitude', lat);
    notifyListeners();
  }

  void savelng(String lng) async {
    await init();
    await _prefs?.setString('longitude', lng);
    notifyListeners();
  }

  void savecity(String city) async {
    await init();
    await _prefs?.setString('city', city);
    notifyListeners();
  }

  void saveCountry(String country) async {
    await init();
    await _prefs?.setString('country', country);
    notifyListeners();
  }

  void saveState(String state) async {
    await init();
    await _prefs?.setString('state', state);
    notifyListeners();
  }

  void saveEventId(String eventId) async {
    await init();
    await _prefs?.setString('event_id', eventId);
    notifyListeners();
  }

  void getEventId() async {
    await init();
    await _prefs?.getString('event_id');
    notifyListeners();
  }

  // Token methods
  Future<String?> accessToken() async {
    await init();
    return _prefs?.getString('access_token');
  }

  Future<void> saveAccessToken(String token) async {
    await init();
    await _prefs?.setString('access_token', token);
    notifyListeners();
  }

  Future<void> saveRefreshToken(String token) async {
    await init();
    await _prefs?.setString('refresh_token', token);
    notifyListeners();
  }

  Future<void> saveUserId(String id) async {
    await init();
    await _prefs?.setString('user_id', id);
    notifyListeners();
  }

  Future<void> saveUserEmail(String email) async {
    await init();
    await _prefs?.setString('user_email', email);
    notifyListeners();
  }

  Future<void> saveUserName(String name) async {
    await init();
    await _prefs?.setString('user_name', name);
    notifyListeners();
  }

  // Permission methods
  Future<void> saveCreateOfflineBookingsPermission(bool hasPermission) async {
    await init();
    await _prefs?.setBool('create_offline_bookings', hasPermission);
    notifyListeners();
  }

  Future<bool> getCreateOfflineBookingsPermission() async {
    await init();
    return _prefs?.getBool('create_offline_bookings') ?? false;
  }

  // Clear session
  Future<void> clearSession() async {
    await init();
    await _prefs?.clear();
    notifyListeners();
  }
}
