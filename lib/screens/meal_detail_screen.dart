
import 'package:flutter/material.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/meal_service.dart';
import 'package:recipe_explorer/services/favorite_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({
    super.key,
    required this.mealId,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealService mealService = MealService();
  final FavoriteService favoriteService = FavoriteService();

  late Future<Meal> mealFuture;

  bool isFavorite = false;
  bool isFavoriteLoaded = false;

  @override
  void initState() {
    super.initState();

    mealFuture = mealService.getMealDetails(widget.mealId);
    loadFavoriteStatus();
  }

  // Load the current favorite status.
  Future<void> loadFavoriteStatus() async {
    try {
      final favorite =
          await favoriteService.isFavorite(widget.mealId);

      if (!mounted) return;

      setState(() {
        isFavorite = favorite;
        isFavoriteLoaded = true;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isFavoriteLoaded = true;
      });
    }
  }

  // Add or remove the recipe from favorites.
  Future<void> toggleFavorite() async {
    try {
      if (isFavorite) {
        await favoriteService.removeFavorite(widget.mealId);
      } else {
        await favoriteService.addFavorite(widget.mealId);
      }

      if (!mounted) return;

      setState(() {
        isFavorite = !isFavorite;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite
                ? 'Added to favorites'
                : 'Removed from favorites',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update favorites. Please try again.'),
        ),
      );
    }
  }

  // Retry loading recipe details.
  void retryLoading() {
    setState(() {
      mealFuture = mealService.getMealDetails(widget.mealId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          if (isFavoriteLoaded)
            IconButton(
              onPressed: toggleFavorite,
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.white,
              ),
              tooltip: 'Toggle favorite',
            ),
        ],
      ),
      body: FutureBuilder<Meal>(
        future: mealFuture,
        builder: (context, snapshot) {

          // Loading state.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.orange,
              ),
            );
          }

          // Error state.
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text('Failed to load recipe.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: retryLoading,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Recipe not found.
          if (!snapshot.hasData) {
            return const Center(
              child: Text('Recipe not found.'),
            );
          }

          final meal = snapshot.data!;

          // Display recipe details.
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe image.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      meal.image,
                      width: double.infinity,
                      height: 230,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 230,
                          width: double.infinity,
                          color: Colors.grey.shade300,
                          child: const Icon(
                            Icons.restaurant,
                            size: 60,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Recipe name.
                  Text(
                    meal.name,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Recipe category.
                  Text(
                    'Category: ${meal.category}',
                    style: const TextStyle(fontSize: 16),
                  ),

                  // Cuisine information.
                  Text(
                    'Cuisine: ${meal.area}',
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 24),

                  // Ingredients heading.
                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Ingredients with green check icons.
                  ...meal.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Colors.green,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ingredient,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Instructions heading.
                  const Text(
                    'Instructions',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Cooking instructions.
                  Text(
                    meal.instructions,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
