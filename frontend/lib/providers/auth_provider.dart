import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  int? _userId;
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;
  int? get userId => _userId;
  String? get token => _token;

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');
      _userId = prefs.getInt('user_id');
      _isLoggedIn = _token != null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading from storage: $e');
      _isLoggedIn = false;
      _token = null;
      _userId = null;
    }
  }

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }
    
    debugPrint('Attempting login for email: $email');
    
    try {
      final response = await ApiService.login(email, password);
      
      if (!response.containsKey('token')) {
        throw Exception(response['msg'] ?? 'Invalid login response - no token received');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', response['token']);
      _token = response['token'];
      
      if (response.containsKey('user') && response['user'] is Map) {
        final user = response['user'] as Map<String, dynamic>;
        _userId = user['id'] as int?;
        if (_userId != null) {
          await prefs.setInt('user_id', _userId!);
          await prefs.setString('user_name', user['name'] ?? '');
          await prefs.setString('user_email', user['email'] ?? '');
        }
      }
      
      _isLoggedIn = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Login error: $e');
      _isLoggedIn = false;
      _token = null;
      _userId = null;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final res = await ApiService.register(name, email, password);
      final prefs = await SharedPreferences.getInstance();

      // Store token if backend sends it after register
      if (res.containsKey('token')) {
        await prefs.setString('token', res['token']);
        _token = res['token'];
        if (res.containsKey('user') && res['user'] is Map && res['user'].containsKey('id')) {
          _userId = res['user']['id'] as int?;
          await prefs.setInt('user_id', _userId ?? 0);
        }
        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        debugPrint('Registration successful but no token received');
        _isLoggedIn = false;
        notifyListeners();
        return true;
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all stored data
    _token = null;
    _userId = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
