import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/admin_model.dart';
import 'package:flax/models/seller_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSharedPreferences {
  static late SharedPreferences _preferences;

  static const _keyUid = 'uid';
  static const _keyRole = 'user_role';
  static const _keyDisplayName = 'display_name';
  static const _keyEmail = 'email';
  static const _keyBusinessId = 'business_id';

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<void> saveUserSession({
    required dynamic user,
    required UserRole role,
  }) async {
    await clear();
    await _preferences.setString(_keyUid, user.uid);
    await _preferences.setString(_keyRole, role.name);

    if (user is Admin) {
      await _preferences.setString(_keyDisplayName, user.name);
      await _preferences.setString(_keyEmail, user.email);
    } else if (user is Seller) {
      await _preferences.setString(_keyDisplayName, user.name);
      await _preferences.setString(_keyEmail, user.email);
      await _preferences.setString(_keyBusinessId, user.businessId);
    }
  }

  static String? getUid() => _preferences.getString(_keyUid);
  static String? getDisplayName() => _preferences.getString(_keyDisplayName);
  static String? getEmail() => _preferences.getString(_keyEmail);

  static UserRole? getRole() {
    final roleString = _preferences.getString(_keyRole);
    if (roleString == null) return null;
    try {
      return UserRole.values.byName(roleString);
    } catch (_) {
      return null;
    }
  }

  
  static String? getBusinessId() => _preferences.getString(_keyBusinessId);

  static Future<void> clear() async {
    await _preferences.clear();
  }
}
