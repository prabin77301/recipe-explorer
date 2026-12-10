
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

class MealService {
  // Base URL of TheMealDB API.
  final String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // 1. Fetch all food categories.
  Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List categoriesJson = data['categories'] ?? [];

      return categoriesJson
          .map((json) => Category.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // 2. Fetch meals belonging to a selected category.
  Future<List<Meal>> getMealsByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List mealsJson = data['meals'] ?? [];

      return mealsJson
          .map((json) => Meal.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  // 3. Fetch full details of one recipe.
  Future<Meal> getMealDetails(String mealId) async {
    final url = Uri.parse(
      '$baseUrl/lookup.php?i=${Uri.encodeComponent(mealId)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final mealsJson = data['meals'];

      if (mealsJson == null || mealsJson.isEmpty) {
        throw Exception('Recipe not found');
      }

      return Meal.fromJson(mealsJson[0]);
    } else {
      throw Exception('Failed to load recipe details');
    }
  }

  // 4. Fetch one random recipe.
  Future<Meal> getRandomMeal() async {
    final url = Uri.parse('$baseUrl/random.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final mealsJson = data['meals'];

      if (mealsJson == null || mealsJson.isEmpty) {
        throw Exception('Random recipe not found');
      }

      return Meal.fromJson(mealsJson[0]);
    } else {
      throw Exception('Failed to load random recipe');
    }
  }

  // 5. Search recipes by name.
  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeComponent(query)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List mealsJson = data['meals'] ?? [];

      return mealsJson
          .map((json) => Meal.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to search recipes');
    }
  }
}
