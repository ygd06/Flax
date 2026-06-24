import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flax/core/services/store_service.dart';
import 'package:flax/core/services/user_service.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/models/store_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class StoreSetupProvider extends ChangeNotifier {
  final StoreService _storeService = StoreService();
  final UserService _userService = UserService();

  late Seller _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- Main Form State ---
  final Map<String, TextEditingController> _controllers = {
    'storeName': TextEditingController(), 'legalName': TextEditingController(), 'description': TextEditingController(),
    'primaryEmail': TextEditingController(), 'primaryPhone': TextEditingController(), 'website': TextEditingController(),
    'street': TextEditingController(), 'city': TextEditingController(), 'state': TextEditingController(),
    'zipCode': TextEditingController(), 'country': TextEditingController(),
    'gstNumber': TextEditingController(), 'panNumber': TextEditingController(), 'yearEstablished': TextEditingController(),
    'categories': TextEditingController(), 'defaultMinOrderAmount': TextEditingController(),
  };
  final Map<String, FocusNode> _focusNodes = { for (var k in const [
    'storeName', 'legalName', 'description', 'primaryEmail', 'primaryPhone', 'website',
    'street', 'city', 'state', 'zipCode', 'country', 'gstNumber', 'panNumber',
    'yearEstablished', 'categories', 'defaultMinOrderAmount'
  ]) k: FocusNode() };
  final Map<String, String?> _errors = {};

  TextEditingController getController(String name) => _controllers[name]!;
  FocusNode getFocusNode(String name) => _focusNodes[name]!;
  String? getError(String name) => _errors[name];

  String _businessType = 'Wholesaler';
  String get businessType => _businessType;

  void init(BuildContext context) {
    _currentUser = Provider.of<UserProvider>(context, listen: false).seller!;
    getController('primaryPhone').text = _currentUser.phone;
    getController('primaryEmail').text = _currentUser.email.contains("seller.flax.com") ? "" : _currentUser.email;
  }

  void onInputChanged(String fieldName) {
    if (_errors[fieldName] != null) {
      _errors[fieldName] = null;
      notifyListeners();
    }
  }

  void setBusinessType(String type) {
    _businessType = type;
    notifyListeners();
  }

  bool _validate() {
    _errors.clear();
    bool isValid = true;
    final requiredFields = {
      'storeName': "Store name", 'legalName': "Legal name", 'description': "Description",
      'primaryEmail': "Primary email", 'primaryPhone': "Primary phone",
      'street': "Street address", 'city': "City", 'state': "State", 'zipCode': "ZIP code", 'country': "Country"
    };

    requiredFields.forEach((key, name) {
      if (getController(key).text.trim().isEmpty) {
        _errors[key] = "$name is required";
        isValid = false;
      }
    });

    if (!_errors.containsKey('primaryEmail') && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(getController('primaryEmail').text.trim())) {
      _errors['primaryEmail'] = "Please enter a valid email";
      isValid = false;
    }
    if (!_errors.containsKey('primaryPhone') && !RegExp(r'^\d{10}$').hasMatch(getController('primaryPhone').text.trim())) {
      _errors['primaryPhone'] = "Please enter a valid 10-digit phone number";
      isValid = false;
    }
    final zipCode = getController('zipCode').text.trim();
    if (!_errors.containsKey('zipCode') && (RegExp(r'[^0-9]').hasMatch(zipCode) || zipCode.length < 5)) {
      _errors['zipCode'] = "Please enter a valid ZIP code";
      isValid = false;
    }

    final yearString = getController('yearEstablished').text.trim();
    if (yearString.isNotEmpty) {
      final year = int.tryParse(yearString);
      if (year == null || year < 1000 || year > DateTime.now().year) {
        _errors['yearEstablished'] = "Please enter a valid year";
        isValid = false;
      }
    }

    final minOrderString = getController('defaultMinOrderAmount').text.trim();
    if (minOrderString.isNotEmpty) {
      final minOrder = int.tryParse(minOrderString);
      if (minOrder == null || minOrder < 0) {
        _errors['defaultMinOrderAmount'] = "Value cannot be negative";
        isValid = false;
      }
    }
    notifyListeners();
    return isValid;
  }

  Future<void> createStore(BuildContext context) async {
    _unfocusFields();
    if (!_validate()) {
      showTopSnackBar(context, message: "Please fix the errors and try again.", type: AppSnackType.error);
      return;
    }

    _isLoading = true;
    notifyListeners();

    final storeId = const Uuid().v4();
    try {
      final store = StoreModel(
        id: storeId,
        ownerId: _currentUser.uid,
        storeName: getController('storeName').text.trim(),
        legalName: getController('legalName').text.trim(),
        description: getController('description').text.trim(),
        primaryEmail: getController('primaryEmail').text.trim(),
        primaryPhone: getController('primaryPhone').text.trim(),
        website: getController('website').text.trim(),
        address: StoreAddress(
          street: getController('street').text.trim(), city: getController('city').text.trim(),
          state: getController('state').text.trim(), zipCode: getController('zipCode').text.trim(),
          country: getController('country').text.trim(),
        ),
        businessInfo: BusinessInfo(
          businessType: _businessType, gstNumber: getController('gstNumber').text.trim(),
          panNumber: getController('panNumber').text.trim(),
          yearEstablished: int.tryParse(getController('yearEstablished').text.trim()) ?? 0,
        ),
        categories: getController('categories').text.trim().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        settings: StoreSettings(defaultMinQuantityPerOrder: int.tryParse(getController('defaultMinOrderAmount').text.trim()) ?? 10),
        isActive: true, verificationStatus: 'pending', isVerified: false,
        stats: StoreStats(), createdAt: DateTime.now().millisecondsSinceEpoch, updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      await _storeService.createStore(store);
      await _userService.updateSellerBusinessId(_currentUser.uid, storeId);
      await Provider.of<UserProvider>(context, listen: false).refreshUser();
      await Provider.of<StoreProvider>(context, listen: false).refreshStore();

      showTopSnackBar(context, message: "Store created successfully!", type: AppSnackType.success);
      Navigator.of(context).pop(); // Go back from setup screen

    } catch (e) {
      logger.e("Create Store Error: $e");
      showTopSnackBar(context, message: "Failed to create store. Please try again.", type: AppSnackType.error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _unfocusFields() {
    for (var node in _focusNodes.values) {
      node.unfocus();
    }
  }

  @override
  void dispose() {
    _controllers.values.forEach((c) => c.dispose());
    _focusNodes.values.forEach((n) => n.dispose());
    super.dispose();
  }
}
