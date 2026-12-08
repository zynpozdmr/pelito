import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/peli_mascot.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  List<Products> _allProducts = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _selectedCategory = 'All';
  String _searchText = '';
  int _cartCount = 0;

  final List<String> _chips = ['All', ...ApiService.categories.keys];

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadCartCount();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final products = await _apiService.fetchCatalogProducts();
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Peli couldn\'t reach the boutique.\nPlease check your connection.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCartCount() async {
    final count = await _storageService.getCartCount();
    if (!mounted) return;
    setState(() => _cartCount = count);
  }

  List<Products> get _filteredProducts {
    return _allProducts.where((product) {
      final matchesCategory = _selectedCategory == 'All' ||
          product.category == ApiService.categories[_selectedCategory];
      final matchesSearch = (product.title ?? '')
          .toLowerCase()
          .contains(_searchText.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> _openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
    _loadCartCount();
  }

  Future<void> _openFavorites() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
    _loadCartCount();
  }

  Future<void> _openProduct(Products product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)),
    );
    _loadCartCount();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProducts,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildSearchBox()),
              SliverToBoxAdapter(child: _buildCategoryChips()),
              SliverToBoxAdapter(child: _buildPromoCard()),
              _buildProductArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pelito', style: AppTextStyles.displayLarge),
                SizedBox(height: 2),
                Text('Find your little joy', style: AppTextStyles.caption),
              ],
            ),
          ),
          Material(
            color: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _openFavorites,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.favorite_border, color: AppColors.textPrimary),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _openCart,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Badge(
                  isLabelVisible: _cartCount > 0,
                  label: Text('$_cartCount'),
                  backgroundColor: AppColors.primary,
                  offset: const Offset(10, -10),
                  child: const Icon(Icons.shopping_bag_outlined, color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        onChanged: (value) => setState(() => _searchText = value),
        decoration: const InputDecoration(
          hintText: 'Search products...',
          prefixIcon: Icon(Icons.search),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        itemCount: _chips.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = _chips[index];
          final isSelected = label == _selectedCategory;
          return ChoiceChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) => setState(() => _selectedCategory = label),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            side: BorderSide(color: isSelected ? AppColors.primary : AppColors.outline),
          );
        },
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: const Row(
        children: [
          PeliMascot(size: 72, hopHeight: 3),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, size: 14, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      "Peli's Boutique Edit",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Peli found new favorites for you!',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductArea() {
    if (_isLoading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center, style: AppTextStyles.body),
              const SizedBox(height: 16),
              SizedBox(
                width: 160,
                child: ElevatedButton(onPressed: _loadProducts, child: const Text('Try Again')),
              ),
            ],
          ),
        ),
      );
    }

    final products = _filteredProducts;

    if (products.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text('No products found', style: AppTextStyles.caption),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.64,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => ProductCard(
            product: products[index],
            onTap: () => _openProduct(products[index]),
          ),
          childCount: products.length,
        ),
      ),
    );
  }
}
