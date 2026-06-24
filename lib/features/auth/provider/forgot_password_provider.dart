import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flutter/material.dart';

enum ForgotPasswordStep { phoneInput, otpInput, passwordReset }

class ForgotPasswordProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // State Management
  ForgotPasswordStep _currentStep = ForgotPasswordStep.phoneInput;
  ForgotPasswordStep get currentStep => _currentStep;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hidePassword = true;
  bool get hidePassword => _hidePassword;

  // Controllers
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final FocusNode phoneFocus = FocusNode();
  final FocusNode otpFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode confirmPasswordFocus = FocusNode();

  // Errors
  String? phoneError;
  String? otpError;
  String? passwordError;

  // OTP Timer Logic
  String? _verificationId;
  Timer? _timer;
  int _countdown = 60;
  int get countdown => _countdown;
  bool _isResendActive = false;
  bool get isResendActive => _isResendActive;

  // --- Actions ---

  void togglePasswordVisibility() {
    _hidePassword = !_hidePassword;
    notifyListeners();
  }

  void onInputChanged() {
    phoneError = null;
    otpError = null;
    passwordError = null;
    notifyListeners();
  }

  // Step 1: Verify Phone Exists & Send OTP
  Future<void> verifyPhoneAndSendOtp(BuildContext context) async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty || phone.length != 10) {
      phoneError = "Enter a valid 10-digit number";
      notifyListeners();
      return;
    }

    _setLoading(true);
    phoneFocus.unfocus();

    try {
      // 1. Check if user actually exists in Firestore
      Seller? seller = await _userService.getSellerByPhone(phone);

      if (seller == null) {
        showTopSnackBar(context, message: "No account found with this number.", type: AppSnackType.error);
        _setLoading(false);
        return;
      }

      // 2. Trigger Firebase Phone Auth
      await _auth.verifyPhoneNumber(
        phoneNumber: '+91$phone',
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android)
          otpController.text = credential.smsCode ?? '';
          await verifyOtpAndProceed(context);
        },
        verificationFailed: (FirebaseAuthException e) {
          logger.e("Verify Phone Failed: ${e.message}");
          String msg = "Verification failed. Try again.";
          if (e.code == 'invalid-phone-number') msg = "Invalid phone number.";
          showTopSnackBar(context, message: msg, type: AppSnackType.error);
          _setLoading(false);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _startTimer();

          // Move UI to Step 2
          _currentStep = ForgotPasswordStep.otpInput;
          _setLoading(false);
          // Auto-focus logic can go here or in UI
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );

    } catch (e) {
      logger.e("Send OTP Error: $e");
      showTopSnackBar(context, message: "An unexpected error occurred.", type: AppSnackType.error);
      _setLoading(false);
    }
  }

  // Step 2: Verify OTP
  Future<void> verifyOtpAndProceed(BuildContext context) async {
    final otp = otpController.text.trim();
    if (otp.length != 6) {
      otpError = "Enter a 6-digit code";
      notifyListeners();
      return;
    }

    if (_verificationId == null) return;
    _setLoading(true);
    otpFocus.unfocus();

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      // We must SIGN IN to update the password.
      // Since your SignUpProvider links the phone credential to the account,
      // signing in with phone credential gives us the correct User object.
      await _auth.signInWithCredential(credential);

      // Stop timer and move to Step 3
      _timer?.cancel();
      _currentStep = ForgotPasswordStep.passwordReset;
      _setLoading(false);

    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') {
        otpError = "Invalid OTP";
        showTopSnackBar(context, message: "Invalid OTP.", type: AppSnackType.error);
      } else {
        showTopSnackBar(context, message: e.message ?? "Verification failed.", type: AppSnackType.error);
      }
      _setLoading(false);
    }
  }

  // Step 3: Update Password
  Future<void> updatePassword(BuildContext context) async {
    final pass = passwordController.text.trim();
    final confirm = confirmPasswordController.text.trim();

    if (pass.length < 6) {
      passwordError = "Password must be at least 6 characters";
      notifyListeners();
      return;
    }
    if (pass != confirm) {
      passwordError = "Passwords do not match";
      notifyListeners();
      return;
    }

    _setLoading(true);
    passwordFocus.unfocus();

    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        await currentUser.updatePassword(pass);

        // Success! Now sign out so they can log in cleanly with new creds
        await _auth.signOut();

        if (context.mounted) {
          showTopSnackBar(context, message: "Password updated successfully! Please login.", type: AppSnackType.success);
          Navigator.pop(context); // Return to Login Screen
        }
      } else {
        throw Exception("User session lost.");
      }
    } on FirebaseAuthException catch (e) {
      String msg = "Failed to update password.";
      if (e.code == 'weak-password') msg = "Password is too weak.";
      if (e.code == 'requires-recent-login') msg = "Session expired. Please start over.";
      showTopSnackBar(context, message: msg, type: AppSnackType.error);
    } catch (e) {
      showTopSnackBar(context, message: "Unexpected error.", type: AppSnackType.error);
    } finally {
      _setLoading(false);
    }
  }

  void resendOtp(BuildContext context) {
    if (_isResendActive) {
      verifyPhoneAndSendOtp(context);
    }
  }

  void goBackStep(BuildContext context) {
    if (_currentStep == ForgotPasswordStep.otpInput) {
      _currentStep = ForgotPasswordStep.phoneInput;
      _timer?.cancel();
      otpController.clear();
      notifyListeners();
    } else if (_currentStep == ForgotPasswordStep.passwordReset) {
      // Usually we don't allow going back from password reset to OTP
      // as the OTP is one-time use. They should restart.
      Navigator.pop(context);
    }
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

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneFocus.dispose();
    otpFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }
}