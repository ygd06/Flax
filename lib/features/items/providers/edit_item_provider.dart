import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flax/core/services/store_service.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:flax/core/services/item_service.dart';
import 'package:flax/widgets/snack_bar.dart';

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

class EditInfoWrapper {
  final String title;
  final String content;
  final String? existingUrl;
  final File? newFile;

  EditInfoWrapper({required this.title, required this.content, this.existingUrl, this.newFile});
}

class EditItemProvider extends ChangeNotifier {
  final ItemService _itemService = ItemService();
  final StoreService _storeService = StoreService();
  final Uuid _uuid = const Uuid();

  late ItemModel _item;
  ItemModel get item => _item;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  double _completionPercentage = 0.0;
  double get completionPercentage => _completionPercentage;

  // --- Media Management ---
  List<String> existingImageUrls = [];
  List<File> newImages = [];
  final List<String> _imagesToDelete = [];

  List<String> existingVideoUrls = [];
  List<File> newVideos = [];
  final List<String> _videosToDelete = [];

  List<dynamic> get selectedImages => [...existingImageUrls, ...newImages];
  List<dynamic> get selectedVideos => [...existingVideoUrls, ...newVideos];

  // --- Controllers ---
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

  // --- Dynamic Sections Controllers ---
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
  List<EditInfoWrapper> savedInfos = [];

  final TextEditingController variantColorController = TextEditingController();
  final FocusNode variantColorFocus = FocusNode();
  String? variantColorError;

  final TextEditingController variantHexController = TextEditingController();
  final FocusNode variantHexFocus = FocusNode();
  String? variantHexError;

  List<SizeRow> tempSizeRows = [];
  List<SavedVariantGroup> savedVariantGroups = [];

  // --- Initialization ---

