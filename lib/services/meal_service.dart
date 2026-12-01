
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

class MealService {
  final String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Fetch all food categories
  Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categoriesJson = data['categories'];

      return categoriesJson
          .map((json) => Category.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // Fetch meals belonging to a selected category
  Future<List<Meal>> getMealsByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=$category',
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
}
