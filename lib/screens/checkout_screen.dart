import 'dart:math';

import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circle_back_button.dart';
import 'order_success_screen.dart';

enum PaymentMethod { card, cashOnDelivery }

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cart;

  const CheckoutScreen({super.key, required this.cart});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final StorageService _storageService = StorageService();

  String _shippingName = 'Zeynep Özdemir';
  String _shippingAddress = 'Suadiye Mahallesi Şemsettin Günaltay Caddesi, Kar Apartman, 2,  Kadıköy, 81070';

  PaymentMethod _paymentMethod = PaymentMethod.card;

  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  int get _itemCount {
    int count = 0;
    for (final item in widget.cart) {
      count += item.quantity;
    }
    return count;
  }

  double get _subtotal {
    double total = 0;
    for (final item in widget.cart) {
      total += item.totalPrice;
    }
    return total;
  }

  bool get _cardFieldsFilled =>
      _cardNameController.text.trim().isNotEmpty &&
      _cardNumberController.text.trim().isNotEmpty &&
      _expiryController.text.trim().isNotEmpty &&
      _cvvController.text.trim().isNotEmpty;

  Future<void> _placeOrder() async {
    if (_paymentMethod == PaymentMethod.card && !_cardFieldsFilled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in your card details.')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    await _storageService.clearCart();
    final orderNumber = 'PLT-${1000 + Random().nextInt(9000)}';

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderSuccessScreen(orderNumber: orderNumber),
      ),
    );
  }

  Future<void> _editAddress() async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _AddressEditSheet(
        initialName: _shippingName,
        initialAddress: _shippingAddress,
        fieldDecoration: _fieldDecoration,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _shippingName = result['name']!;
        _shippingAddress = result['address']!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Checkout'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildShippingCard(),
                  const SizedBox(height: 14),
                  _buildPaymentCard(),
                  const SizedBox(height: 14),
                  _buildSummaryCard(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: _isPlacingOrder ? null : _placeOrder,
            child: _isPlacingOrder
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Place Order'),
          ),
        ),
      ),
    );
  }

  Widget _buildShippingCard() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 20),
              const SizedBox(width: 10),
              const Expanded(child: Text('Shipping Address', style: AppTextStyles.title)),
              GestureDetector(
                onTap: _editAddress,
                child: const Text(
                  'Edit',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 30, top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_shippingName, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(_shippingAddress, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    final isCard = _paymentMethod == PaymentMethod.card;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.credit_card, size: 20),
              SizedBox(width: 10),
              Text('Payment Method', style: AppTextStyles.title),
            ],
          ),
          const SizedBox(height: 10),
          _PaymentOption(
            label: 'Credit / Debit Card',
            selected: isCard,
            trailing: const Text('Visa · Mastercard', style: AppTextStyles.caption),
            onTap: () => setState(() => _paymentMethod = PaymentMethod.card),
          ),

          if (isCard) ...[
            const SizedBox(height: 10),
            _label('Cardholder Name'),
            TextField(
              controller: _cardNameController,
              textCapitalization: TextCapitalization.words,
              decoration: _fieldDecoration('Zeynep Özdemir'),
            ),
            const SizedBox(height: 12),
            _label('Card Number'),
            TextField(
              controller: _cardNumberController,
              keyboardType: TextInputType.number,
              maxLength: 19,
              decoration: _fieldDecoration('4532 7104 3829 8910').copyWith(counterText: ''),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Expiry Date'),
                      TextField(
                        controller: _expiryController,
                        keyboardType: TextInputType.datetime,
                        maxLength: 5,
                        decoration: _fieldDecoration('MM/YY').copyWith(counterText: ''),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('CVV'),
                      TextField(
                        controller: _cvvController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 4,
                        decoration: _fieldDecoration('•••').copyWith(counterText: ''),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppColors.outline, height: 1),
          ),
          _PaymentOption(
            label: 'Cash on Delivery',
            selected: !isCard,
            trailing: const Icon(Icons.payments_outlined, size: 20),
            onTap: () => setState(() => _paymentMethod = PaymentMethod.cashOnDelivery),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final subtotal = '\$${_subtotal.toStringAsFixed(2)}';

    return _SectionCard(
      color: AppColors.surfaceContainer,
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Order Summary', style: AppTextStyles.title),
          ),
          const SizedBox(height: 12),
          _summaryRow('Subtotal ($_itemCount ${_itemCount == 1 ? 'item' : 'items'})', subtotal),
          const SizedBox(height: 10),
          _summaryRow(
            'Shipping',
            'Free',
            valueStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.tertiary,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.outline, height: 1),
          ),
          Row(
            children: [
              const Expanded(
                child: Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              Text(subtotal, style: AppTextStyles.price.copyWith(fontSize: 22)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {TextStyle? valueStyle}) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        Text(value, style: valueStyle ?? AppTextStyles.body),
      ],
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.outline),
    );
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFFFF0EB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final Color color;

  const _SectionCard({required this.child, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String label;
  final bool selected;
  final Widget trailing;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.label,
    required this.selected,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _AddressEditSheet extends StatefulWidget {
  final String initialName;
  final String initialAddress;
  final InputDecoration Function(String hint) fieldDecoration;

  const _AddressEditSheet({
    required this.initialName,
    required this.initialAddress,
    required this.fieldDecoration,
  });

  @override
  State<_AddressEditSheet> createState() => _AddressEditSheetState();
}

class _AddressEditSheetState extends State<_AddressEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _addressController = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final address = _addressController.text.trim();

    if (name.isEmpty || address.isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.pop(context, {'name': name, 'address': address});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.location_on_outlined, size: 20),
                SizedBox(width: 8),
                Text('Shipping Address', style: AppTextStyles.title),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Full Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: widget.fieldDecoration('Full name').copyWith(
                errorText: _showErrors && _nameController.text.trim().isEmpty
                    ? 'Please enter your name'
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            const Text('Address', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _addressController,
              maxLines: 2,
              decoration: widget.fieldDecoration('Street, city, zip code').copyWith(
                errorText: _showErrors && _addressController.text.trim().isEmpty
                    ? 'Please enter your address'
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Save Address')),
          ],
        ),
      ),
    );
  }
}
