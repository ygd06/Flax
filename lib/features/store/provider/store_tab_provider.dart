import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/services/store_service.dart';
import 'package:flax/core/services/item_service.dart'; // Added
import 'package:flax/models/store_model.dart';
import 'package:flax/models/item_model.dart'; // Added
import 'package:flax/utils/logger.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flax/utils/utils.dart'; // Ensure you have your states list here
import 'package:flutter/material.dart';

class StoreTabProvider extends ChangeNotifier {
  final StoreProvider _storeProvider;
  final StoreService _storeService = StoreService();
  final ItemService _itemService = ItemService();

  StoreTabProvider(this._storeProvider) {
    _loadStoreItems();
  }

  StoreModel get store => _storeProvider.store!;

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  // --- Published Items State ---
  List<ItemModel> _publishedItems = [];
  List<ItemModel> get publishedItems => _publishedItems;
  bool _isLoadingItems = false;
  bool get isLoadingItems => _isLoadingItems;

  // --- Store Settings State ---
  bool _acceptCustomOrders = false;
  bool get acceptCustomOrders => _acceptCustomOrders;
  bool _acceptReturns = false;
  bool get acceptReturns => _acceptReturns;

  void toggleAcceptCustomOrders(bool value) {
    _acceptCustomOrders = value;
    notifyListeners();
  }

  void toggleAcceptReturns(bool value) {
    _acceptReturns = value;
    notifyListeners();
  }

  void _setUploading(bool value) {
    _isUploading = value;
    notifyListeners();
  }

  Future<void> _loadStoreItems() async {
    if (_storeProvider.store == null) return;
    _isLoadingItems = true;
    notifyListeners();

    try {
      _publishedItems = await _storeService.getItemsByStore(store.id);
    } catch (e) {
      print("Error loading items: $e");
    } finally {
      _isLoadingItems = false;
      notifyListeners();
    }
  }

  Future<void> refreshItems() async {
    await _loadStoreItems();
  }

  // --- Store Edit Controllers & Focus Nodes ---
  final TextEditingController storeNameController = TextEditingController();
  final TextEditingController legalNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController sloganController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();

  final TextEditingController primaryEmailController = TextEditingController();
  final TextEditingController primaryPhoneController = TextEditingController();
  final TextEditingController businessTypeController = TextEditingController();
  final TextEditingController yearEstablishedController = TextEditingController();
  final TextEditingController gstNumberController = TextEditingController();
  final TextEditingController panNumberController = TextEditingController();

  final TextEditingController addressStreetController = TextEditingController();
  final TextEditingController addressCityController = TextEditingController();
  final TextEditingController addressStateController = TextEditingController();
  final TextEditingController addressCountryController = TextEditingController();
  final TextEditingController addressZipCodeController = TextEditingController();

  final TextEditingController shippingPolicyController = TextEditingController();
  final TextEditingController minOrderQtyController = TextEditingController();

  final TextEditingController instagramController = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController linkedinController = TextEditingController();
  final TextEditingController whatsappController = TextEditingController();
  final TextEditingController xController = TextEditingController();


  final FocusNode storeNameFocusNode = FocusNode();
  final FocusNode legalNameFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();
  final FocusNode sloganFocusNode = FocusNode();
  final FocusNode websiteFocusNode = FocusNode();

  final FocusNode primaryEmailFocusNode = FocusNode();
  final FocusNode primaryPhoneFocusNode = FocusNode();
  final FocusNode businessTypeFocusNode = FocusNode();
  final FocusNode yearEstablishedFocusNode = FocusNode();
  final FocusNode gstNumberFocusNode = FocusNode();
  final FocusNode panNumberFocusNode = FocusNode();

  final FocusNode addressStreetFocusNode = FocusNode();
  final FocusNode addressCityFocusNode = FocusNode();
  final FocusNode addressStateFocusNode = FocusNode();
  final FocusNode addressCountryFocusNode = FocusNode();
  final FocusNode addressZipCodeFocusNode = FocusNode();

  final FocusNode shippingPolicyFocusNode = FocusNode();
  final FocusNode minOrderQtyFocusNode = FocusNode();

  final FocusNode instagramFocusNode = FocusNode();
  final FocusNode facebookFocusNode = FocusNode();
  final FocusNode linkedinFocusNode = FocusNode();
  final FocusNode whatsappFocusNode = FocusNode();
  final FocusNode xFocusNode = FocusNode();


