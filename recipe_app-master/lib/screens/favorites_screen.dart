import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../models/meal_details.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import 'meal_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService _apiService = ApiService();
  final FavoritesService _favoritesService = FavoritesService();

  bool _loading = true;
  List<Meal> _favorites = [];

  @override
  void initState() {
    super.initState();
    _fetchFavorites();
  }

  Future<void> _fetchFavorites() async {
    setState(() => _loading = true);

    try {
      final favoriteIds = await _favoritesService.getFavorites();
      final List<Meal> loadedMeals = [];

      for (final id in favoriteIds) {
        final MealDetails details =
        await _apiService.fetchMealDetails(id);

        loadedMeals.add(
          Meal(
            idMeal: details.idMeal,
            strMeal: details.strMeal,
            strMealThumb: details.strMealThumb,
            strCategory: details.strCategory,
          ),
        );
      }

      setState(() {
        _favorites = loadedMeals;
        _loading = false;
      });
    } catch (error) {
      setState(() => _loading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load favorite meals'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: const Color(0xFFFF8F00), // Amber
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
          ? _buildEmptyState()
          : _buildFavoritesGrid(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 100,
            color: Colors.orange.shade200,
          ),
          const SizedBox(height: 16),
          Text(
            'No favorites yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.orange.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the heart icon on any meal to save it',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.orange.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesGrid() {
    return RefreshIndicator(
      onRefresh: _fetchFavorites,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _favorites.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (context, index) {
          final meal = _favorites[index];

          return MealCard(
            meal: meal,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MealDetailsScreen(mealId: meal.idMeal),
                ),
              );
              _fetchFavorites();
            },
          );
        },
      ),
    );
  }
}
