import 'package:flutter/foundation.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  AuthProvider(this._service);

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  String? _userRole;
  String? get userRole => _userRole;

  bool get isAdmin => _userRole == 'ADMIN';
  bool get isManager => _userRole == 'MANAGER';

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _service.login(email: email, password: password);
      _userRole = result['role'];
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _service.logout();
    _userRole = null;
    notifyListeners();
  }
}


