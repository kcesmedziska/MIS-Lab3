import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/category.dart';
import '../models/meal_details.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';

import 'meals_screen.dart';
import 'meal_details_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();

  List<Category> allCategories = [];
  List<Category> visibleCategories = [];

  bool loading = true;
  String searchText = '';

  @override
  void initState() {
    super.initState();
    debugPrint('Firebase ready: ${Firebase.apps.isNotEmpty}');
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await apiService.fetchCategories();
      setState(() {
        allCategories = data;
        visibleCategories = data;
        loading = false;
      });
    } catch (error) {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load categories')),
        );
      }
    }
  }

  void _applySearch(String value) {
    setState(() {
      searchText = value;
      visibleCategories = allCategories
          .where(
            (c) => c.strCategory.toLowerCase().contains(
          value.toLowerCase(),
        ),
      )
          .toList();
    });
  }

  Future<void> _openRandomMeal() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final MealDetails randomMeal =
      await apiService.fetchRandomMeal();

      if (mounted) {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                MealDetailsScreen(mealId: randomMeal.idMeal),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load random recipe'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Categories'),
        backgroundColor: const Color(0xFFFF8F00), // Amber
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random Recipe',
            onPressed: _openRandomMeal,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildCategoryContent()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: _applySearch,
        decoration: InputDecoration(
          hintText: 'Search categories...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.orange.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryContent() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (visibleCategories.isEmpty) {
      return Center(
        child: Text(
          searchText.isEmpty
              ? 'No categories available'
              : 'No results for "$searchText"',
          style: TextStyle(
            fontSize: 16,
            color: Colors.orange.shade700,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: visibleCategories.length,
      itemBuilder: (context, index) {
        final category = visibleCategories[index];
        return CategoryCard(
          category: category,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MealsScreen(category: category.strCategory),
              ),
            );
          },
        );
      },
    );
  }
}