  void initEditControllers() {
    storeNameController.text = store.storeName;
    legalNameController.text = store.legalName;
    descriptionController.text = store.description;
    sloganController.text = store.slogan;
    websiteController.text = store.website;

    primaryEmailController.text = store.primaryEmail;
    primaryPhoneController.text = store.primaryPhone;

    businessTypeController.text = store.businessInfo.businessType;
    yearEstablishedController.text = store.businessInfo.yearEstablished > 0 ? store.businessInfo.yearEstablished.toString() : '';
    gstNumberController.text = store.businessInfo.gstNumber;
    panNumberController.text = store.businessInfo.panNumber;

    addressStreetController.text = store.address.street;
    addressCityController.text = store.address.city;
    addressStateController.text = store.address.state;
    addressCountryController.text = store.address.country;
    addressZipCodeController.text = store.address.zipCode;

    shippingPolicyController.text = store.settings.shippingPolicy;
    minOrderQtyController.text = store.settings.defaultMinQuantityPerOrder.toString();
    _acceptCustomOrders = store.settings.acceptCustomOrders;
    _acceptReturns = store.settings.acceptReturns;

    instagramController.text = store.socialLinks?.instagram ?? '';
    facebookController.text = store.socialLinks?.facebook ?? '';
    linkedinController.text = store.socialLinks?.linkedin ?? '';
    whatsappController.text = store.socialLinks?.whatsapp ?? '';
    xController.text = store.socialLinks?.x ?? '';

  }

  void removeFocus() {
    storeNameFocusNode.unfocus();
    legalNameFocusNode.unfocus();
    descriptionFocusNode.unfocus();
    sloganFocusNode.unfocus();
    websiteFocusNode.unfocus();
    primaryEmailFocusNode.unfocus();
    primaryPhoneFocusNode.unfocus();
    businessTypeFocusNode.unfocus();
    yearEstablishedFocusNode.unfocus();
    gstNumberFocusNode.unfocus();
    panNumberFocusNode.unfocus();
    addressStreetFocusNode.unfocus();
    addressCityFocusNode.unfocus();
    addressStateFocusNode.unfocus();
    addressCountryFocusNode.unfocus();
    addressZipCodeFocusNode.unfocus();
    shippingPolicyFocusNode.unfocus();
    minOrderQtyFocusNode.unfocus();
    instagramFocusNode.unfocus();
    facebookFocusNode.unfocus();
    linkedinFocusNode.unfocus();
    whatsappFocusNode.unfocus();
    xFocusNode.unfocus();
  }

