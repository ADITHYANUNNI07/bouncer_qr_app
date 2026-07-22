import 'dart:convert';
import 'package:bouncer_qr_app/data/data.dart';
import 'package:bouncer_qr_app/data/models/login_response.dart';
import 'package:bouncer_qr_app/data/network/api_wrapper.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class AuthRepository {
  final ApiWrapper _api;
  final SessionManager _sessionManager;

  AuthRepository(this._api, this._sessionManager);

  Future<bool> login(String username, String password) async {
    try {
      final response = await _api.makeRequest(
        '/api/bouncer/login',
        ApiRequestType.post,
        data: {'username': username, 'password': password},
        headers: {'Content-Type': 'application/json'},
        showLoader: true,
      );

      if (!response.hasError) {
        final loginResponse = LoginResponse.fromJson(jsonDecode(response.data));

        // Save tokens and user data
        await Future.wait([
          _sessionManager.saveAccessToken(
            loginResponse.data.tokens.accessToken,
          ),
          _sessionManager.saveRefreshToken(
            loginResponse.data.tokens.refreshToken,
          ),
          _sessionManager.saveUserId(loginResponse.data.bouncer.id),
          _sessionManager.saveUserName(loginResponse.data.bouncer.username),
          _sessionManager.saveCreateOfflineBookingsPermission(
            loginResponse.data.bouncer.permissions.createOfflineBookings,
          ),
        ]);
        _sessionManager.saveEventId(loginResponse.data.bouncer.eventId);

        return true;
      }

      return false;
    } catch (e) {
      AppLog.error('Login failed: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await _sessionManager.clearSession();
  }
}
