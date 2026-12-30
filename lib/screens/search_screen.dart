import 'package:flutter/material.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/meal_service.dart';
import 'package:recipe_explorer/screens/meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealService mealService = MealService();
  final TextEditingController searchController = TextEditingController();

  List<Meal> searchResults = [];
  bool isLoading = false;
  String? errorMessage;

  String get query => searchController.text.trim();

  Future<void> searchRecipes() async {
    final searchedQuery = query;

    if (searchedQuery.length < 3) {
      setState(() {
        searchResults = [];
        isLoading = false;
        errorMessage = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await mealService.searchMeals(searchedQuery);

      // Skip old results if the user kept typing.
      if (!mounted || query != searchedQuery) return;

      setState(() {
        searchResults = results;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted || query != searchedQuery) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (_) => searchRecipes(),
              decoration: InputDecoration(
                hintText: 'Search for a recipe...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    searchRecipes();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(child: buildBody()),
        ],
      ),
    );
  }

  Widget buildBody() {
    if (query.isEmpty) {
      return const Center(child: Text('Search for your favorite recipes.'));
    }

    if (query.length < 3) {
      return const Center(child: Text('Type at least 3 letters'));
    }

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 55, color: Colors.red),
            const SizedBox(height: 12),
            Text(errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: searchRecipes,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (searchResults.isEmpty) {
      return const Center(child: Text('No recipes found.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: searchResults.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) => buildMealCard(searchResults[index]),
    );
  }

  Widget buildMealCard(Meal meal) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MealDetailScreen(mealId: meal.id),
            ),
          );
        },
        child: Column(
          children: [
            Expanded(
              child: Image.network(
                meal.image,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.image_not_supported,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                meal.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
