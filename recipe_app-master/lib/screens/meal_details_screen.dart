import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_details.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';

class MealDetailsScreen extends StatefulWidget {
  final String mealId;

  const MealDetailsScreen({super.key, required this.mealId});

  @override
  State<MealDetailsScreen> createState() => _MealDetailsScreenState();
}

class _MealDetailsScreenState extends State<MealDetailsScreen> {
  final ApiService apiService = ApiService();
  final FavoritesService favoritesService = FavoritesService();

  MealDetails? meal;
  bool loading = true;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    await Future.wait([
      _loadMeal(),
      _loadFavoriteState(),
    ]);
  }

  Future<void> _loadFavoriteState() async {
    final result = await favoritesService.isFavorite(widget.mealId);
    if (mounted) {
      setState(() => isFavorite = result);
    }
  }

  Future<void> _loadMeal() async {
    try {
      final data = await apiService.fetchMealDetails(widget.mealId);
      if (mounted) {
        setState(() {
          meal = data;
          loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load meal details')),
        );
      }
    }
  }

  Future<void> _handleFavoriteToggle() async {
    await favoritesService.toggleFavorite(widget.mealId);

    if (!mounted) return;

    setState(() => isFavorite = !isFavorite);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorite ? 'Added to favorites' : 'Removed from favorites',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openYouTube(String link) async {
    final uri = Uri.parse(link);
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (meal == null) {
      return const Scaffold(
        body: Center(child: Text('Meal not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildContent()),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: const Color(0xFFFF8F00), // Amber
      actions: [
        IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.white,
          ),
          tooltip:
          isFavorite ? 'Remove from favorites' : 'Add to favorites',
          onPressed: _handleFavoriteToggle,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          meal!.strMeal,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        background: CachedNetworkImage(
          imageUrl: meal!.strMealThumb,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChips(),
          if (meal!.strYoutube != null &&
              meal!.strYoutube!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildYoutubeButton(),
          ],
          const SizedBox(height: 24),
          _buildSectionTitle('Ingredients'),
          const SizedBox(height: 12),
          ..._buildIngredients(),
          const SizedBox(height: 24),
          _buildSectionTitle('Instructions'),
          const SizedBox(height: 12),
          Text(
            meal!.strInstructions,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildChips() {
    return Row(
      children: [
        Chip(
          label: Text(meal!.strCategory),
          backgroundColor: Colors.orange.shade100,
        ),
        const SizedBox(width: 8),
        Chip(
          label: Text(meal!.strArea),
          backgroundColor: Colors.orange.shade200,
        ),
      ],
    );
  }

  Widget _buildYoutubeButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.play_circle_outline),
        label: const Text('Watch on YouTube'),
        onPressed: () => _openYouTube(meal!.strYoutube!),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange.shade700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  List<Widget> _buildIngredients() {
    return List.generate(
      meal!.ingredients.length,
          (index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.orange.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${meal!.ingredients[index]} - ${meal!.measures[index]}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
