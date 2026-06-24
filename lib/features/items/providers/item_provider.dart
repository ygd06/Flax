import 'package:flax/core/services/item_service.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/utils/logger.dart';
import 'package:flutter/material.dart';

class ItemProvider extends ChangeNotifier {
  late ItemModel _item;
  final ItemService _itemService = ItemService();

  ItemModel get item => _item;

  int _selectedImageIndex = 0;
  int get selectedImageIndex => _selectedImageIndex;

  String? _selectedColor;
  String? get selectedColor => _selectedColor;

  String? _selectedSize;
  String? get selectedSize => _selectedSize;

  List<String> get availableColors => _item.variants.map((v) => v.color).toSet().toList();

  List<String> get availableSizesForColor {
    if (_selectedColor == null) return [];
    return _item.variants
        .where((v) => v.color == _selectedColor)
        .map((v) => v.size)
        .toSet()
        .toList();
  }

  ProductVariant? get currentVariant {
    if (!item.hasVariants) return null;
    try {
      return _item.variants.firstWhere(
            (v) => v.color == _selectedColor && v.size == _selectedSize,
      );
    } catch (e) {
      return null;
    }
  }

  void init(ItemModel item) {
    _item = item;
    if (_item.images.isNotEmpty) {
      _selectedImageIndex = 0;
    }

    if (_item.hasVariants && _item.variants.isNotEmpty) {
      _selectedColor = _item.variants.first.color;
      final sizes = availableSizesForColor;
      if (sizes.isNotEmpty) {
        _selectedSize = sizes.first;
      }
    }
    notifyListeners();
  }

  Future<void> _refetchItem() async {
    try {
      final updatedItem = await _itemService.getItemById(item.id);
      if (updatedItem != null) {
        init(updatedItem);
      }
    } catch (e) {
      logger.e("Failed to refetch item: $e");

    }
  }

  void selectImage(int index) {
    _selectedImageIndex = index;
    notifyListeners();
  }

  void selectColor(String color) {
    if (_selectedColor == color) return;
    _selectedColor = color;

    // Reset size if the new color doesn't have the currently selected size
    final sizes = availableSizesForColor;
    if (sizes.isNotEmpty && ( _selectedSize == null || !sizes.contains(_selectedSize))) {
      _selectedSize = sizes.first;
    }
    notifyListeners();
  }

  void selectSize(String size) {
    _selectedSize = size;
    notifyListeners();
  }

  void onEditPressed(BuildContext context) {
    Navigator.pushNamed(
      context,
      RoutePath.editItemScreen,
      arguments: {'item': item},
    ).then((_) {
      _refetchItem();
    });

    notifyListeners();
  }
}