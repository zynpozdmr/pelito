import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circle_back_button.dart';
import '../widgets/peli_mascot.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  List<Products> _favorites = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ids = await _storageService.getFavoriteIds();
      final products = await Future.wait(
        ids.map((id) => _apiService.fetchProductById(id)),
      );
      if (!mounted) return;
      setState(() {
        _favorites = products;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Peli couldn\'t load your favorites.\nPlease check your connection.';
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFavorite(Products product) async {
    await _storageService.toggleFavorite(product.id!);
    if (!mounted) return;
    setState(() => _favorites.removeWhere((p) => p.id == product.id));

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} removed from favorites'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openProduct(Products product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)),
    );

    final ids = await _storageService.getFavoriteIds();
    if (!mounted) return;
    setState(() => _favorites.removeWhere((p) => !ids.contains(p.id)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Favorites',
              trailing: _favorites.isEmpty
                  ? null
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Text(
                        '${_favorites.length} saved',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center, style: AppTextStyles.body),
              const SizedBox(height: 16),
              SizedBox(
                width: 160,
                child: ElevatedButton(onPressed: _loadFavorites, child: const Text('Try Again')),
              ),
            ],
          ),
        ),
      );
    }

    if (_favorites.isEmpty) return _buildEmptyState();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: _favorites.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.64,
      ),
      itemBuilder: (context, index) {
        final product = _favorites[index];
        return ProductCard(
          product: product,
          onTap: () => _openProduct(product),
          topLeft: _HeartButton(onTap: () => _removeFavorite(product)),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const PeliMascot(size: 180, hopHeight: 8),
            const SizedBox(height: 28),
            const Text('No favorites yet', style: AppTextStyles.headline),
            const SizedBox(height: 8),
            const Text(
              'Tap the heart on a product and Peli will keep it here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 240,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Discover Products'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HeartButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(5),
          child: Icon(Icons.favorite, size: 16, color: AppColors.primary),
        ),
      ),
    );
  }
}
