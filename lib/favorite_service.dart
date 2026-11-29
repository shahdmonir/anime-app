
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

class FavoriteService {
  final AuthService _authService = AuthService();

  Future<String> _getStorageKey() async {
    final username = await _authService.getCurrentUsername();

    if (username == null || username.isEmpty) {
      throw Exception('No logged-in user found.');
    }

    return 'favorites_$username';
  }

  Future<List<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    return prefs.getStringList(key) ?? [];
  }

  Future<void> toggleFavorite(String animeId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    final ids = prefs.getStringList(key) ?? [];

    if (ids.contains(animeId)) {
      ids.remove(animeId);
    } else {
      ids.add(animeId);
    }

    await prefs.setStringList(key, ids);
  }

  Future<void> removeFavorite(String animeId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    final ids = prefs.getStringList(key) ?? [];

    ids.remove(animeId);

    await prefs.setStringList(key, ids);
  }

  Future<bool> isFavorite(String animeId) async {
    final ids = await getFavoriteIds();
    return ids.contains(animeId);
  }
}
