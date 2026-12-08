import 'package:flutter/material.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/meal_service.dart';
import 'package:recipe_explorer/services/favorite_service.dart';
import 'package:recipe_explorer/screens/meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoriteService favoriteService = FavoriteService();
  final MealService mealService = MealService();

  late Future<List<Meal>> favoriteMeals;

  @override
  void initState() {
    super.initState();
    favoriteMeals = loadFavoriteMeals();
  }

  // Load saved IDs and retrieve their recipe details.
  Future<List<Meal>> loadFavoriteMeals() async {
    final favoriteIds = await favoriteService.getFavoriteIds();

    final meals = await Future.wait(
      favoriteIds.map((id) => mealService.getMealDetails(id)),
    );

    return meals;
  }

  // Refresh the list after removing a favorite.
  Future<void> refreshFavorites() async {
    setState(() {
      favoriteMeals = loadFavoriteMeals();
    });

    await favoriteMeals;
  }

  // Remove a recipe from Favorites.
  Future<void> removeFavorite(String mealId) async {
    await favoriteService.removeFavorite(mealId);
    await refreshFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Meal>>(
        future: favoriteMeals,
        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state with Retry button
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Failed to load favorites.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        favoriteMeals = loadFavoriteMeals();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final meals = snapshot.data ?? [];

          // Empty state
          if (meals.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No favorite recipes yet!',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 6),
                  Text('Save recipes using the heart button.'),
                ],
              ),
            );
          }

          // Display saved recipes
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: meals.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemBuilder: (context, index) {
              final meal = meals[index];

              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MealDetailScreen(
                                mealId: meal.id,
                              ),
                            ),
                          ).then((_) => refreshFavorites());
                        },
                        child: Image.network(
                          meal.image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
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
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () => removeFavorite(meal.id),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Remove favorite',
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}