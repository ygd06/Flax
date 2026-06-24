import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/shared_preferences.dart';
import 'package:flax/utils/utils.dart'; // Import for getDeviceId
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  Seller? _seller;
  Seller? get seller => _seller;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  final UserService _userService = UserService();

  UserProvider() {
    _loadInitialUser();
  }

  Future<void> _loadInitialUser() async {
    _isLoading = true;
    notifyListeners();

    final uid = UserSharedPreferences.getUid();
    final role = UserSharedPreferences.getRole();

    if (uid != null && role == UserRole.seller) {
      final deviceId = await getDeviceId();
      String? fcmToken;
      try {
        NotificationSettings settings = await FirebaseMessaging.instance.requestPermission();
        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          fcmToken = await FirebaseMessaging.instance.getToken();
        }
      } catch (_) {}

      final bool isSessionValid = await _userService.verifyAndUpdateSession(
          uid: uid,
          deviceId: deviceId,
          fcmToken: fcmToken,
          role: UserRole.seller
      );

      if (isSessionValid) {
        _seller = await _userService.getSeller(uid);
      } else {
        await UserSharedPreferences.clear();
        _seller = null;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> removeDeviceSession(String deviceId) async {
    final uid = _seller?.uid;
    if (uid != null) {
      await _userService.removeDeviceSession(uid, deviceId, UserRole.seller);
      await refreshUser();
    }
  }

  Future<void> refreshUser() async {
    final uid = UserSharedPreferences.getUid();
    if (uid != null) {
      _seller = await _userService.getSeller(uid);
      notifyListeners();
    }
  }

  void setCurrentUser(Seller newSeller) {
    _seller = newSeller;
    notifyListeners();
  }

  void clearUser() {
    _seller = null;
    notifyListeners();
  }
}