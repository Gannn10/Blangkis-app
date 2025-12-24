// File: lib/services/auth_service.dart

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyUsername = 'username';
  static const _keyPassword = 'password';
  static const _keyIsLoggedIn = 'isLoggedIn'; 

  // Cek data 
  Future<bool> isUserRegistered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyUsername);
  }

  // Cek  sesi aktif
  Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }
  
  //  untuk set status sesi
  Future<void> _setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, value);
  }

  // Register
  Future<void> registerUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
  }

  // Login User
  Future<bool> loginUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedUsername = prefs.getString(_keyUsername);
    final storedPassword = prefs.getString(_keyPassword);

    final success = username == storedUsername && password == storedPassword;
    
    if (success) {
      await _setLoggedIn(true);
    }
    
    return success;
  }
  
  // Logout User 
  Future<void> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn); 
  }
  //  Update User & Password
  Future<void> updateCredentials(String newUsername, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, newUsername);
    await prefs.setString(_keyPassword, newPassword);
  }
}