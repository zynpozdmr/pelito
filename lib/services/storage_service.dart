import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class CartItem {
  final Products product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get totalPrice => (product.price ?? 0) * quantity;

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Products.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
    );
  }
}

class StorageService {
  static const String _cartKey = 'pelito_cart';
  static const String _favoritesKey = 'pelito_favorites';
  static const String _usernameKey = 'pelito_username';

  Future<List<CartItem>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartString = prefs.getString(_cartKey);
    if (cartString == null) return [];

    final List<dynamic> decoded = jsonDecode(cartString);
    return decoded.map((item) => CartItem.fromJson(item)).toList();
  }

  Future<void> saveCart(List<CartItem> cart) async {
    final prefs = await SharedPreferences.getInstance();
    final String cartString = jsonEncode(cart.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, cartString);
  }

  Future<List<CartItem>> addToCart(Products product) async {
    final cart = await getCart();
    final index = cart.indexWhere((item) => item.product.id == product.id);

    if (index != -1) {
      cart[index].quantity++;
    } else {
      cart.add(CartItem(product: product));
    }

    await saveCart(cart);
    return cart;
  }

  Future<List<CartItem>> updateQuantity(int productId, int quantity) async {
    final cart = await getCart();
    final index = cart.indexWhere((item) => item.product.id == productId);

    if (index != -1) {
      if (quantity <= 0) {
        cart.removeAt(index);
      } else {
        cart[index].quantity = quantity;
      }
      await saveCart(cart);
    }
    return cart;
  }

  Future<List<CartItem>> removeFromCart(int productId) async {
    return updateQuantity(productId, 0);
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  Future<int> getCartCount() async {
    final cart = await getCart();
    int count = 0;
    for (final item in cart) {
      count += item.quantity;
    }
    return count;
  }

  Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> ids = prefs.getStringList(_favoritesKey) ?? [];
    return ids.map((id) => int.parse(id)).toList();
  }

  Future<bool> isFavorite(int productId) async {
    final ids = await getFavoriteIds();
    return ids.contains(productId);
  }

  Future<bool> toggleFavorite(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getFavoriteIds();

    final bool nowFavorite;
    if (ids.contains(productId)) {
      ids.remove(productId);
      nowFavorite = false;
    } else {
      ids.add(productId);
      nowFavorite = true;
    }

    await prefs.setStringList(_favoritesKey, ids.map((id) => id.toString()).toList());
    return nowFavorite;
  }

  Future<void> saveUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, username);
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey);
  }
}
