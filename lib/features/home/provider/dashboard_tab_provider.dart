import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flutter/material.dart';

class DashboardProvider extends ChangeNotifier {
  final StoreProvider _storeProvider;
  final UserProvider _userProvider;

  DashboardProvider(this._storeProvider, this._userProvider);

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  Future<void> refreshDashboard() async {
    _isRefreshing = true;
    notifyListeners();

    await Future.wait([
      _userProvider.refreshUser(),
      _storeProvider.refreshStore(),
    ]);

    _isRefreshing = false;
    notifyListeners();
  }
}