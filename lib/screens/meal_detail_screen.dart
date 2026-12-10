import 'package:flutter/material.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/meal_service.dart';
import 'package:recipe_explorer/services/favorite_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealService mealService = MealService();
  final FavoriteService favoriteService = FavoriteService();

  late Future<Meal> mealDetails;

  bool isFavorite = false;
  bool isFavoriteLoaded = false;

  @override
  void initState() {
    super.initState();

    mealDetails = mealService.getMealDetails(widget.mealId);
    loadFavoriteStatus();
  }

  // Load the recipe details again when Retry is pressed.
  void reloadMealDetails() {
    setState(() {
      mealDetails = mealService.getMealDetails(widget.mealId);
    });
  }

  // Check whether this recipe is already saved.
  Future<void> loadFavoriteStatus() async {
    final status = await favoriteService.isFavorite(widget.mealId);

    if (!mounted) return;

    setState(() {
      isFavorite = status;
      isFavoriteLoaded = true;
    });
  }

  // Add or remove this recipe from Favorites.
  Future<void> toggleFavorite() async {
    if (!isFavorite) {
      await favoriteService.addFavorite(widget.mealId);
    } else {
      await favoriteService.removeFavorite(widget.mealId);
    }

    if (!mounted) return;

    setState(() {
      isFavorite = !isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorite ? 'Added to Favorites!' : 'Removed from Favorites!',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isFavoriteLoaded ? toggleFavorite : null,
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            tooltip: 'Add to Favorites',
          ),
        ],
      ),
      body: FutureBuilder<Meal>(
        future: mealDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  const Text('Failed to load recipe details.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: reloadMealDetails,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final meal = snapshot.data;

          if (meal == null) {
            return const Center(child: Text('Recipe not found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  meal.image,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return const SizedBox(
                      height: 220,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 220,
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              Text(
                meal.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text('Category: ${meal.category}'),
              Text('Cuisine: ${meal.area}'),

              const SizedBox(height: 20),

              const Text(
                'Ingredients- TEST',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              ...meal.ingredients.map(
                (ingredient) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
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
              const SizedBox(height: 20),
              const Text(
                'Instructions- TEST',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(meal.instructions),
            ],
          );
        },
      ),
    );
  }
}
