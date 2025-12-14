import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import 'meal_details_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService apiService = ApiService();

  List<Meal> allMeals = [];
  List<Meal> visibleMeals = [];

  bool loading = true;
  String searchText = '';

  @override
  void initState() {
    super.initState();
    _fetchMealsByCategory();
  }

  Future<void> _fetchMealsByCategory() async {
    try {
      final data =
      await apiService.fetchMealsByCategory(widget.category);

      setState(() {
        allMeals = data;
        visibleMeals = data;
        loading = false;
      });
    } catch (error) {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to load meals')),
        );
      }
    }
  }

  Future<void> _filterMeals(String value) async {
    if (value.isEmpty) {
      setState(() {
        searchText = '';
        visibleMeals = allMeals;
      });
      return;
    }

    setState(() {
      searchText = value;
      loading = true;
    });

    try {
      final results = await apiService.searchMeals(value);
      final filtered = results
          .where(
            (m) =>
        m.strCategory?.toLowerCase() ==
            widget.category.toLowerCase(),
      )
          .toList();

      setState(() {
        visibleMeals = filtered;
        loading = false;
      });
    } catch (_) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Recipes'),
        backgroundColor: const Color(0xFFFF8F00), // Amber
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildMealsContent()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: _filterMeals,
        decoration: InputDecoration(
          hintText: 'Search ${widget.category} dishes...',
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

  Widget _buildMealsContent() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (visibleMeals.isEmpty) {
      return Center(
        child: Text(
          searchText.isEmpty
              ? 'No meals available'
              : 'No results for "$searchText"',
          style: TextStyle(
            fontSize: 16,
            color: Colors.orange.shade700,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: visibleMeals.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        final meal = visibleMeals[index];
        return MealCard(
          meal: meal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MealDetailsScreen(mealId: meal.idMeal),
              ),
            );
          },
        );
      },
    );
  }
}