import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flax/models/app_model.dart';
import 'package:flax/utils/logger.dart';

/// A service dedicated to fetching and updating global app configuration data.
class AppDataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference get _appDataDocRef => _db.collection('app_data').doc('config');

  /// Fetches the global application configuration data.
  Future<AppData?> getAppData() async {
    try {
      DocumentSnapshot doc = await _appDataDocRef.get();
      if (doc.exists && doc.data() != null) {
        return AppData.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      logger.e("Firestore Error (getAppData): $e");
      return null;
    }
  }

  /// Adds a new featured category to the global app config.
  Future<void> addFeaturedCategory(FeaturedCategory category) async {
    try {
      await _appDataDocRef.update({
        'featuredCategories': FieldValue.arrayUnion([category.toMap()])
      });
      logger.i("Featured category added: ${category.name}");
    } catch (e) {
      logger.e("Firestore Error (addFeaturedCategory): $e");
      throw Exception("Failed to add featured category.");
    }
  }

  /// Removes a featured category from the global app config.
  Future<void> removeFeaturedCategory(String categoryId) async {
    try {
      // This is more complex as we need to find the specific map to remove.
      // 1. Get current data
      final appData = await getAppData();
      if (appData == null) return;

      // 2. Filter out the category to be removed
      final updatedList = appData.featuredCategories
          .where((c) => c.categoryId != categoryId)
          .map((c) => c.toMap())
          .toList();

      // 3. Update the document with the new list
      await _appDataDocRef.update({'featuredCategories': updatedList});
      logger.i("Featured category removed: $categoryId");
    } catch (e) {
      logger.e("Firestore Error (removeFeaturedCategory): $e");
      throw Exception("Failed to remove featured category.");
    }
  }
}