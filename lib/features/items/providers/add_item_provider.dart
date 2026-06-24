import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flax/core/services/item_service.dart';
import 'package:flax/core/services/store_service.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flax/core/data/store_provider.dart';

class SizeRow {
  final TextEditingController size = TextEditingController();
  final FocusNode sizeFocus = FocusNode();
  String? sizeError;

  final TextEditingController qty = TextEditingController();
  final FocusNode qtyFocus = FocusNode();
  String? qtyError;

  final TextEditingController sku = TextEditingController();
  final FocusNode skuFocus = FocusNode();

  void dispose() {
    size.dispose();
    sizeFocus.dispose();
    qty.dispose();
    qtyFocus.dispose();
    sku.dispose();
    skuFocus.dispose();
  }
}

class SavedVariantGroup {
  final String colorName;
  final String? colorHex;
  final List<Map<String, dynamic>> sizes;

  SavedVariantGroup({
    required this.colorName,
    this.colorHex,
    required this.sizes
  });
}

class TempItemInformation {
  final String title;
  final String content;
  final File? imageFile;
  TempItemInformation({required this.title, required this.content, this.imageFile});
}

class AddItemProvider extends ChangeNotifier {
  final ItemService _itemService = ItemService();
  final StoreService _storeService = StoreService();
  final Uuid _uuid = const Uuid();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  double _completionPercentage = 0.0;
  double get completionPercentage => _completionPercentage;

  late String _primaryCategoryId;
  late List<String> _categoryPath;

  final TextEditingController nameController = TextEditingController();
  final FocusNode nameFocus = FocusNode();
  String? nameError;

  final TextEditingController descController = TextEditingController();
  final FocusNode descFocus = FocusNode();
  String? descError;

  final TextEditingController brandController = TextEditingController();
  final FocusNode brandFocus = FocusNode();
  String? brandError;

  final TextEditingController originController = TextEditingController();
  final FocusNode originFocus = FocusNode();
  String? originError;

  final TextEditingController basePriceController = TextEditingController();
  final FocusNode basePriceFocus = FocusNode();
  String? basePriceError;

  final TextEditingController discountPriceController = TextEditingController();
  final FocusNode discountPriceFocus = FocusNode();
  String? discountPriceError;

  final TextEditingController stockController = TextEditingController();
  final FocusNode stockFocus = FocusNode();
  String? stockError;

  final TextEditingController skuController = TextEditingController();
  final FocusNode skuFocus = FocusNode();
  String? skuError;

  final TextEditingController moqController = TextEditingController();
  final FocusNode moqFocus = FocusNode();
  String? moqError;

  final TextEditingController leadTimeController = TextEditingController();
  final FocusNode leadTimeFocus = FocusNode();
  String? leadTimeError;

  final TextEditingController tierQtyController = TextEditingController();
  final FocusNode tierQtyFocus = FocusNode();
  String? tierQtyError;

  final TextEditingController tierPriceController = TextEditingController();
  final FocusNode tierPriceFocus = FocusNode();
  String? tierPriceError;

  List<WholesaleTier> savedTiers = [];

  final TextEditingController specKeyController = TextEditingController();
  final FocusNode specKeyFocus = FocusNode();
  String? specKeyError;

  final TextEditingController specValueController = TextEditingController();
  final FocusNode specValueFocus = FocusNode();
  String? specValueError;

  List<MapEntry<String, String>> savedSpecs = [];

  final TextEditingController infoTitleController = TextEditingController();
  final FocusNode infoTitleFocus = FocusNode();
  String? infoTitleError;

  final TextEditingController infoDescController = TextEditingController();
  final FocusNode infoDescFocus = FocusNode();
  String? infoDescError;

  File? tempInfoImage;
  List<TempItemInformation> savedInfos = [];

  final TextEditingController variantColorController = TextEditingController();
  final FocusNode variantColorFocus = FocusNode();
  String? variantColorError;

  final TextEditingController variantHexController = TextEditingController();
  final FocusNode variantHexFocus = FocusNode();
  String? variantHexError;

  List<SizeRow> tempSizeRows = [];
  List<SavedVariantGroup> savedVariantGroups = [];

