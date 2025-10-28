import 'package:flutter/foundation.dart';

import '../db/app_database.dart';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  final AppDatabase db;
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthService({required this.db});

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final user = await db.getUserByUsername(username);
      if (user == null) {
        _error = 'Invalid credentials';
        return false;
      }
      final hash = AppUser.hashPassword(username: username, password: password);
      if (hash != user.passwordHash) {
        _error = 'Invalid credentials';
        return false;
      }
      _currentUser = user;
      return true;
    } catch (e) {
      _error = 'Login failed';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
