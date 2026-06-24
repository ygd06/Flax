import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:path/path.dart' as path;

class ItemService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference get itemsRef => _db.collection('items');

  Future<void> addItem(ItemModel item) async {
    try {
      await itemsRef.doc(item.id).set(item.toMap());
      logger.i("Item created successfully: ${item.id}");
    } catch (e) {
      logger.e("Firestore Error (addItem): $e");
      throw Exception("Failed to create item.");
    }
  }

  Future<void> updateItem(ItemModel item) async {
    try {
      await itemsRef.doc(item.id).update(item.toMap());
      logger.i("Item updated successfully: ${item.id}");
    } catch (e) {
      logger.e("Firestore Error (updateItem): $e");
      throw Exception("Failed to update item.");
    }
  }

  Future<void> updateItemFields(String itemId, Map<String, dynamic> data) async {
    try {
      await itemsRef.doc(itemId).update(data);
      logger.i("Item fields updated: $itemId");
    } catch (e) {
      logger.e("Firestore Error (updateItemFields): $e");
      throw Exception("Failed to update item fields.");
    }
  }

  Future<void> incrementItemView(String itemId) async {
    try {
      await itemsRef.doc(itemId).update({
        'stats.viewCount': FieldValue.increment(1)
      });
    } catch (e) {
      logger.e(e);
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      final item = await getItemById(id);
      if (item != null) {
        // Delete all media
        for (var url in item.images) {
          await deleteFileFromUrl(url);
        }
        for (var url in item.videoUrls) {
          await deleteFileFromUrl(url);
        }
        for (var info in item.information) {
          if (info.imageUrl != null) {
            await deleteFileFromUrl(info.imageUrl!);
          }
        }
      }
      await itemsRef.doc(id).delete();
      logger.i("Item deleted successfully: $id");
    } catch (e) {
      logger.e("Firestore Error (deleteItem): $e");
      throw Exception("Failed to delete item.");
    }
  }

  Future<ItemModel?> getItemById(String id) async {
    try {
      DocumentSnapshot doc = await itemsRef.doc(id).get();
      if (doc.exists) {
        return ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      logger.e("Firestore Error (getItemById): $e");
      return null;
    }
  }

  Future<List<ItemModel>> getItemsByStore(String storeId) async {
    try {
      QuerySnapshot snapshot = await itemsRef
          .where('sellerId', isEqualTo: storeId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      logger.e("Firestore Error (getItemsByStore): $e");
      return [];
    }
  }

  Future<List<ItemModel>> getItemsByCategory(String categoryId) async {
    try {
      QuerySnapshot snapshot = await itemsRef
          .where('primaryCategoryId', isEqualTo: categoryId)
          .where('isArchived', isEqualTo: false)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      logger.e("Firestore Error (getItemsByCategory): $e");
      return [];
    }
  }

  Future<List<ItemModel>> searchItems(String query) async {
    if (query.isEmpty) return [];
    try {
      QuerySnapshot snapshot = await itemsRef
          .where('searchKeywords', arrayContains: query.toLowerCase())
          .where('isArchived', isEqualTo: false)
          .where('isActive', isEqualTo: true)
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      logger.e("Firestore Error (searchItems): $e");
      return [];
    }
  }

  Future<List<String>> uploadItemImages(List<File> files) async {
    List<String> downloadUrls = [];
    try {
      for (var file in files) {
        final fileName = path.basename(file.path);
        final filePath = 'items/images/${DateTime.now().millisecondsSinceEpoch}_$fileName';
        final ref = _storage.ref().child(filePath);
        final snapshot = await ref.putFile(file);
        String url = await snapshot.ref.getDownloadURL();
        downloadUrls.add(url);
      }
      return downloadUrls;
    } catch (e) {
      logger.e("Storage Error (uploadItemImages): $e");
      throw Exception("Image upload failed.");
    }
  }

  Future<String> uploadSingleFile(File file, String folder) async {
    try {
      final fileName = path.basename(file.path);
      final filePath = '$folder/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final ref = _storage.ref().child(filePath);
      final snapshot = await ref.putFile(file);
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      logger.e("Storage Error (uploadSingleFile): $e");
      throw Exception("File upload failed.");
    }
  }

  Future<void> deleteFileFromUrl(String url) async {
    if (url.isEmpty) return;
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      logger.w("Storage Warning (deleteFileFromUrl): Could not delete file $url. It might not exist. Error: $e");
    }
  }

  Future<void> removeImageUrl(String itemId, String imageUrl) async {
    try {
      await itemsRef.doc(itemId).update({
        'images': FieldValue.arrayRemove([imageUrl])
      });
      await deleteFileFromUrl(imageUrl);
      logger.i("Image removed for item: $itemId");
    } catch (e) {
      logger.e("Firestore Error (removeImageUrl): $e");
      throw Exception("Failed to remove image.");
    }
  }

  Future<void> removeVideoUrl(String itemId, String videoUrl) async {
    try {
      await itemsRef.doc(itemId).update({
        'videoUrls': FieldValue.arrayRemove([videoUrl])
      });
      await deleteFileFromUrl(videoUrl);
      logger.i("Video removed for item: $itemId");
    } catch (e) {
      logger.e("Firestore Error (removeVideoUrl): $e");
      throw Exception("Failed to remove video.");
    }
  }
}