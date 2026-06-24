import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flax/models/attachment_model.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/models/store_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:path/path.dart' as path;

class StoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  CollectionReference get storesRef => _db.collection('stores');

  Future<void> createStore(StoreModel store) async {
    try {
      final existingStore = await getStoreByOwner(store.ownerId);
      if (existingStore != null) {
        throw Exception("An owner can only have one store. Store for ${store.ownerId} already exists.");
      }
      await storesRef.doc(store.id).set(store.toMap());
      logger.i("Store created successfully: ${store.id}");
    } catch (e) {
      logger.e("Firestore Error (createStore): $e");
      throw Exception("Failed to create the store.");
    }
  }

  Future<StoreModel?> getStore(String storeId) async {
    try {
      DocumentSnapshot doc = await storesRef.doc(storeId).get();
      if (doc.exists) {
        return StoreModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      logger.e("Firestore Error (getStore): $e");
      return null;
    }
  }

  Future<StoreModel?> getStoreByOwner(String ownerId) async {
    try {
      QuerySnapshot snapshot = await storesRef.where('ownerId', isEqualTo: ownerId).limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return StoreModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      logger.e("Firestore Error (getStoreByOwner): $e");
      return null;
    }
  }

  Future<List<ItemModel>> getItemsByStore(String storeId, {int limit = 10, int? lastCreatedAt}) async {
    try {
      Query query = _db.collection('items')
          .where('sellerId', isEqualTo: storeId)
          .where('isArchived', isEqualTo: false)
          .orderBy('createdAt', descending: true);

      if (lastCreatedAt != null) {
        query = query.startAfter([lastCreatedAt]);
      }

      QuerySnapshot snapshot = await query.limit(limit).get();

      return snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      logger.e("Firestore Error (getItemsByStore): $e");
      return [];
    }
  }

  Future<void> updateStoreFields(String storeId, Map<String, dynamic> data) async {
    try {
      await storesRef.doc(storeId).update(data);
      logger.i("Store fields updated: $storeId");
    } catch (e) {
      logger.e("Firestore Error (updateStoreFields): $e");
      throw Exception("Failed to update store fields.");
    }
  }

  Future<void> deleteStore(String storeId) async {
    try {
      await storesRef.doc(storeId).delete();
      logger.w("Store deleted: $storeId");
    } catch (e) {
      logger.e("Firestore Error (deleteStore): $e");
      throw Exception("Failed to delete store.");
    }
  }

  Future<String> uploadStoreImage(String storeId, File file) async {
    try {
      final fileName = path.basename(file.path);
      final filePath = 'stores/$storeId/images/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final ref = _storage.ref().child(filePath);
      final snapshot = await ref.putFile(file);
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      logger.e("Storage Error (uploadStoreImage): $e");
      throw Exception("Image upload failed.");
    }
  }

  Future<void> deleteFileFromUrl(String url) async {
    if (url.isEmpty) return;
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // It's often okay to ignore errors here (e.g., file already deleted)
      logger.w("Storage Warning (deleteFileFromUrl): Could not delete file $url. It might not exist. Error: $e");
    }
  }

  Future<void> addShowcaseImage(String storeId, String imageUrl) async {
    try {
      await storesRef.doc(storeId).update({
        'showcaseImages': FieldValue.arrayUnion([imageUrl]),
      });
    } catch (e) {
      logger.e("Firestore Error (addShowcaseImage): $e");
      throw Exception("Failed to add showcase image.");
    }
  }

  Future<void> removeShowcaseImage(String storeId, String imageUrl) async {
    try {
      await storesRef.doc(storeId).update({
        'showcaseImages': FieldValue.arrayRemove([imageUrl]),
      });
      await deleteFileFromUrl(imageUrl);
    } catch (e) {
      logger.e("Firestore Error (removeShowcaseImage): $e");
      throw Exception("Failed to remove showcase image.");
    }
  }

  Future<void> removeCoverImage(String storeId, String imageUrl) async {
    if (imageUrl.isEmpty) return;
    try {
      await deleteFileFromUrl(imageUrl);
      await storesRef.doc(storeId).update({'coverImageUrl': ''});
      logger.i("Cover image removed for store: $storeId");
    } catch (e) {
      logger.e("Firestore Error (removeCoverImage): $e");
      throw Exception("Failed to remove cover image.");
    }
  }

  Future<void> removeLogoImage(String storeId, String imageUrl) async {
    if (imageUrl.isEmpty) return;
    try {
      await deleteFileFromUrl(imageUrl);
      await storesRef.doc(storeId).update({'logoUrl': ''});
      logger.i("Logo image removed for store: $storeId");
    } catch (e) {
      logger.e("Firestore Error (removeLogoImage): $e");
      throw Exception("Failed to remove logo image.");
    }
  }
}