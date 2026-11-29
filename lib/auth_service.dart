
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _accountsKey = 'accounts';
  static const String _loginKey = 'isLoggedIn';
  static const String _currentUserKey = 'currentUser';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loginKey) ?? false;
  }

  Future<String?> getCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<String> signUp({
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final accountsJson = prefs.getString(_accountsKey);
    final List<dynamic> accounts = accountsJson == null
        ? []
        : jsonDecode(accountsJson);

    final exists = accounts.any(
      (account) => account['username'] == username,
    );

    if (exists) {
      return 'Username already exists';
    }

    accounts.add({
      'username': username,
      'password': password,
    });

    await prefs.setString(_accountsKey, jsonEncode(accounts));

    return 'Account created';
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final accountsJson = prefs.getString(_accountsKey);
    final List<dynamic> accounts = accountsJson == null
        ? []
        : jsonDecode(accountsJson);

    final accountExists = accounts.any(
      (account) =>
          account['username'] == username &&
          account['password'] == password,
    );

    if (accountExists) {
      await prefs.setBool(_loginKey, true);
      await prefs.setString(_currentUserKey, username);
      return true;
    }

    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loginKey, false);
    await prefs.remove(_currentUserKey);
  }
}
