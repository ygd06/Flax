import 'package:flax/core/services/store_service.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/store_model.dart';
import 'package:flax/shared_preferences.dart';
import 'package:flutter/material.dart';

class StoreProvider extends ChangeNotifier {
  StoreModel? _store;
  StoreModel? get store => _store;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  final StoreService _storeService = StoreService();
  final UserService _userService = UserService();

  StoreProvider() {
    _loadInitialStore();
  }

  Future<void> _loadInitialStore() async {
    _isLoading = true;
    notifyListeners();

    final uid = UserSharedPreferences.getUid();
    final role = UserSharedPreferences.getRole();

    if (uid != null && role == UserRole.seller) {
      final seller = await _userService.getSeller(uid);
      if (seller != null && seller.businessId.isNotEmpty) {
        _store = await _storeService.getStore(seller.businessId);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshStore() async {
    _isLoading = true;
    notifyListeners();

    try {
      final uid = UserSharedPreferences.getUid();
      if (uid != null) {
        final seller = await _userService.getSeller(uid);
        if (seller != null && seller.businessId.isNotEmpty) {
          _store = await _storeService.getStore(seller.businessId);
        } else {
          _store = null;
        }
      }
    } catch (e) {
      _store = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCurrentStore(StoreModel newStore) {
    _store = newStore;
    notifyListeners();
  }

  void clearStore() {
    _store = null;
    notifyListeners();
  }
}
