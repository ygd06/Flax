import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flax/core/services/app_data_service.dart';
import 'package:flax/core/services/category_service.dart';
import 'package:flax/core/services/item_service.dart';
import 'package:flax/models/app_model.dart';
import 'package:flax/models/category_model.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:flutter/material.dart';

class ManageCategoriesProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();
  final AppDataService _appDataService = AppDataService();
  final ItemService _itemService = ItemService();

  // --- UI State ---
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- Data ---
  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  List<ItemModel> _items = [];
  List<ItemModel> get items => _items;

  // --- Navigation State ---
  // We keep track of where we are for the breadcrumb UI
  List<Map<String, String?>> _breadcrumbs = [{'name': 'Root', 'id': null}];
  List<Map<String, String?>> get breadcrumbs => _breadcrumbs;

  String? get currentParentId => _breadcrumbs.last['id'];
  String get currentParentName => _breadcrumbs.last['name']!;

  // --- Add/Edit Dialog State ---
  late TextEditingController categoryNameController;
  late FocusNode categoryNameFocusNode;
  String? categoryNameError;
  File? imageFile;
  bool isSaveButtonEnabled = false;

  ManageCategoriesProvider() {
    // REMOVED: fetchCategories();
    // We do NOT fetch automatically. The UI must call init().
    _initDialogControllers();
  }

  /// Initializer for the Root Screen
  void initRoot() {
    _breadcrumbs = [{'name': 'Root', 'id': null}];
    fetchCategories(parentId: null);
  }

  /// Initializer for Sub-Category Screens
  // UPDATED initSubCategory
  void initSubCategory(String id, String name, List<Map<String, String?>> parentBreadcrumbs) {
    // We inherit breadcrumbs from the previous screen to maintain the full path
    _breadcrumbs = List.from(parentBreadcrumbs);
    _breadcrumbs.add({'name': name, 'id': id});

    fetchCategories(parentId: id);
    fetchItems(id); // Fetch items for this specific category
  }
  @override
  void dispose() {
    _disposeDialogControllers();
    super.dispose();
  }

  // --- Dialog State Management ---

  void _initDialogControllers() {
    categoryNameController = TextEditingController();
    categoryNameFocusNode = FocusNode();
    categoryNameError = null;
    imageFile = null;
    isSaveButtonEnabled = false;
  }

  void _disposeDialogControllers() {
    categoryNameController.dispose();
    categoryNameFocusNode.dispose();
  }

  void clearAddCategoryState() {
    _initDialogControllers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void onCategoryNameChanged(String value) {
    if (categoryNameError != null) {
      categoryNameError = null;
    }
    isSaveButtonEnabled = value.trim().isNotEmpty;
    notifyListeners();
  }

  Future<void> pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.single.path != null) {
      imageFile = File(result.files.single.path!);
      notifyListeners();
    }
  }

  // --- Service Calls ---

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> fetchCategories({String? parentId}) async {
    _setLoading(true);
    try {
      // This will now correctly fetch either Root (null) or Sub (id)
      _categories = await _categoryService.getCategories(parentId: parentId);
    } catch (e) {
      logger.e("Error fetching categories: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addCategory() async {
    if (!isSaveButtonEnabled) return false;

    _setLoading(true);
    try {
      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await _categoryService.uploadCategoryImage(imageFile!);
      }

      final newCategory = CategoryModel(
        id: '',
        name: categoryNameController.text.trim(),
        parentId: currentParentId, // Uses the ID set in init()
        imageUrl: imageUrl,
        level: _breadcrumbs.length - 1,
        slug: categoryNameController.text.trim().toLowerCase().replaceAll(' ', '-'),
      );

      final newCategoryId = await _categoryService.addCategory(newCategory);

      // Only add to Featured/AppData if it is a Root category
      if (currentParentId == null) {
        final featuredCategory = FeaturedCategory(
          categoryId: newCategoryId,
          name: newCategory.name,
          image: newCategory.imageUrl,
        );
        await _appDataService.addFeaturedCategory(featuredCategory);
      }

      // Refresh the list
      await fetchCategories(parentId: currentParentId);
      return true;
    } catch (e) {
      logger.e("Error adding category: $e");
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteCategory(CategoryModel category) async {
    _setLoading(true);
    try {
      if (category.imageUrl.isNotEmpty) {
        await _categoryService.deleteFileFromUrl(category.imageUrl);
      }

      if (category.parentId == null) {
        await _appDataService.removeFeaturedCategory(category.id);
      }

      await _categoryService.deleteCategory(category.id);
      await fetchCategories(parentId: currentParentId);
    } catch (e) {
      logger.e("Error deleting category: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchItems(String categoryId) async {
    try {
      _items = await _itemService.getItemsByCategory(categoryId);
      notifyListeners();
    } catch (e) {
      logger.e("Error fetching items: $e");
    }
  }

  List<String> getCategoryPathIds() {
    return _breadcrumbs
        .where((b) => b['id'] != null)
        .map((b) => b['id']!)
        .toList();
  }
}