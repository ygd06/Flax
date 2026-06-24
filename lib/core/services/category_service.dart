import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flax/models/category_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:path/path.dart' as path;

class CategoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference get categoriesRef => _db.collection('categories');

  Future<String> addCategory(CategoryModel category) async {
    try {
      final docRef = await categoriesRef.add(category.toMap());
      logger.i("Category created successfully: ${docRef.id}");
      return docRef.id;
    } catch (e) {
      logger.e("Firestore Error (addCategory): $e");
      throw Exception("Failed to create the category.");
    }
  }

  Future<List<CategoryModel>> getCategories({String? parentId}) async {
    try {
      Query query = categoriesRef;
      if (parentId == null) {
        query = query.where('level', isEqualTo: 0);
      } else {
        query = query.where('parentId', isEqualTo: parentId);
      }

      QuerySnapshot snapshot = await query.orderBy('displayOrder').get();

      return snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      logger.e("Firestore Error (getCategories): $e");
      return [];
    }
  }

  Future<List<CategoryModel>> getAllCategories() async {
    try {
      QuerySnapshot snapshot = await categoriesRef.orderBy('level').orderBy('displayOrder').get();
      return snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      logger.e("Firestore Error (getAllCategories): $e");
      return [];
    }
  }

  Future<void> updateCategory(String categoryId, Map<String, dynamic> data) async {
    try {
      await categoriesRef.doc(categoryId).update(data);
      logger.i("Category updated: $categoryId");
    } catch (e) {
      logger.e("Firestore Error (updateCategory): $e");
      throw Exception("Failed to update category.");
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    final WriteBatch batch = _db.batch();
    await _deleteSubCategories(categoryId, batch);
    batch.delete(categoriesRef.doc(categoryId));

    try {
      await batch.commit();
      logger.w("Category and its sub-categories deleted: $categoryId");
    } catch (e) {
      logger.e("Firestore Error (deleteCategory): $e");
      throw Exception("Failed to delete category.");
    }
  }

  Future<void> _deleteSubCategories(String parentId, WriteBatch batch) async {
    final QuerySnapshot snapshot = await categoriesRef.where('parentId', isEqualTo: parentId).get();

    if (snapshot.docs.isEmpty) {
      return;
    }

    for (final doc in snapshot.docs) {
      await _deleteSubCategories(doc.id, batch);
      batch.delete(doc.reference);
    }
  }

  Future<String> uploadCategoryImage(File file) async {
    try {
      final fileName = path.basename(file.path);
      final filePath = 'categories/images/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final ref = _storage.ref().child(filePath);
      final snapshot = await ref.putFile(file);
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      logger.e("Storage Error (uploadCategoryImage): $e");
      throw Exception("Image upload failed.");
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
}