
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String _favoritesKey = 'favorite_meal_ids';

  // Get all saved favorite recipe IDs.
  Future<List<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(_favoritesKey) ?? [];
  }

  // Save a recipe as a favorite.
  Future<void> addFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    if (!favorites.contains(mealId)) {
      favorites.add(mealId);
      await prefs.setStringList(_favoritesKey, favorites);
    }
  }

  // Remove a recipe from favorites.
  Future<void> removeFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    favorites.remove(mealId);
    await prefs.setStringList(_favoritesKey, favorites);
  }

  // Check whether a recipe is already a favorite.
  Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavoriteIds();

    return favorites.contains(mealId);
  }
}
