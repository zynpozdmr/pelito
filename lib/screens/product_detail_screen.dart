import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';

class ProductDetailScreen extends StatefulWidget {
  final Products product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const double _gutter = 16;

  final StorageService _storageService = StorageService();

  bool _isFavorite = false;
  int _currentImage = 0;

  List<String> get _images {
    final images = widget.product.images ?? [];
    if (images.isNotEmpty) return images;
    if (widget.product.thumbnail != null) return [widget.product.thumbnail!];
    return [];
  }

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final id = widget.product.id;
    if (id == null) return;
    final favorite = await _storageService.isFavorite(id);
    if (!mounted) return;
    setState(() => _isFavorite = favorite);
  }

  Future<void> _toggleFavorite() async {
    final id = widget.product.id;
    if (id == null) return;
    final favorite = await _storageService.toggleFavorite(id);
    if (!mounted) return;
    setState(() => _isFavorite = favorite);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(favorite ? 'Added to your favorites' : 'Removed from your favorites'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _addToCart() async {
    await _storageService.addToCart(widget.product);
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${widget.product.title} is in Peli's basket!"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final categoryLabel = ApiService.categoryLabel(product.category);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 24),
          children: [
            _buildTopBar(),
            const SizedBox(height: 16),
            _buildImageCard(),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${product.brand ?? 'Pelito'} · $categoryLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                RatingBadge(rating: product.rating ?? 0, large: true),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(product.title ?? '', style: AppTextStyles.headline),
                ),
                const SizedBox(width: 12),
                Text(
                  '\$${(product.price ?? 0).toStringAsFixed(2)}',
                  style: AppTextStyles.price.copyWith(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(height: 22),

            const Text('Description', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text(
              product.description ?? '',
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 22),

            const Text('Specifications', style: AppTextStyles.title),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _SpecCard(label: 'Brand', value: product.brand ?? 'Pelito Care')),
                const SizedBox(width: 8),
                Expanded(child: _SpecCard(label: 'Category', value: categoryLabel)),
                const SizedBox(width: 8),
                Expanded(
                  child: _SpecCard(
                    label: 'Availability',
                    value: product.availabilityStatus ?? 'In Stock',
                    valueColor: AppColors.tertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton.icon(
            onPressed: _addToCart,
            icon: const Icon(Icons.shopping_bag_outlined, size: 20),
            label: const Text('Add to Cart'),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.chevron_left, size: 20),
          label: const Text('Back'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.outline),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.only(left: 8, right: 16),
          ),
        ),
        const Spacer(),
        Material(
          color: Colors.white,
          shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
          child: IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard() {
    final images = _images;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: images.isEmpty ? 1 : images.length,
              onPageChanged: (index) => setState(() => _currentImage = index),
              itemBuilder: (context, index) =>
                  ProductImage(url: images.isEmpty ? null : images[index]),
            ),
            if (images.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final active = index == _currentImage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : AppColors.disabled,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SpecCard({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor),
          ),
        ],
      ),
    );
  }
}
