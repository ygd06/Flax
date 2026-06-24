import 'dart:async';
import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/services/item_service.dart';
import 'package:flax/features/items/providers/category_provider.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:flutter/material.dart';

class CatalogTabProvider extends ChangeNotifier {
  final StoreProvider _storeProvider;
  final CategoryProvider _categoryProvider;
  final ItemService _itemService = ItemService();

  List<ItemModel> _allItems = [];
  List<ItemModel> publishedItems = [];

  bool _isLoadingItems = false;
  bool get isLoadingItems => _isLoadingItems;

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  Timer? _debounce;
  String? _selectedCategoryId;

  CatalogTabProvider(this._storeProvider, this._categoryProvider) {
    searchController.addListener(_onSearchChanged);
    loadStoreItems();
  }

  void loadStoreItems() async {
    if (_storeProvider.store == null || _allItems.isNotEmpty) return;

    _isLoadingItems = true;
    notifyListeners();

    _allItems = await _itemService.getItemsByStore(_storeProvider.store!.id);
    publishedItems = _allItems;

    _isLoadingItems = false;
    notifyListeners();
  }

  Future<void> refreshItems() async {
    try {
      _allItems = await _itemService.getItemsByStore(_storeProvider.store!.id);
      _applyAllFilters();
    } catch (e) {
      logger.e("Failed to refresh items: $e");
    }
  }

  void _onSearchChanged() {
    if (searchController.text.isNotEmpty) {
      _categoryProvider.resetToRoot();
      _selectedCategoryId = null;
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _applyAllFilters();
    });
  }

  void clearSearch() {
    searchController.clear();
    searchFocusNode.unfocus();
    _categoryProvider.resetToRoot();
    _selectedCategoryId = null;
    _applyAllFilters();
  }

  void filterItemsByCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    _applyAllFilters();
  }

  void _applyAllFilters() {
    List<ItemModel> filtered = _allItems;

    if (_selectedCategoryId != null && _selectedCategoryId != 'all') {
      filtered = filtered.where((item) {
        return item.categoryPath.contains(_selectedCategoryId!) ||
            item.primaryCategoryId == _selectedCategoryId!;
      }).toList();
    }

    String query = searchController.text.toLowerCase().trim();
    if (query.isNotEmpty) {
      filtered = filtered.where((item) {
        final itemName = item.name.toLowerCase();
        final brand = item.brand.toLowerCase();
        final sku = item.sku.toLowerCase();

        final hasKeywordMatch = item.searchKeywords.any(
                (k) => k.toLowerCase().contains(query)
        );

        return itemName.contains(query) ||
            brand.contains(query) ||
            sku.contains(query) ||
            hasKeywordMatch;
      }).toList();
    }

    publishedItems = filtered;
    notifyListeners();
  }

  void unfocusAll() {
    searchFocusNode.unfocus();
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }
}