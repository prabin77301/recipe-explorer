import 'dart:async';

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

  static const int minQueryLength = 3;

  List<Meal> searchResults = [];

  bool isLoading = false;
  bool hasSearched = false;
  bool queryTooShort = false;
  String? errorMessage;
  Timer? debounce;

  void onQueryChanged(String query) {
    debounce?.cancel();

    // Short queries never hit the network, so show the hint immediately.
    if (query.trim().length < minQueryLength) {
      searchRecipes(query);
      return;
    }

    debounce = Timer(
      const Duration(milliseconds: 400),
      () => searchRecipes(query),
    );
  }

  Future<void> searchRecipes(String query) async {
    debounce?.cancel();
    final trimmed = query.trim();

    if (trimmed.length < minQueryLength) {
      setState(() {
        searchResults = [];
        hasSearched = false;
        isLoading = false;
        queryTooShort = trimmed.isNotEmpty;
        errorMessage = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      hasSearched = true;
      queryTooShort = false;
      errorMessage = null;
    });

    try {
      final results = await mealService.searchMeals(trimmed);

      // Ignore results for a query the user has already changed.
      if (!mounted || searchController.text.trim() != trimmed) return;

      setState(() {
        searchResults = results;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted || searchController.text.trim() != trimmed) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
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
              onChanged: onQueryChanged,
              onSubmitted: searchRecipes,
              decoration: InputDecoration(
                hintText: 'Search for a recipe...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    searchRecipes('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 55,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            searchRecipes(searchController.text);
                          },
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                if (queryTooShort) {
                  return const Center(
                    child: Text('Type at least 3 letters'),
                  );
                }

                if (!hasSearched) {
                  return const Center(
                    child: Text('Search for your favorite recipes.'),
                  );
                }

                if (searchResults.isEmpty) {
                  return const Center(
                    child: Text('No recipes found.'),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: searchResults.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemBuilder: (context, index) {
                    final meal = searchResults[index];

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MealDetailScreen(
                                mealId: meal.id,
                              ),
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
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) {
                                    return child;
                                  }

                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                meal.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}