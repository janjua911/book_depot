// lib/providers/product_provider.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<ProductModel> _products = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _newArrivals = [];
  List<ProductModel> _searchResults = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _error;

  List<ProductModel> get products => _products;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get newArrivals => _newArrivals;
  List<ProductModel> get searchResults => _searchResults;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProducts({String? category, String? searchQuery}) async {
    _setLoading(true);
    try {
      var query = _supabase
          .from(AppConstants.productsTable)
          .select()
          .eq('is_active', true);

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('name', '%$searchQuery%');
      }

      final response = await query.order('created_at', ascending: false);
      
      _products = (response as List<dynamic>)
          .map((e) => ProductModel.fromJson(e))
          .toList();

      _featuredProducts = _products.where((p) => p.isFeatured).toList();
      _newArrivals = _products.take(10).toList();

      _error = null;
    } catch (e) {
      _error = 'Failed to load products: $e';
      debugPrint(_error);
    }
    _setLoading(false);
  }

  Future<void> fetchProductById(String productId) async {
    _setLoading(true);
    try {
      final response = await _supabase
          .from(AppConstants.productsTable)
          .select()
          .eq('id', productId)
          .single();

      _selectedProduct = ProductModel.fromJson(response);
      _error = null;
    } catch (e) {
      _error = 'Failed to load product: $e';
      debugPrint(_error);
    }
    _setLoading(false);
  }

  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      final response = await _supabase
          .from(AppConstants.productsTable)
          .select()
          .eq('is_active', true)
          .or('name.ilike.%$query%,author.ilike.%$query%,isbn.ilike.%$query%');

      _searchResults = (response as List<dynamic>)
          .map((e) => ProductModel.fromJson(e))
          .toList();
      _error = null;
    } catch (e) {
      _error = 'Search failed: $e';
      debugPrint(_error);
    }
    _setLoading(false);
  }

  Future<bool> addProduct(ProductModel product) async {
    _setLoading(true);
    try {
      await _supabase.from(AppConstants.productsTable).insert(product.toJson());
      await fetchProducts();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to add product: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    _setLoading(true);
    try {
      await _supabase
          .from(AppConstants.productsTable)
          .update(product.toJson())
          .eq('id', product.id);
      await fetchProducts();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to update product: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    _setLoading(true);
    try {
      await _supabase
          .from(AppConstants.productsTable)
          .update({'is_active': false})
          .eq('id', productId);
      await fetchProducts();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to delete product: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateStock(String productId, int newStock) async {
    try {
      await _supabase
          .from(AppConstants.productsTable)
          .update({'stock_quantity': newStock})
          .eq('id', productId);
      await fetchProducts();
      return true;
    } catch (e) {
      debugPrint('Stock update error: $e');
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}