import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flax/core/data/data_provider.dart';
import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/shared_preferences.dart';
import 'package:flax/utils/logger.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/device_session_model.dart';
import 'package:provider/provider.dart';

class LoginProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  bool _authenticating = false;
  bool get authenticating => _authenticating;

  bool _hidePassword = true;
  bool get hidePassword => _hidePassword;

  String? phoneError;
  String? passwordError;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  void togglePasswordVisibility() {
    _hidePassword = !_hidePassword;
    notifyListeners();
  }

  void onPasswordChanged(String value) {
    passwordError = null;
    notifyListeners();
  }

  void onPhoneChanged(String value) {
    phoneError = null;
    notifyListeners();
  }

  bool _validateLoginFields(BuildContext context) {
    bool isValid = true;
    phoneError = null;
    passwordError = null;
    final phone = phoneController.text.trim();
    final password = passwordController.text.trim();
    String snackBarMessage = "Please check all fields and try again.";

    if (phone.isEmpty) {
      phoneError = "Phone number is required";
      isValid = false;
      snackBarMessage = "Please fill all fields.";
    } else {
      final isPhone = RegExp(r'^\d{10}$').hasMatch(phone);
      if (!isPhone) {
        phoneError = "Invalid phone number format";
        isValid = false;
        snackBarMessage = phoneError!;
      }
    }

    if (password.isEmpty) {
      passwordError = "Password is required";
      isValid = false;
      if (phone.isEmpty) {
        snackBarMessage = "Please fill all fields.";
      }
    }

    notifyListeners();

    if (!isValid) {
      showTopSnackBar(context, message: snackBarMessage, type: AppSnackType.error);
    }

    return isValid;
  }

  Future<void> login(BuildContext context) async {
    if (!_validateLoginFields(context)) {
      return;
    }

    _setAuthenticating(true);
    _unfocusFields();

    try {
      final phone = phoneController.text.trim();

      Seller? seller;
        seller = await _userService.getSellerByPhone(phone);

      if (seller == null) {
        showTopSnackBar(context, message: "Invalid credentials.", type: AppSnackType.error);
        _setAuthenticating(false);
        return;
      }

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: seller.email,
        password: passwordController.text.trim(),
      );
      final user = userCredential.user;
      if (user == null) throw Exception("Authentication failed, user not found.");

      if (seller.status.toLowerCase() != 'active') {
        await _auth.signOut();
        showTopSnackBar(context, message: "Your account is suspended. Contact Admin.", type: AppSnackType.error);
        _setAuthenticating(false);
        return;
      }

      await _registerDeviceSession(user.uid);

      final updatedSeller = await _userService.getSeller(user.uid);
      if (updatedSeller == null) {
        throw Exception("Failed to fetch updated user data after login.");
      }

      await UserSharedPreferences.saveUserSession(user: updatedSeller, role: UserRole.seller);

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setCurrentUser(updatedSeller);

      try {
        await Provider.of<StoreProvider>(context, listen: false).refreshStore();
        await Provider.of<DataProvider>(context, listen: false).init(forced: true);
      } catch (e) {
        logger.w("Background data fetch warning: $e");
      }

      passwordController.clear();

      Navigator.pushNamedAndRemoveUntil(context, RoutePath.homeScreen, (route) => false);
      showTopSnackBar(context, message: "Login Successful", type: AppSnackType.success);

    } on FirebaseAuthException catch (e) {
      _handleAuthException(context, e);
    } catch (e) {
      logger.e("Login Exception: $e");
      showTopSnackBar(context, message: "An error occurred. Please try again.", type: AppSnackType.error);
    } finally {
      _setAuthenticating(false);
    }
  }

  Future<void> _registerDeviceSession(String uid) async {
    try {
      final deviceId = await getDeviceId();

      String? fcmToken;
      try {
        NotificationSettings settings = await FirebaseMessaging.instance.requestPermission();
        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          fcmToken = await FirebaseMessaging.instance.getToken();
        }
      } catch (e) {
        logger.w("Failed to fetch FCM token during login: $e");
      }

      final newSession = DeviceSession(
        deviceId: deviceId,
        deviceName: await getDeviceName(),
        deviceType: await getDeviceType(),
        ipAddress: await getIpAddress(),
        lastLogin: DateTime.now().millisecondsSinceEpoch,
      );

      await _userService.updateDeviceSession(uid, newSession, UserRole.seller, fcmToken: fcmToken);
    } catch (e) {
      logger.e("Failed to register device session: $e");
    }
  }

  Future<void> logoutUser(BuildContext context) async {
    try {
      if (_auth.currentUser != null) {
        String uid = _auth.currentUser!.uid;
        String deviceId = await getDeviceId();

        await _userService.removeDeviceSession(uid, deviceId, UserRole.seller);
      }

      await _auth.signOut();
      await UserSharedPreferences.clear();

      Provider.of<UserProvider>(context, listen: false).clearUser();
      Provider.of<StoreProvider>(context, listen: false).clearStore();
      Provider.of<DataProvider>(context, listen: false).clear();

      phoneController.clear();
      passwordController.clear();

      Navigator.pushNamedAndRemoveUntil(context, RoutePath.loginScreen, (route) => false);

    } catch (e) {
      logger.e("Logout Error: $e");
      showTopSnackBar(context, message: "Logout failed. Please try again.", type: AppSnackType.error);
    }
  }

  Future<void> logoutFromOtherDevices(BuildContext context) async {
    try {
      if (_auth.currentUser == null) return;

      final String uid = _auth.currentUser!.uid;
      final String deviceId = await getDeviceId();
      final String? fcmToken = await FirebaseMessaging.instance.getToken();

      await _userService.removeAllOtherDeviceSessions(uid, deviceId, fcmToken);

      await Provider.of<UserProvider>(context, listen: false).refreshUser();

      showTopSnackBar(context, message: "Logged out from all other devices.", type: AppSnackType.success);
      Navigator.pop(context);

    } catch (e) {
      logger.e("Logout from other devices error: $e");
      showTopSnackBar(context, message: "An error occurred.", type: AppSnackType.error);
    }
  }

  void _handleAuthException(BuildContext context, FirebaseAuthException e) {
    logger.e("Auth Error: ${e.code} - ${e.message}");
    String message = "Login Failed";
    if (e.code == 'invalid-email' || e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
      message = "Invalid credentials.";
    } else if (e.code == 'user-disabled') {
      message = "This account has been disabled.";
    } else if (e.code == 'too-many-requests') {
      message = "Too many attempts. Try again later.";
    }
    showTopSnackBar(context, message: message, type: AppSnackType.error);
  }

  void _setAuthenticating(bool value) {
    _authenticating = value;
    notifyListeners();
  }

  void _unfocusFields() {
    phoneFocusNode.unfocus();
    passwordFocusNode.unfocus();
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    phoneFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }
}