  Future<void> updateStoreDetails(BuildContext context) async {
    removeFocus();

    // --- Validation ---
    String storeName = storeNameController.text.trim();
    if (storeName.isEmpty) {
      showTopSnackBar(context, message: 'Store Name is required.', type: AppSnackType.error);
      storeNameFocusNode.requestFocus();
      return;
    }

    String legalName = legalNameController.text.trim();
    if (legalName.isEmpty) {
      showTopSnackBar(context, message: 'Legal Name is required.', type: AppSnackType.error);
      legalNameFocusNode.requestFocus();
      return;
    }

    String primaryEmail = primaryEmailController.text.trim();
    if (primaryEmail.isEmpty) {
      showTopSnackBar(context, message: 'Primary Email is required.', type: AppSnackType.error);
      primaryEmailFocusNode.requestFocus();
      return;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(primaryEmail)) {
      showTopSnackBar(context, message: 'Please enter a valid email.', type: AppSnackType.error);
      primaryEmailFocusNode.requestFocus();
      return;
    }

    final phone = primaryPhoneController.text.trim();
    if (phone.isNotEmpty && !RegExp(r'^\d{10}$').hasMatch(phone)) {
      showTopSnackBar(context, message: 'Please enter a valid 10-digit phone number.', type: AppSnackType.error);
      primaryPhoneFocusNode.requestFocus();
      return;
    }

    final yearString = yearEstablishedController.text.trim();
    if (yearString.isNotEmpty) {
      final year = int.tryParse(yearString);
      if (year == null || year < 1000 || year > DateTime.now().year) {
        showTopSnackBar(context, message: 'Please enter a valid establishment year.', type: AppSnackType.error);
        yearEstablishedFocusNode.requestFocus();
        return;
      }
    }

    final zipCode = addressZipCodeController.text.trim();
    if (zipCode.isNotEmpty && (RegExp(r'[^0-9]').hasMatch(zipCode) || zipCode.length < 5)) {
      showTopSnackBar(context, message: 'Please enter a valid zip code.', type: AppSnackType.error);
      addressZipCodeFocusNode.requestFocus();
      return;
    }

    String country = addressCountryController.text.trim();
    if (country.isEmpty) {
      showTopSnackBar(context, message: 'Country is required.', type: AppSnackType.error);
      addressCountryFocusNode.requestFocus();
      return;
    }

    final minOrderQtyString = minOrderQtyController.text.trim();
    if (minOrderQtyString.isNotEmpty) {
      final minOrderQty = int.tryParse(minOrderQtyString);
      if (minOrderQty == null || minOrderQty < 0) {
        showTopSnackBar(context, message: 'Minimum order quantity cannot be negative.', type: AppSnackType.error);
        minOrderQtyFocusNode.requestFocus();
        return;
      }
    }

    Navigator.pop(context);
    _setUploading(true);
    notifyListeners();

    try {
      final updatedAddress = StoreAddress(
        street: addressStreetController.text.trim(),
        city: addressCityController.text.trim(),
        state: addressStateController.text.trim(),
        zipCode: addressZipCodeController.text.trim(),
        country: addressCountryController.text.trim(),
        latitude: store.address.latitude,
        longitude: store.address.longitude,
      );

      final updatedBusinessInfo = BusinessInfo(
        gstNumber: gstNumberController.text.trim(),
        panNumber: panNumberController.text.trim(),
        bankName: store.businessInfo.bankName,
        bankAccountNumber: store.businessInfo.bankAccountNumber,
        bankIfsc: store.businessInfo.bankIfsc,
        businessType: businessTypeController.text.trim(),
        yearEstablished: int.tryParse(yearEstablishedController.text.trim()) ?? 0,
      );

      final updatedSettings = StoreSettings(
        defaultMinQuantityPerOrder: int.tryParse(minOrderQtyController.text.trim()) ?? 10,
        productionCapacity: store.settings.productionCapacity, // Not editable for now
        maxQuantityPerOrder: store.settings.maxQuantityPerOrder,
        shippingPolicy: shippingPolicyController.text.trim(),
        acceptCustomOrders: _acceptCustomOrders,
        acceptReturns: _acceptReturns,
      );

      final updatedSocialLinks = SocialLinks(
        instagram: instagramController.text.trim(),
        facebook: facebookController.text.trim(),
        linkedin: linkedinController.text.trim(),
        whatsapp: whatsappController.text.trim(),
        x: xController.text.trim(),
      );

      final Map<String, dynamic> updateData = {
        'storeName': storeName,
        'legalName': legalName,
        'description': descriptionController.text.trim(),
        'slogan': sloganController.text.trim(),
        'website': websiteController.text.trim(),
        'primaryEmail': primaryEmail,
        'primaryPhone': primaryPhoneController.text.trim(),
        'address': updatedAddress.toMap(),
        'businessInfo': updatedBusinessInfo.toMap(),
        'settings': updatedSettings.toMap(),
        'socialLinks': updatedSocialLinks.toMap(),
      };

      await _storeService.updateStoreFields(store.id, updateData);
      await _storeProvider.refreshStore();


    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }

  @override
  void dispose() {
    storeNameController.dispose();
    legalNameController.dispose();
    descriptionController.dispose();
    sloganController.dispose();
    websiteController.dispose();

    primaryEmailController.dispose();
    primaryPhoneController.dispose();
    businessTypeController.dispose();
    yearEstablishedController.dispose();
    gstNumberController.dispose();
    panNumberController.dispose();

    addressStreetController.dispose();
    addressCityController.dispose();
    addressStateController.dispose();
    addressZipCodeController.dispose();

    shippingPolicyController.dispose();
    minOrderQtyController.dispose();

    instagramController.dispose();
    facebookController.dispose();
    linkedinController.dispose();
    whatsappController.dispose();
    xController.dispose();


    storeNameFocusNode.dispose();
    legalNameFocusNode.dispose();
    descriptionFocusNode.dispose();
    sloganFocusNode.dispose();
    websiteFocusNode.dispose();

    primaryEmailFocusNode.dispose();
    primaryPhoneFocusNode.dispose();
    businessTypeFocusNode.dispose();
    yearEstablishedFocusNode.dispose();
    gstNumberFocusNode.dispose();
    panNumberFocusNode.dispose();

    addressStreetFocusNode.dispose();
    addressCityFocusNode.dispose();
    addressStateFocusNode.dispose();
    addressZipCodeFocusNode.dispose();

    shippingPolicyFocusNode.dispose();
    minOrderQtyFocusNode.dispose();

    instagramFocusNode.dispose();
    facebookFocusNode.dispose();
    linkedinFocusNode.dispose();
    whatsappFocusNode.dispose();
    xFocusNode.dispose();

    super.dispose();
  }

  Future<void> requestVerification(BuildContext context) async {
    final List<String> missingFields = [];
    if (store.storeName.isEmpty) missingFields.add("Store Name");
    if (store.legalName.isEmpty) missingFields.add("Legal Name");
    if (store.primaryEmail.isEmpty) missingFields.add("Primary Email");
    if (store.primaryPhone.isEmpty) missingFields.add("Primary Phone");
    if (store.address.street.isEmpty) missingFields.add("Street Address");
    if (store.address.city.isEmpty) missingFields.add("City");
    if (store.address.state.isEmpty) missingFields.add("State");
    if (store.address.zipCode.isEmpty) missingFields.add("Zip Code");
    if (store.businessInfo.businessType.isEmpty) missingFields.add("Business Type");
    if (store.businessInfo.gstNumber.isEmpty) missingFields.add("GST Number");
    if (store.businessInfo.panNumber.isEmpty) missingFields.add("PAN Number");

    if (missingFields.isNotEmpty) {
      String missingFieldsMessage =
          "Please fill in the following mandatory details before requesting verification:\n\n- ${missingFields.join('\n- ')}";
      warningPopUp(
        context,
        "Incomplete Store Details",
        missingFieldsMessage,
      );
      return;
    }

    _setUploading(true);
    try {
      await _storeService.updateStoreFields(store.id, {
        'verificationStatus': 'reviewing',
      });

      await _storeProvider.refreshStore();

      if (context.mounted) {
        showTopSnackBar(context, message: "Verification request submitted successfully.",type: AppSnackType.success, );
      }
    } catch (e) {
      if (context.mounted) {
        showTopSnackBar(context, message:  "Failed to submit request. Please try again.",type: AppSnackType.error);
      }
    } finally {
      _setUploading(false);
    }
  }

  Future<void> pickCoverImage() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result == null || result.files.single.path == null) return;

