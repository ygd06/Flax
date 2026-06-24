import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditProfileProvider extends ChangeNotifier {
  final UserService _userService = UserService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late Seller _originalSeller;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- Main Profile Controllers & Nodes ---
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController businessIdController = TextEditingController();
  final TextEditingController verificationController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode businessIdFocusNode = FocusNode();
  final FocusNode verificationFocusNode = FocusNode();
  String? nameError;

  // --- Phone Update OTP Flow State ---
  final TextEditingController newPhoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final FocusNode newPhoneFocusNode = FocusNode();
  final FocusNode otpFocusNode = FocusNode();
  String? newPhoneError;
  bool _isSendingOtp = false;
  bool get isSendingOtp => _isSendingOtp;
  bool _isVerifyingOtp = false;
  bool get isVerifyingOtp => _isVerifyingOtp;
  String? _verificationId;
  Timer? _timer;
  int _countdown = 60;
  int get countdown => _countdown;
  bool _isResendActive = false;
  bool get isResendActive => _isResendActive;


  void init(Seller seller) {
    _originalSeller = seller;
    nameController.text = seller.name;
    emailController.text = seller.email.contains("seller.flax.com") ? "Email not added yet" : seller.email;
    phoneController.text = seller.phone;
    businessIdController.text = seller.businessId.isEmpty ? "Not Assigned" : seller.businessId.toUpperCase();
    verificationController.text = seller.verification.toUpperCase();
  }

  Future<void> updateProfile(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    final newName = nameController.text.trim();
    nameError = null;

    if (newName.isEmpty) {
      nameError = "Name cannot be empty.";
      _isLoading = false;
      notifyListeners();
      return;
    }

    if (newName == _originalSeller.name) {
      showTopSnackBar(context,
          message: "No changes detected.", type: AppSnackType.info);
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final updatedSeller = _originalSeller.copyWith(name: newName);
      await _userService.updateSellerData(updatedSeller);

      _originalSeller = updatedSeller;
      await Provider.of<UserProvider>(context, listen: false).refreshUser();

      showTopSnackBar(context,
          message: "Profile updated successfully!", type: AppSnackType.success);
      Navigator.of(context).pop();
    } catch (e) {
      logger.e("Profile Update Exception: $e");
      showTopSnackBar(context,
          message: "Failed to update profile. Please try again.",
          type: AppSnackType.error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendUpdatePhoneOtp(BuildContext context, {required VoidCallback onCodeSent}) async {
    newPhoneError = null;
    final newPhone = newPhoneController.text.trim();
    if (newPhone.isEmpty || !RegExp(r'^\d{10}$').hasMatch(newPhone)) {
      newPhoneError = "Please enter a valid 10-digit number.";
      notifyListeners();
      return;
    }
    if (newPhone == _originalSeller.phone) {
      newPhoneError = "This is already your current phone number.";
      notifyListeners();
      return;
    }

    _isSendingOtp = true;
    notifyListeners();

    await _auth.verifyPhoneNumber(
      phoneNumber: '+91$newPhone',
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {
        logger.e("Phone verification failed: ${e.message}");
        showTopSnackBar(context, message: "Failed to send OTP. Please try again.", type: AppSnackType.error);
        _isSendingOtp = false;
        notifyListeners();
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _startTimer();
        onCodeSent();
        _isSendingOtp = false;
        notifyListeners();
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  Future<void> verifyOtpAndUpdatePhone(BuildContext context) async {
    if (otpController.text.trim().length != 6) {
      showTopSnackBar(context, message: "Please enter a valid 6-digit OTP.", type: AppSnackType.error);
      return;
    }
    if (_verificationId == null) return;

    _isVerifyingOtp = true;
    notifyListeners();

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpController.text.trim(),
      );

      await _auth.currentUser?.updatePhoneNumber(credential);

      final newPhone = newPhoneController.text.trim();
      final updatedSeller = _originalSeller.copyWith(phone: newPhone);
      await _userService.updateSellerData(updatedSeller);

      phoneController.text = newPhone;
      _originalSeller = updatedSeller;
      await Provider.of<UserProvider>(context, listen: false).refreshUser();

      showTopSnackBar(context, message: "Phone number updated successfully!", type: AppSnackType.success);
      Navigator.of(context).pop();
      Navigator.of(context).pop();

    } on FirebaseAuthException catch (e) {
      logger.e("OTP Verification Error: ${e.code} - ${e.message}");
      showTopSnackBar(context, message: "Invalid OTP. Please try again.", type: AppSnackType.error);
    } catch (e) {
      logger.e("Phone Update Exception: $e");
      showTopSnackBar(context, message: "An unexpected error occurred.", type: AppSnackType.error);
    } finally {
      _isVerifyingOtp = false;
      otpController.clear();
      notifyListeners();
    }
  }

  
  void onNewPhoneChanged(String value) {
    newPhoneError = null;
    notifyListeners();
  }

  void onOtpChanged(String value) {
    notifyListeners();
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

  void cancelOtpVerification() {
    _timer?.cancel();
    otpController.clear();
    newPhoneController.clear();
    _isResendActive = false;
    _isVerifyingOtp = false;
    notifyListeners();
  }

  @override
  void dispose() {
    // Main
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    businessIdController.dispose();
    verificationController.dispose();
    nameFocusNode.dispose();
    emailFocusNode.dispose();
    phoneFocusNode.dispose();
    businessIdFocusNode.dispose();
    verificationFocusNode.dispose();
    
    // Phone
    newPhoneController.dispose();
    otpController.dispose();
    newPhoneFocusNode.dispose();
    otpFocusNode.dispose();
    _timer?.cancel();

    super.dispose();
  }
}
