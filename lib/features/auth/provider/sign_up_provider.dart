import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/utils/logger.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flutter/material.dart';

class SignUpProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hidePassword = true;
  bool get hidePassword => _hidePassword;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  final FocusNode otpFocusNode = FocusNode();

  String? nameError;
  String? otpError;
  String? phoneError;
  String? passwordError;

  String? _verificationId;
  Timer? _timer;
  int _countdown = 60;
  int get countdown => _countdown;
  bool _isResendActive = false;
  bool get isResendActive => _isResendActive;
  bool _isVerifyingOtp = false;
  bool get isVerifyingOtp => _isVerifyingOtp;


  void togglePasswordVisibility() {
    _hidePassword = !_hidePassword;
    notifyListeners();
  }

  void onInputChanged() {
    nameError = null;
    phoneError = null;
    passwordError = null;
    notifyListeners();
  }

  void onOtpChanged(String value) {
    otpError = null;
    notifyListeners();
  }

  bool _validateSignUpFields() {
    nameError = null;
    phoneError = null;
    passwordError = null;
    bool isValid = true;

    if (nameController.text.trim().isEmpty) {
      nameError = "Full name is required";
      isValid = false;
    }
    if (phoneController.text.trim().isEmpty) {
      phoneError = "Phone number is required";
      isValid = false;
    } else if (!RegExp(r'^\d{10}$').hasMatch(phoneController.text.trim())) {
      phoneError = "Phone number must be 10 digits";
      isValid = false;
    }
    if (passwordController.text.trim().isEmpty) {
      passwordError = "Password is required";
      isValid = false;
    } else if (passwordController.text.length < 6) {
      passwordError = "Password must be at least 6 characters";
      isValid = false;
    }
    
    notifyListeners();
    return isValid;
  }

  Future<void> sendOtp(BuildContext context, {required VoidCallback onCodeSent}) async {
    if (!_validateSignUpFields()) {
      showTopSnackBar(context, message: "Please fix the errors and try again.", type: AppSnackType.error);
      return;
    }

    _setLoading(true);
    _unfocusFields();

    final phone = phoneController.text.trim();
    Seller? existingSeller = await _userService.getSellerByPhone(phone);
    if (existingSeller != null) {
      showTopSnackBar(context, message: "An account with this phone number already exists.", type: AppSnackType.error);
      _setLoading(false);
      return;
    }

    await _auth.verifyPhoneNumber(
      phoneNumber: '+91$phone',
      verificationCompleted: (PhoneAuthCredential credential) async {
        otpController.text = credential.smsCode ?? '';
        await verifyOtpAndSignUp(context);
      },
      verificationFailed: (FirebaseAuthException e) {
        logger.e("Phone verification failed: ${e.code} - ${e.message}");
        showTopSnackBar(context, message: e.message ?? "Verification failed.", type: AppSnackType.error);
        _setLoading(false);
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _startTimer();
        onCodeSent();
        _setLoading(false);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }
  
  void _startTimer() {
    _isResendActive = false;
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        _countdown--;
      } else {
        _isResendActive = true;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  Future<void> verifyOtpAndSignUp(BuildContext context) async {
    if (otpController.text.trim().length != 6) {
      otpError = "Please enter a valid 6-digit OTP.";
      showTopSnackBar(context, message: "Please enter a valid 6-digit OTP.", type: AppSnackType.error);
      notifyListeners();
      return;
    }
    if (_verificationId == null) return;

    _isVerifyingOtp = true;
    notifyListeners();
    
    User? user;

    try {
      final dummyEmail = '${phoneController.text.trim()}@seller.flax.com';
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: dummyEmail,
        password: passwordController.text.trim(),
      );
      
      user = userCredential.user;
      if (user == null) throw Exception("Failed to create user object.");

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpController.text.trim(),
      );

      await user.linkWithCredential(credential);

      Seller newSeller = Seller(
        uid: user.uid,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        email: dummyEmail,
        businessId: '',
        createdOn: DateTime.now().millisecondsSinceEpoch,
        verification: 'unverified',
        status: 'Active',
      );
      await _userService.createUser(newSeller, UserRole.seller);

      await _auth.signOut();
      
      Navigator.of(context).pop();
      showTopSnackBar(context, message: "Account created! Please log in.", type: AppSnackType.success);
      Navigator.of(context).pushNamedAndRemoveUntil(RoutePath.loginScreen, (route) => false);

    } on FirebaseAuthException catch (e) {
      logger.e("OTP Verification Error: ${e.code} - ${e.message}");

      if (user != null) {
        await user.delete();
        logger.i("Deleted partially-created user (${user.uid}) due to linking failure.");
      }
      
      showTopSnackBar(context, message: "Invalid OTP. Please try again.", type: AppSnackType.error);
    } catch (e) {
      logger.e("SignUp Exception: $e");

      if (user != null) {
        await user.delete();
        logger.i("Deleted partially-created user (${user.uid}) due to a general error.");
      }

      showTopSnackBar(context, message: "An unexpected error occurred.", type: AppSnackType.error);
    } finally {
      _isVerifyingOtp = false;
      notifyListeners();
    }
  }

  void cancelOtpVerification() {
    logger.i("otp cancelled");
    _timer?.cancel();
    otpController.clear();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _unfocusFields() {
    nameFocusNode.unfocus();
    phoneFocusNode.unfocus();
    passwordFocusNode.unfocus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    nameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    otpController.dispose();
    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    passwordFocusNode.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }
}
