import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com/products';

  static const Map<String, String> categories = {
    'Beauty': 'beauty',
    'Fragrances': 'fragrances',
    'Skin Care': 'skin-care',
  };

  static String categoryLabel(String? slug) {
    if (slug == null || slug.isEmpty) return '';
    for (final entry in categories.entries) {
      if (entry.value == slug) return entry.key;
    }
    return slug
        .split('-')
        .map((word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Future<ProductModel> _getProductModel(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      return ProductModel.fromJson(json);
    } else {
      throw Exception('Failed to load products (${response.statusCode})');
    }
  }

  Future<List<Products>> fetchAllProducts() async {
    final model = await _getProductModel(baseUrl);
    return model.products ?? [];
  }

  Future<List<Products>> fetchProductsByCategory(String category) async {
    final model = await _getProductModel('$baseUrl/category/$category');
    return model.products ?? [];
  }

  Future<List<Products>> fetchCatalogProducts() async {
    final List<Products> result = [];
    for (final category in categories.values) {
      final products = await fetchProductsByCategory(category);
      result.addAll(products);
    }
    return result;
  }

  Future<Products> fetchProductById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return Products.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load product $id (${response.statusCode})');
    }
  }
}
