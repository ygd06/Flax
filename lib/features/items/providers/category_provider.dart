import 'package:flax/core/services/category_service.dart';
import 'package:flax/models/category_model.dart';
import 'package:flutter/material.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  List<CategoryModel> _displayCategories = [];
  List<CategoryModel> get displayCategories => _displayCategories;

  CategoryModel? _selectedCategory;
  CategoryModel? get selectedCategory => _selectedCategory;

  CategoryModel? _currentParent;
  CategoryModel? get currentParent => _currentParent;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  CategoryProvider() {
    _fetchAllCategories();
  }

  Future<void> _fetchAllCategories() async {
    _isLoading = true;
    notifyListeners();

    _categories = await _categoryService.getAllCategories();
    _rebuildDisplayCategories(null);

    _isLoading = false;
    notifyListeners();
  }

  void _rebuildDisplayCategories(CategoryModel? parent) {
    _currentParent = parent;

    _displayCategories = _categories.where((c) => c.parentId == parent?.id).toList();

    _displayCategories.insert(
      0,
      CategoryModel(
          id: 'all',
          name: 'All',
          slug: 'all',
          parentId: parent?.id
      ),
    );

    if (_selectedCategory != null && !_displayCategories.any((c) => c.id == _selectedCategory!.id)) {
      _selectedCategory = _displayCategories.first;
    } else {
      _selectedCategory ??= _displayCategories.first;
    }

    notifyListeners();
  }

  void onCategorySelected(CategoryModel category) {
    if (category.id == _selectedCategory?.id) return;

    if (category.id == 'all') {
      if (category.parentId == null) {
        _selectedCategory = category;
        _rebuildDisplayCategories(null);
      } else {
        final parent = _categories.firstWhere((c) => c.id == category.parentId);
        _selectedCategory = parent;

        final grandParent = _findParent(parent.parentId);
        _rebuildDisplayCategories(grandParent);
      }
      notifyListeners();
      return;
    }

    _selectedCategory = category;

    final children = _categories.where((c) => c.parentId == category.id).toList();
    if (children.isNotEmpty) {
      _rebuildDisplayCategories(category);
    }
    notifyListeners();
  }

  void onBreadcrumbSelected(CategoryModel? category) {
    _rebuildDisplayCategories(category);
    _selectedCategory = _displayCategories.first;
    notifyListeners();
  }

  void resetToRoot() {
    _rebuildDisplayCategories(null);
    _selectedCategory = _displayCategories.first;
    notifyListeners();
  }

  CategoryModel? _findParent(String? parentId) {
    if (parentId == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == parentId);
    } catch (e) {
      return null;
    }
  }

  List<CategoryModel> get breadcrumbs {
    List<CategoryModel> path = [];

    CategoryModel? curr = _currentParent;
    while (curr != null) {
      path.add(curr);
      curr = _findParent(curr.parentId);
    }

    path.add(CategoryModel(id: 'root', name: 'All Categories', slug: 'root'));

    return path.reversed.toList();
  }
}