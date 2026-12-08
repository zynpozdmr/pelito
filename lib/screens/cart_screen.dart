import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circle_back_button.dart';
import '../widgets/peli_mascot.dart';
import '../widgets/product_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final StorageService _storageService = StorageService();

  List<CartItem> _cart = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final cart = await _storageService.getCart();
    if (!mounted) return;
    setState(() {
      _cart = cart;
      _isLoading = false;
    });
  }

  Future<void> _changeQuantity(CartItem item, int change) async {
    final cart = await _storageService.updateQuantity(
      item.product.id!,
      item.quantity + change,
    );
    if (!mounted) return;
    setState(() => _cart = cart);
  }

  int get _itemCount {
    int count = 0;
    for (final item in _cart) {
      count += item.quantity;
    }
    return count;
  }

  double get _total {
    double total = 0;
    for (final item in _cart) {
      total += item.totalPrice;
    }
    return total;
  }

  Future<void> _goToCheckout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CheckoutScreen(cart: _cart)),
    );
    _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Cart',
              trailing: _cart.isEmpty
                  ? null
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Text(
                        '$_itemCount ${_itemCount == 1 ? 'item' : 'items'}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _cart.isEmpty
                      ? _buildEmptyState()
                      : _buildCartList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _cart.isEmpty ? null : _buildBottomPanel(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const PeliMascot(size: 200, hopHeight: 8),
            const SizedBox(height: 28),
            const Text('Your cart is empty', style: AppTextStyles.headline),
            const SizedBox(height: 8),
            const Text('Add items to start shopping', style: AppTextStyles.caption),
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

  Widget _buildCartList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _cart.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _cart[index];
        final product = item.product;
        final subtitle = [
          ApiService.categoryLabel(product.category),
          if (product.brand != null) product.brand!,
        ].join(' · ');

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: ProductImage(url: product.thumbnail),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${(product.price ?? 0).toStringAsFixed(2)}',
                      style: AppTextStyles.price,
                    ),
                  ],
                ),
              ),
              _QuantityControl(
                quantity: item.quantity,
                onMinus: () => _changeQuantity(item, -1),
                onPlus: () => _changeQuantity(item, 1),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  const PeliMascot(size: 40, hopHeight: 2),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      "Peli's basket is filling up!",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Total', style: AppTextStyles.caption.copyWith(fontSize: 11)),
                      Text(
                        '\$${_total.toStringAsFixed(2)}',
                        style: AppTextStyles.price.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _goToCheckout,
              child: const Text('Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityControl extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QuantityControl({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _roundButton(Icons.remove, onMinus, filled: false),
          SizedBox(
            width: 28,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          _roundButton(Icons.add, onPlus, filled: true),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap, {required bool filled}) {
    return Material(
      color: filled ? AppColors.primary : Colors.white,
      shape: CircleBorder(
        side: BorderSide(color: filled ? AppColors.primary : AppColors.outline),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: filled ? Colors.white : AppColors.textPrimary),
        ),
      ),
    );
  }
}