    final imagePath = result.files.single.path!;
    _setUploading(true);
    try {
      if (store.coverImageUrl.isNotEmpty) {
        await _storeService.deleteFileFromUrl(store.coverImageUrl);
      }
      final newUrl = await _storeService.uploadStoreImage(store.id, File(imagePath));
      await _storeService.updateStoreFields(store.id, {'coverImageUrl': newUrl});
      await _storeProvider.refreshStore();
    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }

  Future<void> pickLogoImage() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result == null || result.files.single.path == null) return;

    final imagePath = result.files.single.path!;
    _setUploading(true);
    try {
      if (store.logoUrl.isNotEmpty) {
        await _storeService.deleteFileFromUrl(store.logoUrl);
      }
      final newUrl = await _storeService.uploadStoreImage(store.id, File(imagePath));
      await _storeService.updateStoreFields(store.id, {'logoUrl': newUrl});
      await _storeProvider.refreshStore();
    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }

  Future<void> pickShowcaseImages() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: true);
    if (result == null || result.files.isEmpty) return;

    _setUploading(true);
    try {
      for (var file in result.files) {
        if (file.path != null) {
          final newUrl = await _storeService.uploadStoreImage(store.id, File(file.path!));
          await _storeService.addShowcaseImage(store.id, newUrl);
        }
      }
      await _storeProvider.refreshStore();
    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }

  Future<void> removeShowcaseImage(String imageUrl) async {
    _setUploading(true);
    try {
      await _storeService.removeShowcaseImage(store.id, imageUrl);
      await _storeProvider.refreshStore();
    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }

  Future<void> removeCoverImage() async {
    _setUploading(true);
    try {
      await _storeService.removeCoverImage(store.id, store.coverImageUrl);
      await _storeProvider.refreshStore();
    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }

  Future<void> removeLogoImage() async {
    _setUploading(true);
    try {
      await _storeService.removeLogoImage(store.id, store.logoUrl);
      await _storeProvider.refreshStore();
    } catch (e) {
      logger.e(e);
    } finally {
      _setUploading(false);
    }
  }
}