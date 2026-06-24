import 'package:flax/core/services/store_service.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/models/store_model.dart';
import 'package:flutter/material.dart';

class StoreScreenProvider extends ChangeNotifier {
  final StoreService _storeService = StoreService();
  final String storeId;

  StoreModel? _store;
  StoreModel? get store => _store;

  final List<ItemModel> _items = [];
  List<ItemModel> get items => _items;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isLoadingItems = false;
  bool get isLoadingItems => _isLoadingItems;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  StoreScreenProvider(this.storeId) {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    try {
      _store = await _storeService.getStore(storeId);

      if (_store != null) {
        // Initial load: Fetch first 4 items
        await _loadItems(limit: 4);
      } else {
        _errorMessage = "Store not found.";
      }
    } catch (e) {
      _errorMessage = "Failed to load store profile.";
      debugPrint("Error loading store: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadItems({required int limit}) async {
    _isLoadingItems = true;
    notifyListeners();
    try {
      final newItems = await _storeService.getItemsByStore(storeId, limit: limit);
      _items.clear();
      _items.addAll(newItems);

      if (newItems.length < limit) {
        _hasMore = false;
      }
    } catch (e) {
      debugPrint("Error loading store items: $e");
    } finally {
      _isLoadingItems = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreItems() async {
    if (_isLoadingMore || !_hasMore || _items.isEmpty) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      // Fetch next 10 items
      final lastCreatedAt = _items.last.createdAt;
      final newItems = await _storeService.getItemsByStore(
          storeId,
          limit: 10,
          lastCreatedAt: lastCreatedAt
      );

      if (newItems.isNotEmpty) {
        _items.addAll(newItems);
        if (newItems.length < 10) {
          _hasMore = false;
        }
      } else {
        _hasMore = false;
      }
    } catch (e) {
      debugPrint("Error loading more items: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _items.clear();
    _hasMore = true;
    await _init();
  }
}