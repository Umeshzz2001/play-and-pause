import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String key =
      'favorite_songs';

  static Future<List<String>>
      getFavorites() async {
    final prefs =
        await SharedPreferences
            .getInstance();

    return prefs.getStringList(key) ??
        [];
  }

  static Future<void> toggleFavorite(
      String songId) async {
    final prefs =
        await SharedPreferences
            .getInstance();

    List<String> favorites =
        prefs.getStringList(key) ?? [];

    if (favorites.contains(songId)) {
      favorites.remove(songId);
    } else {
      favorites.add(songId);
    }

    await prefs.setStringList(
      key,
      favorites,
    );
  }

  static Future<bool> isFavorite(
      String songId) async {
    final favorites =
        await getFavorites();

    return favorites.contains(songId);
  }
}