  List<File> selectedImages = [];
  List<File> selectedVideos = [];

  void init(String primaryCategoryId, List<String> parentCategoryIds) {
    _primaryCategoryId = primaryCategoryId;
    _categoryPath = [...parentCategoryIds, primaryCategoryId];
    moqController.text = "1";
    leadTimeController.text = "7";

    addSizeRow();
    _attachFocusListeners();
    _attachCompletionListeners();
    _updateCompletionPercentage();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (nameFocus.canRequestFocus) {
        nameFocus.requestFocus();
      }
    });

    notifyListeners();
  }

  void _attachFocusListeners() {
    List<FocusNode> nodes = [
      nameFocus, descFocus, brandFocus, originFocus, basePriceFocus,
      discountPriceFocus, stockFocus, skuFocus, moqFocus, leadTimeFocus,
      tierQtyFocus, tierPriceFocus, specKeyFocus, specValueFocus, variantColorFocus,
      infoTitleFocus, infoDescFocus
    ];
    for (var node in nodes) {
      node.addListener(() { notifyListeners(); });
    }
  }

  void _attachCompletionListeners() {
    nameController.addListener(_updateCompletionPercentage);
    basePriceController.addListener(_updateCompletionPercentage);
    stockController.addListener(_updateCompletionPercentage);
  }

  void _updateCompletionPercentage() {
    int completedFields = 0;
    const int totalFields = 7;

    if (selectedImages.isNotEmpty) completedFields++;
    if (nameController.text.isNotEmpty) completedFields++;
    if (basePriceController.text.isNotEmpty) completedFields++;
    if (stockController.text.isNotEmpty) completedFields++;
    if (savedVariantGroups.isNotEmpty) completedFields++;
    if (savedSpecs.isNotEmpty) completedFields++;
    if (savedInfos.isNotEmpty) completedFields++;

    _completionPercentage = completedFields / totalFields;
  }

  void unfocusAll() {
    nameFocus.unfocus(); descFocus.unfocus(); brandFocus.unfocus(); originFocus.unfocus();
    basePriceFocus.unfocus(); discountPriceFocus.unfocus(); stockFocus.unfocus(); skuFocus.unfocus();
    moqFocus.unfocus(); leadTimeFocus.unfocus(); tierQtyFocus.unfocus(); tierPriceFocus.unfocus();
    specKeyFocus.unfocus(); specValueFocus.unfocus(); variantColorFocus.unfocus();
    infoTitleFocus.unfocus(); infoDescFocus.unfocus();

    for (var row in tempSizeRows) {
      row.sizeFocus.unfocus(); row.qtyFocus.unfocus(); row.skuFocus.unfocus();
    }
    notifyListeners();
  }

  Future<void> pickImages(BuildContext context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'],
      allowMultiple: true,
    );

    if (result != null) {
      List<File> newImages = result.paths.map((path) => File(path!)).toList();

      int availableSlots = 5 - selectedImages.length;

      if (newImages.length > availableSlots) {
        if (availableSlots > 0) {
          selectedImages.addAll(newImages.take(availableSlots));
        }

        if (context.mounted) {
          showTopSnackBar(context, message: "Max 5 images allowed. Only the first 5 were selected.", type: AppSnackType.warning);
        }
      } else {
        selectedImages.addAll(newImages);
      }

      _updateCompletionPercentage();
      notifyListeners();
    }
  }

  void removeImage(int index) {
    selectedImages.removeAt(index);
    _updateCompletionPercentage();
    notifyListeners();
  }

  Future<void> pickVideo(BuildContext context) async {
    if (selectedVideos.length >= 2) {
      showTopSnackBar(context, message: "Maximum 2 videos allowed.", type: AppSnackType.warning);
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mov', 'avi', 'mkv'],
      allowMultiple: true,
    );

    if (result != null) {
      List<File> newFiles = result.paths.map((path) => File(path!)).toList();
      if (selectedVideos.length + newFiles.length > 2) {
        if(context.mounted) {
          showTopSnackBar(context, message: "Limit 2 videos. Added available slots.", type: AppSnackType.warning);
        }
        int slots = 2 - selectedVideos.length;
        selectedVideos.addAll(newFiles.take(slots));
      } else {
        selectedVideos.addAll(newFiles);
      }
      notifyListeners();
    }
  }

  void removeVideo(int index) {
    selectedVideos.removeAt(index);
    notifyListeners();
  }

  void addTempTier(BuildContext context) {
    bool hasError = false;
    if (tierQtyController.text.isEmpty) {
      tierQtyError = "Required";
      hasError = true;
    }
    if (tierPriceController.text.isEmpty) {
      tierPriceError = "Required";
      hasError = true;
    }

    if (hasError) {
      notifyListeners();
      return;
    }

    final int? qty = int.tryParse(tierQtyController.text);
    if (qty == null || qty < 1) {
      tierQtyError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Minimum quantity must be at least 1.");
      hasError = true;
    }

    final double? price = double.tryParse(tierPriceController.text);
    if (price == null || price < 0) {
      tierPriceError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Price cannot be negative.");
      hasError = true;
    }

    if (hasError) {
      notifyListeners();
      return;
    }


    savedTiers.add(WholesaleTier(
      minQuantity: qty!,
      pricePerUnit: price!,
    ));
    savedTiers.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    tierQtyController.clear();
    tierPriceController.clear();
    tierQtyError = null;
    tierPriceError = null;
    unfocusAll();
  }

  void removeTier(int index) {
    savedTiers.removeAt(index);
    notifyListeners();
  }

  void addTempSpec() {
    bool hasError = false;
    if (specKeyController.text.isEmpty) { specKeyError = "Required"; hasError = true; }
    if (specValueController.text.isEmpty) { specValueError = "Required"; hasError = true; }

    if (hasError) { notifyListeners(); return; }

    savedSpecs.add(MapEntry(specKeyController.text, specValueController.text));
    specKeyController.clear(); specValueController.clear();
    specKeyError = null; specValueError = null;
    _updateCompletionPercentage();
    unfocusAll();
  }

  void removeSpec(int index) {
    savedSpecs.removeAt(index);
    _updateCompletionPercentage();
    notifyListeners();
  }

  Future<void> pickInfoImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'],
    );
    if (result != null && result.files.single.path != null) {
      tempInfoImage = File(result.files.single.path!);
      notifyListeners();
    }
  }

  void clearInfoImage() {
    tempInfoImage = null;
    notifyListeners();
  }

  void addTempInfo() {
    bool hasError = false;
    if (infoTitleController.text.isEmpty) { infoTitleError = "Required"; hasError = true; }
    if (infoDescController.text.isEmpty) { infoDescError = "Required"; hasError = true; }

    if (hasError) { notifyListeners(); return; }

    savedInfos.add(TempItemInformation(
        title: infoTitleController.text,
        content: infoDescController.text,
        imageFile: tempInfoImage
    ));

    infoTitleController.clear();
    infoDescController.clear();
    infoTitleError = null;
    infoDescError = null;
    tempInfoImage = null;

    _updateCompletionPercentage();
    unfocusAll();
  }

  void removeInfo(int index) {
    savedInfos.removeAt(index);
    _updateCompletionPercentage();
    notifyListeners();
  }

  void addSizeRow() {
    var row = SizeRow();
    row.sizeFocus.addListener(() => notifyListeners());
    row.qtyFocus.addListener(() => notifyListeners());
    row.skuFocus.addListener(() => notifyListeners());
    tempSizeRows.add(row);
    notifyListeners();

    if(tempSizeRows.length > 1) {
      Future.delayed(const Duration(milliseconds: 100), () {
        row.sizeFocus.requestFocus();
      });
    }
  }

  void removeSizeRow(int index) {
    if (tempSizeRows.length > 1) {
      tempSizeRows[index].dispose();
      tempSizeRows.removeAt(index);
      notifyListeners();
    }
  }

  void addVariantGroup(BuildContext context) {
    bool hasError = false;
    if (variantColorController.text.isEmpty) {
      variantColorError = "Color name required";
      hasError = true;
    }

    String? inputHex;
    if (variantHexController.text.isNotEmpty) {
      String rawHex = variantHexController.text.trim();
      RegExp hexRegExp = RegExp(r'^#?([0-9a-fA-F]{6})$');

      if (!hexRegExp.hasMatch(rawHex)) {
        variantHexError = "Invalid Hex (e.g. #FF0000)";
        hasError = true;
      } else {
        inputHex = rawHex.startsWith('#') ? rawHex : '#$rawHex';
      }
    }

    String inputColor = variantColorController.text.trim().toUpperCase();
    List<Map<String, dynamic>> validSizes = [];
    Set<String> currentBatchSizes = {};

    for (var row in tempSizeRows) {
      row.sizeError = null;
      row.qtyError = null;

      if (row.size.text.isNotEmpty && row.qty.text.isNotEmpty) {
        String inputSize = row.size.text.trim().toUpperCase();

        if (currentBatchSizes.contains(inputSize)) {
          row.sizeError = "Duplicate";
          hasError = true;
          continue;
        }
        currentBatchSizes.add(inputSize);

        for (var group in savedVariantGroups) {
          if (group.colorName == inputColor) {
            for (var existingSize in group.sizes) {
              if (existingSize['size'] == inputSize) {
                if (context.mounted) {
                  showTopSnackBar(context, message: "Variant '$inputColor - $inputSize' already exists!", type: AppSnackType.error);
                }
                return;
              }
            }
          }
        }

        int? quantity = int.tryParse(row.qty.text.trim());
        if (quantity == null || quantity < 0) {
          row.qtyError = "Invalid";
          hasError = true;
          continue;
        }

        validSizes.add({
          'size': inputSize,
          'qty': quantity,
          'sku': row.sku.text.trim(),
        });
      } else {
        if (row.size.text.isEmpty) row.sizeError = "Req";
        if (row.qty.text.isEmpty) row.qtyError = "Req";
        hasError = true;
      }
    }

    if (hasError || validSizes.isEmpty) {
      notifyListeners();
      return;
    }

    int existingGroupIndex = savedVariantGroups.indexWhere((g) => g.colorName == inputColor);
    if (existingGroupIndex != -1) {
      savedVariantGroups[existingGroupIndex].sizes.addAll(validSizes);
    } else {
      savedVariantGroups.add(SavedVariantGroup(
          colorName: inputColor,
          colorHex: inputHex,
          sizes: validSizes
      ));
    }

    variantColorController.clear();
    variantHexController.clear();
    variantColorError = null;
    variantHexError = null;
    for(var row in tempSizeRows) {
      row.dispose();
    }
    tempSizeRows = [];
    addSizeRow();

    _calculateTotalStock();
    _updateCompletionPercentage();
    unfocusAll();
  }

  void removeSpecificVariant(String color, String sizeToRemove) {
    final groupIndex = savedVariantGroups.indexWhere((g) => g.colorName == color);
    if (groupIndex == -1) return;

    final group = savedVariantGroups[groupIndex];
    group.sizes.removeWhere((s) => s['size'] == sizeToRemove);

    if (group.sizes.isEmpty) {
      savedVariantGroups.removeAt(groupIndex);
    }

    _calculateTotalStock();
    _updateCompletionPercentage();
    notifyListeners();
  }

  void removeVariantGroup(int index) {
    savedVariantGroups.removeAt(index);
    _calculateTotalStock();
    _updateCompletionPercentage();
    notifyListeners();
  }

  void _calculateTotalStock() {
    if (savedVariantGroups.isNotEmpty) {
      int total = 0;
      for (var group in savedVariantGroups) {
        for (var size in group.sizes) {
          total += (size['qty'] as int);
        }
      }
      stockController.text = total.toString();
    }
  }

  Future<bool> submitItem(BuildContext context) async {
    unfocusAll();

    bool hasError = false;
    final storeProvider = Provider.of<StoreProvider>(context, listen: false);
    if(!storeProvider.store!.isVerified)
    {
      if (storeProvider.store!.verificationStatus == 'reviewing') {
        infoPopUp(
          context,
          "Verification Pending",
          "Your store is currently under review. You can add products once verification is complete.",
        );
      } else {
        infoPopUp(
          context,
          "Verification Required",
          "Your store is not verified. Please complete your store profile to start adding products.",
        );
      }
      return false;
    }

    if (nameController.text.isEmpty) { nameError = "Name is required"; hasError = true; }
    if (basePriceController.text.isEmpty) { basePriceError = "Price is required"; hasError = true; }
    if (stockController.text.isEmpty) { stockError = "Stock is required"; hasError = true; }

    if (selectedImages.isEmpty) {
      if (context.mounted) showTopSnackBar(context, message: "Add at least 1 image", type: AppSnackType.error);
      hasError = true;
    }

    double? basePrice = double.tryParse(basePriceController.text);
    if (basePrice == null || basePrice < 0) {
      basePriceError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Base price cannot be negative.", type: AppSnackType.error);
      hasError = true;
    }

    double? salePrice = discountPriceController.text.isEmpty ? null : double.tryParse(discountPriceController.text);
    if (salePrice != null && salePrice < 0) {
      discountPriceError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Sale price cannot be negative.", type: AppSnackType.error);
      hasError = true;
    }

    if (basePrice != null && salePrice != null && salePrice >= basePrice) {
      discountPriceError = "Sale price must be < Base Price";
      hasError = true;
    }

    int? moq = int.tryParse(moqController.text);
    if (moq == null || moq < 1) {
      moqError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Minimum order quantity must be at least 1.", type: AppSnackType.error);
      hasError = true;
    }

    int? leadTime = int.tryParse(leadTimeController.text);
    if (leadTime != null && leadTime < 0) {
      leadTimeError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Dispatch time cannot be negative.", type: AppSnackType.error);
      hasError = true;
    }

    if (savedVariantGroups.isEmpty) {
      if (context.mounted) showTopSnackBar(context, message: "At least one Variant (Color/Size) is required.", type: AppSnackType.error);
      hasError = true;
    }

    if (savedSpecs.isEmpty) {
      if (context.mounted) showTopSnackBar(context, message: "At least one Specification is required.", type: AppSnackType.error);
      hasError = true;
    }

    if (savedInfos.isEmpty) {
      if (context.mounted) showTopSnackBar(context, message: "At least one Information section is required.", type: AppSnackType.error);
      hasError = true;
    }

    if (hasError) {
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final String itemId = _uuid.v4();

      if(storeProvider.store == null) throw Exception("Store not found");

      List<String> imageUrls = await _itemService.uploadItemImages(selectedImages);

      List<String> uploadedVideoUrls = [];
      if (selectedVideos.isNotEmpty) {
        for (var video in selectedVideos) {
          final ref = FirebaseStorage.instance.ref().child('items/videos/${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4()}');
          await ref.putFile(video);
          String url = await ref.getDownloadURL();
          uploadedVideoUrls.add(url);
        }
      }

      String masterSku = skuController.text.trim();
      if (masterSku.isEmpty) {
        masterSku = "SKU-${DateTime.now().millisecondsSinceEpoch}";
      }

      List<ProductVariant> finalVariants = [];
      for (var group in savedVariantGroups) {
        for (var sizeMap in group.sizes) {
          String cleanColor = group.colorName.replaceAll(" ", "").toUpperCase();
          String cleanSize = sizeMap['size'].toString().replaceAll(" ", "").toUpperCase();

          String manualSku = sizeMap['sku'] ?? "";
          String variantSku = manualSku.isNotEmpty
              ? manualSku
              : "$masterSku-$cleanColor-$cleanSize";

          finalVariants.add(ProductVariant(
            id: _uuid.v4(),
            name: "${group.colorName} - ${sizeMap['size']}",
            sku: variantSku,
            color: group.colorName,
            colorHex: group.colorHex,
            size: sizeMap['size'],
            stockQuantity: sizeMap['qty'],
          ));
        }
      }

      Map<String, String> specsMap = {};
      for(var e in savedSpecs) {
        specsMap[e.key] = e.value;
      }

      List<ItemInformation> finalInfos = [];
      for(var info in savedInfos) {
        String? uploadedUrl;
        if(info.imageFile != null) {
          uploadedUrl = await _itemService.uploadSingleFile(info.imageFile!, 'items/info');
        }
        finalInfos.add(ItemInformation(
            title: info.title,
            content: info.content,
            imageUrl: uploadedUrl
        ));
      }

      List<String> searchKeywords = _generateSearchKeywords(
          nameController.text,
          brandController.text,
          descController.text,
          savedSpecs
      );

      final newItem = ItemModel(
        id: itemId,
        sellerId: storeProvider.store!.id,
        name: nameController.text.trim(),
        description: descController.text.trim(),
        sku: masterSku,
        primaryCategoryId: _primaryCategoryId,
        categoryPath: _categoryPath,
        basePrice: basePrice ?? 0.0,
        discountedPrice: salePrice,
        totalStock: int.tryParse(stockController.text) ?? 0,
        minOrderQuantity: int.tryParse(moqController.text) ?? 1,
        leadTimeDays: int.tryParse(leadTimeController.text),
        images: imageUrls,
        videoUrls: uploadedVideoUrls,
        brand: brandController.text.trim(),
        originCountry: originController.text.trim(),
        specifications: specsMap,
        information: finalInfos,
        wholesaleTiers: savedTiers,
        hasVariants: true,
        variants: finalVariants,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        searchKeywords: searchKeywords,
        isActive: true,
        isArchived: false,
        stats: ItemStats(),
      );

      await _itemService.addItem(newItem);

      await _storeService.updateStoreFields(storeProvider.store!.id, {
        'stats.totalProducts': FieldValue.increment(1)
      });

      return true;
    } catch (e) {
      if (context.mounted) {
        showTopSnackBar(context, message: "Upload failed. Please try again.", type: AppSnackType.error);
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<String> _generateSearchKeywords(String name, String brand, String desc, List<MapEntry<String,String>> specs) {
    Set<String> keywords = {};

    void addTokens(String text) {
      if(text.isEmpty) return;
      List<String> tokens = text.toLowerCase().split(' ');
      for(var t in tokens) {
        String clean = t.replaceAll(RegExp(r'[^\w\s]+'), '');
        if(clean.length > 1) keywords.add(clean);
      }
    }

    addTokens(name);
    addTokens(brand);
    addTokens(desc);
    for(var spec in specs) {
      addTokens(spec.value);
    }

    return keywords.toList();
  }

  void clearError(String field) {
    switch (field) {
      case 'name': nameError = null; break;
      case 'desc': descError = null; break;
      case 'brand': brandError = null; break;
      case 'origin': originError = null; break;
      case 'price': basePriceError = null; break;
      case 'stock': stockError = null; break;
      case 'variantColor': variantColorError = null; break;
      case 'discountPrice': discountPriceError = null; break;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.removeListener(_updateCompletionPercentage);
    basePriceController.removeListener(_updateCompletionPercentage);
    stockController.removeListener(_updateCompletionPercentage);

    nameController.dispose(); nameFocus.dispose();
    descController.dispose(); descFocus.dispose();
    brandController.dispose(); brandFocus.dispose();
    originController.dispose(); originFocus.dispose();
    basePriceController.dispose(); basePriceFocus.dispose();
    discountPriceController.dispose(); discountPriceFocus.dispose();
    stockController.dispose(); stockFocus.dispose();
    skuController.dispose(); skuFocus.dispose();
    moqController.dispose(); moqFocus.dispose();
    leadTimeController.dispose(); leadTimeFocus.dispose();
    tierQtyController.dispose(); tierQtyFocus.dispose();
    tierPriceController.dispose(); tierPriceFocus.dispose();
    specKeyController.dispose(); specKeyFocus.dispose();
    specValueController.dispose(); specValueFocus.dispose();
    variantColorController.dispose(); variantColorFocus.dispose();
    infoTitleController.dispose(); infoTitleFocus.dispose();
    infoDescController.dispose(); infoDescFocus.dispose();
    variantHexController.dispose();
    variantHexFocus.dispose();

    for (var row in tempSizeRows) {
      row.dispose();
    }
    super.dispose();
  }
}