  void init(ItemModel item) {
    _item = item;

    // 1. Populate Core Fields
    nameController.text = _item.name;
    descController.text = _item.description;
    brandController.text = _item.brand;
    originController.text = _item.originCountry;
    basePriceController.text = _item.basePrice.toString();
    discountPriceController.text = _item.discountedPrice?.toString() ?? "";
    stockController.text = _item.totalStock.toString();
    skuController.text = _item.sku;
    moqController.text = _item.minOrderQuantity.toString();
    leadTimeController.text = _item.leadTimeDays?.toString() ?? "";

    // 2. Populate Media
    existingImageUrls = List<String>.from(_item.images);
    existingVideoUrls = List<String>.from(_item.videoUrls);
    _imagesToDelete.clear();
    _videosToDelete.clear();

    // 3. Populate Lists
    savedTiers = List<WholesaleTier>.from(_item.wholesaleTiers);
    savedSpecs = _item.specifications.entries.toList();
    savedInfos = _item.information.map((info) => EditInfoWrapper(
        title: info.title,
        content: info.content,
        existingUrl: info.imageUrl
    )).toList();

    // 4. Reconstruct Variants (Flattened -> Grouped)
    Map<String, List<Map<String, dynamic>>> groups = {};
    Map<String, String?> colorHexMap = {};

    for (var variant in _item.variants) {
      if (!groups.containsKey(variant.color)) {
        groups[variant.color] = [];
        colorHexMap[variant.color] = variant.colorHex;
      }
      groups[variant.color]!.add({
        'size': variant.size,
        'qty': variant.stockQuantity,
        'sku': variant.sku,
      });
    }

    savedVariantGroups = groups.entries
        .map((e) => SavedVariantGroup(
        colorName: e.key,
        colorHex: colorHexMap[e.key],
        sizes: e.value
    ))
        .toList();

    // 5. Setup Listeners
    addSizeRow();
    _attachFocusListeners();
    _attachCompletionListeners();
    _updateCompletionPercentage();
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
    notifyListeners();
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

  // --- Media Logic ---

  Future<void> removeImage(int index, BuildContext context) async {
    // 1. Existing Image
    if (index < existingImageUrls.length) {
      confirmationPopUp(
        context,
        title: "Remove Image?",
        body: "This image is currently live. It will be deleted permanently when you update the item.",
        proceed: () {
          final imageUrlToRemove = existingImageUrls[index];
          _imagesToDelete.add(imageUrlToRemove);
          existingImageUrls.removeAt(index);
          _updateCompletionPercentage();
          notifyListeners();
        },
      );
    }
    // 2. New Image
    else {
      int newIndex = index - existingImageUrls.length;
      newImages.removeAt(newIndex);
      _updateCompletionPercentage();
      notifyListeners();
    }
  }

  Future<void> removeVideo(int index, BuildContext context) async {
    // 1. Existing Video
    if (index < existingVideoUrls.length) {
      confirmationPopUp(
        context,
        title: "Remove Video?",
        body: "This video is currently live. It will be deleted permanently when you update the item.",
        proceed: () {
          final videoUrlToRemove = existingVideoUrls[index];
          _videosToDelete.add(videoUrlToRemove);
          existingVideoUrls.removeAt(index);
          notifyListeners();
        },
      );
    } else {
      int newIndex = index - existingVideoUrls.length;
      newVideos.removeAt(newIndex);
      notifyListeners();
    }
  }

  Future<void> pickImages(BuildContext context) async {
    int maxImages = 5;
    int currentCount = existingImageUrls.length + newImages.length;

    if (currentCount >= maxImages) {
      showTopSnackBar(context, message: "Max 5 images allowed.", type: AppSnackType.warning);
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'],
      allowMultiple: true,
    );

    if (result != null) {
      List<File> pickedFiles = result.paths.map((path) => File(path!)).toList();
      int available = maxImages - currentCount;

      if (pickedFiles.length > available) {
        if(context.mounted) showTopSnackBar(context, message: "Limit 5 images. Added available slots.", type: AppSnackType.warning);
        newImages.addAll(pickedFiles.take(available));
      } else {
        newImages.addAll(pickedFiles);
      }
      _updateCompletionPercentage();
      notifyListeners();
    }
  }

  Future<void> pickVideo(BuildContext context) async {
    int maxVideos = 2;
    int currentCount = existingVideoUrls.length + newVideos.length;

    if (currentCount >= maxVideos) {
      showTopSnackBar(context, message: "Max 2 videos allowed.", type: AppSnackType.warning);
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mov', 'avi', 'mkv'],
      allowMultiple: true,
    );

    if (result != null) {
      List<File> pickedFiles = result.paths.map((path) => File(path!)).toList();
      int available = maxVideos - currentCount;

      if (pickedFiles.length > available) {
        if(context.mounted) showTopSnackBar(context, message: "Limit 2 videos. Added available slots.", type: AppSnackType.warning);
        newVideos.addAll(pickedFiles.take(available));
      } else {
        newVideos.addAll(pickedFiles);
      }
      notifyListeners();
    }
  }

  // --- Dynamic Sections Logic ---

  void addTempTier(BuildContext context) {
    bool hasError = false;
    if (tierQtyController.text.isEmpty) { tierQtyError = "Required"; hasError = true; }
    if (tierPriceController.text.isEmpty) { tierPriceError = "Required"; hasError = true; }

    if (hasError) { notifyListeners(); return; }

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

    if (hasError) { notifyListeners(); return; }

    savedTiers.add(WholesaleTier(minQuantity: qty!, pricePerUnit: price!));
    savedTiers.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    tierQtyController.clear(); tierPriceController.clear();
    tierQtyError = null; tierPriceError = null;
    unfocusAll();
  }

  void removeTier(int index) {
    savedTiers.removeAt(index);
    notifyListeners();
  }

  void addTempSpec() {
    if (specKeyController.text.isEmpty) { specKeyError = "Required"; notifyListeners(); return; }
    if (specValueController.text.isEmpty) { specValueError = "Required"; notifyListeners(); return; }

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
    if (infoTitleController.text.isEmpty) { infoTitleError = "Required"; notifyListeners(); return; }
    if (infoDescController.text.isEmpty) { infoDescError = "Required"; notifyListeners(); return; }

    savedInfos.add(EditInfoWrapper(
        title: infoTitleController.text,
        content: infoDescController.text,
        newFile: tempInfoImage
    ));

    infoTitleController.clear();
    infoDescController.clear();
    infoTitleError = null;
    infoDescError = null;
    tempInfoImage = null;

    _updateCompletionPercentage();
    unfocusAll();
  }

  void removeInfo(int index, BuildContext context) {
    if (savedInfos[index].existingUrl != null) {
      confirmationPopUp(
        context,
        title: "Remove Information?",
        body: "This section contains an uploaded image. Removing it will delete the image when you update. Are you sure?",
        proceed: () {
          _imagesToDelete.add(savedInfos[index].existingUrl!);

          savedInfos.removeAt(index);
          _updateCompletionPercentage();
          notifyListeners();
        },
      );
    } else {
      savedInfos.removeAt(index);
      _updateCompletionPercentage();
      notifyListeners();
    }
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
                if (context.mounted) showTopSnackBar(context, message: "Variant '$inputColor - $inputSize' already exists!", type: AppSnackType.error);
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
    for(var row in tempSizeRows) row.dispose();
    tempSizeRows = [];
    addSizeRow();

    _calculateTotalStock();
    _updateCompletionPercentage();
    unfocusAll();
  }

  void removeSpecificVariant(String color, String sizeToRemove) {
    final idx = savedVariantGroups.indexWhere((g) => g.colorName == color);
    if (idx == -1) return;

    savedVariantGroups[idx].sizes.removeWhere((s) => s['size'] == sizeToRemove);
    if (savedVariantGroups[idx].sizes.isEmpty) {
      savedVariantGroups.removeAt(idx);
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

  Future<bool> updateItem(BuildContext context) async {
    unfocusAll();
    _updateCompletionPercentage();

    if(_completionPercentage < 1.0) {
      if(context.mounted) showTopSnackBar(context, message: "Please fill all mandatory fields.", type: AppSnackType.error);
      return false;
    }

    if (nameController.text.isEmpty) { nameError = "Required"; notifyListeners(); return false; }
    if (basePriceController.text.isEmpty) { basePriceError = "Required"; notifyListeners(); return false; }

    double? base = double.tryParse(basePriceController.text);
    if (base == null || base < 0) {
      basePriceError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Base price cannot be negative.", type: AppSnackType.error);
      notifyListeners(); return false;
    }

    double? sale = discountPriceController.text.isEmpty ? null : double.tryParse(discountPriceController.text);
    if (sale != null && sale < 0) {
      discountPriceError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Sale price cannot be negative.", type: AppSnackType.error);
      notifyListeners(); return false;
    }

    if (sale != null && sale >= base) {
      discountPriceError = "Must be < Base Price";
      notifyListeners();
      return false;
    }

    int? moq = int.tryParse(moqController.text);
    if (moq == null || moq < 1) {
      moqError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Minimum order quantity must be at least 1.", type: AppSnackType.error);
      notifyListeners(); return false;
    }

    int? leadTime = int.tryParse(leadTimeController.text);
    if (leadTime != null && leadTime < 0) {
      leadTimeError = "Invalid";
      if (context.mounted) showTopSnackBar(context, message: "Dispatch time cannot be negative.", type: AppSnackType.error);
      notifyListeners(); return false;
    }

    if (savedVariantGroups.isEmpty) {
      if(context.mounted) showTopSnackBar(context, message: "At least one variant required.", type: AppSnackType.error);
      return false;
    }

    if (savedSpecs.isEmpty) {
      if(context.mounted) showTopSnackBar(context, message: "Specifications required.", type: AppSnackType.error);
      return false;
    }
    if (savedInfos.isEmpty) {
      if(context.mounted) showTopSnackBar(context, message: "Information required.", type: AppSnackType.error);
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      for (String url in _imagesToDelete) {
        await _itemService.deleteFileFromUrl(url);
      }
      for (String url in _videosToDelete) {
        await _itemService.deleteFileFromUrl(url);
      }

      List<String> uploadedImageUrls = [];
      if (newImages.isNotEmpty) {
        uploadedImageUrls = await _itemService.uploadItemImages(newImages);
      }

      List<String> uploadedVideoUrls = [];
      if (newVideos.isNotEmpty) {
        for (var video in newVideos) {
          final ref = FirebaseStorage.instance.ref().child('items/videos/${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4()}');
          await ref.putFile(video);
          String url = await ref.getDownloadURL();
          uploadedVideoUrls.add(url);
        }
      }

      List<String> finalImages = [...existingImageUrls, ...uploadedImageUrls];
      List<String> finalVideos = [...existingVideoUrls, ...uploadedVideoUrls];

      List<ProductVariant> finalVariants = [];
      for (var group in savedVariantGroups) {
        for (var sizeMap in group.sizes) {
          String cleanColor = group.colorName.replaceAll(" ", "").toUpperCase();
          String cleanSize = sizeMap['size'].toString().replaceAll(" ", "").toUpperCase();

          String sku = sizeMap['sku'] != null && sizeMap['sku'].toString().isNotEmpty
              ? sizeMap['sku']
              : "${_item.sku}-$cleanColor-$cleanSize";

          finalVariants.add(ProductVariant(
            id: _uuid.v4(),
            name: "${group.colorName} - ${sizeMap['size']}",
            sku: sku,
            color: group.colorName,
            colorHex: group.colorHex,
            size: sizeMap['size'],
            stockQuantity: sizeMap['qty'],
          ));
        }
      }

      Map<String, String> finalSpecs = {};
      for(var e in savedSpecs) {
        finalSpecs[e.key] = e.value;
      }

      List<ItemInformation> finalInfos = [];
      for (var wrapper in savedInfos) {
        String? url = wrapper.existingUrl;
        if (wrapper.newFile != null) {
          url = await _itemService.uploadSingleFile(wrapper.newFile!, 'items/info');
        }
        finalInfos.add(ItemInformation(
            title: wrapper.title,
            content: wrapper.content,
            imageUrl: url
        ));
      }

      List<String> keywords = _generateSearchKeywords(
          nameController.text, brandController.text, descController.text, savedSpecs
      );

      final updatedItem = _item.copyWith(
        name: nameController.text.trim(),
        description: descController.text.trim(),
        brand: brandController.text.trim(),
        originCountry: originController.text.trim(),
        basePrice: double.tryParse(basePriceController.text) ?? 0.0,
        discountedPrice: sale,
        totalStock: int.tryParse(stockController.text) ?? 0,
        minOrderQuantity: int.tryParse(moqController.text) ?? 1,
        leadTimeDays: int.tryParse(leadTimeController.text),
        images: finalImages,
        videoUrls: finalVideos,
        wholesaleTiers: savedTiers,
        specifications: finalSpecs,
        information: finalInfos,
        variants: finalVariants,
        searchKeywords: keywords,
      );

      await _itemService.updateItem(updatedItem);

      if(context.mounted) showTopSnackBar(context, message: "Item updated successfully!", type: AppSnackType.success);
      return true;

    } catch (e) {
      if(context.mounted) showTopSnackBar(context, message: "Update failed.", type: AppSnackType.error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

    Future<void> deleteItem(BuildContext context) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _itemService.deleteItem(_item.id);

      await _storeService.updateStoreFields(_item.sellerId, {
        'stats.totalProducts': FieldValue.increment(-1),
      });

      if(context.mounted) {
        showTopSnackBar(context, message: "Item deleted successfully", type: AppSnackType.success);
        Navigator.of(context).pop();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if(context.mounted) showTopSnackBar(context, message: "Failed to delete item.", type: AppSnackType.error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> archiveItem(BuildContext context) async {
    try {
      _isLoading = true;
      notifyListeners();

      bool newArchiveStatus = !_item.isArchived;
      await _itemService.updateItemFields(_item.id, {'isArchived': newArchiveStatus});

      if (newArchiveStatus) {
        await _storeService.updateStoreFields(_item.sellerId, {
          'stats.totalProducts': FieldValue.increment(-1),
          'stats.archivedProducts': FieldValue.increment(1),
        });
      } else {
        await _storeService.updateStoreFields(_item.sellerId, {
          'stats.totalProducts': FieldValue.increment(1),
          'stats.archivedProducts': FieldValue.increment(-1),
        });
      }

      _item = _item.copyWith(isArchived: newArchiveStatus);

      await _itemService.updateItem(_item);
      if(context.mounted) showTopSnackBar(context, message: "Item ${newArchiveStatus ? 'archived' : 'unarchived'}", type: AppSnackType.success);
    } catch (e) {
      if(context.mounted) showTopSnackBar(context, message: "Failed to update item status.", type: AppSnackType.error);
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
    addTokens(name); addTokens(brand); addTokens(desc);
    for(var spec in specs) addTokens(spec.value);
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
