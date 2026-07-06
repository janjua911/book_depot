import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<CategoryModel> _categories = [];
  CategoryModel? _selectedCategory;
  bool _isLoading = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  CategoryModel? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCategories() async {
    _setLoading(true);
    try {
      final response = await _supabase
          .from(AppConstants.categoriesTable)
          .select()
          .order('name');

      _categories = (response as List<dynamic>)
          .map((e) => CategoryModel.fromJson(e))
          .toList();
      _error = null;
    } catch (e) {
      _error = 'Failed to load categories: $e';
      debugPrint(_error);
    }
    _setLoading(false);
  }

  void selectCategory(CategoryModel? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<bool> addCategory(CategoryModel category) async {
    _setLoading(true);
    try {
      await _supabase.from(AppConstants.categoriesTable).insert(category.toJson());
      await fetchCategories();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to add category: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateCategory(CategoryModel category) async {
    _setLoading(true);
    try {
      await _supabase
          .from(AppConstants.categoriesTable)
          .update(category.toJson())
          .eq('id', category.id);
      await fetchCategories();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to update category: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    _setLoading(true);
    try {
      await _supabase
          .from(AppConstants.categoriesTable)
          .delete()
          .eq('id', categoryId);
      await fetchCategories();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to delete category: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}