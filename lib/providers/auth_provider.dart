import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/data/repositories/auth_repository.dart';
import 'package:bouncer_qr_app/providers/provider.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  final SessionManager _sessionManager;

  AuthProvider(this._repository, this._sessionManager);

  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      final success = await _repository.login(email, password);

      if (!success) {
        _error = 'Login failed. Please check your credentials.';
      }

      return success;
    } catch (e) {
      _error = 'An unexpected error occurred.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    notifyListeners();
  }

  Future<bool> isLoggedIn() async {
    final token = await _sessionManager.accessToken();
    return token != null && token.isNotEmpty;
  }
}
