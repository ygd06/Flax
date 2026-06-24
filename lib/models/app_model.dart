import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flax/utils/utils.dart';

class AppData {
  // --- Core App Identity ---
  final String id;
  final String name;
  final String appLogoUrl;


  // --- App Status & Control ---
  final bool isAppActive;
  final String maintenanceMessage;

  // --- Store & Versioning ---
  final String appStoreUrl;
  final String playStoreUrl;
  final int latestVersionCode;
  final int minRequiredVersionCode;

  // --- API & Backend ---

  final String primaryApiBaseUrl;

  // --- Feature Flags (Remote Toggle) ---
  final bool isRfqEnabled;
  final bool isSampleRequestEnabled;

  // --- Business Logic Configuration ---
  final List<String> productionTrackingStages;
  final List<FeaturedCategory> featuredCategories;

  // --- Third-Party Service Keys ---
  final String stripePublishableKey;
  final String razorpayKeyId;

  // --- Legal & Support ---
  final String termsOfServiceUrl;
  final String privacyPolicyUrl;
  final String supportEmail;

  // --- Timestamps ---
  final int createdOn;
  final int updatedOn;

  AppData({
    required this.id,
    this.name = 'Flax',
    this.appLogoUrl = '',
    this.isAppActive = true,
    this.maintenanceMessage = 'App is under maintenance. Please try again later.',
    this.appStoreUrl = '',
    this.playStoreUrl = '',
    this.latestVersionCode = 1,
    this.minRequiredVersionCode = 1,
    this.primaryApiBaseUrl = '',
    this.isRfqEnabled = true,
    this.isSampleRequestEnabled = true,
    this.productionTrackingStages = const [],
    this.featuredCategories = const [],
    this.stripePublishableKey = '',
    this.razorpayKeyId = '',
    this.termsOfServiceUrl = '',
    this.privacyPolicyUrl = '',
    this.supportEmail = '',
    this.createdOn = 0,
    this.updatedOn = 0,
  });

  factory AppData.fromMap(Map<String, dynamic> map, String docId) {
    
    final List<dynamic> rawCategories = map['featuredCategories'] ?? [];
    final List<FeaturedCategory> featuredCategories = rawCategories
        .map((e) => FeaturedCategory.fromMap(e as Map<String, dynamic>))
        .toList();


    return AppData(
      id: docId,
      name: map['name'] ?? 'Flax',
      appLogoUrl: map['appLogoUrl'] ?? '',
      isAppActive: map['isAppActive'] ?? true,
      maintenanceMessage: map['maintenanceMessage'] ?? 'App is under maintenance. Please try again later.',
      appStoreUrl: map['appStoreUrl'] ?? '',
      playStoreUrl: map['playStoreUrl'] ?? '',
      latestVersionCode: map['latestVersionCode'] ?? 1,
      minRequiredVersionCode: map['minRequiredVersionCode'] ?? 1,
      primaryApiBaseUrl: map['primaryApiBaseUrl'] ?? '',
      isRfqEnabled: map['isRfqEnabled'] ?? true,
      isSampleRequestEnabled: map['isSampleRequestEnabled'] ?? true,
      productionTrackingStages: List<String>.from(map['productionTrackingStages'] ?? []),
      featuredCategories: featuredCategories,
      stripePublishableKey: map['stripePublishableKey'] ?? '',
      razorpayKeyId: map['razorpayKeyId'] ?? '',
      termsOfServiceUrl: map['termsOfServiceUrl'] ?? '',
      privacyPolicyUrl: map['privacyPolicyUrl'] ?? '',
      supportEmail: map['supportEmail'] ?? '',
      createdOn: map['createdOn'],
      updatedOn: map['updatedOn'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'appLogoUrl': appLogoUrl,
      'isAppActive': isAppActive,
      'maintenanceMessage': maintenanceMessage,
      'appStoreUrl': appStoreUrl,
      'playStoreUrl': playStoreUrl,
      'latestVersionCode': latestVersionCode,
      'minRequiredVersionCode': minRequiredVersionCode,
      'primaryApiBaseUrl': primaryApiBaseUrl,
      'isRfqEnabled': isRfqEnabled,
      'isSampleRequestEnabled': isSampleRequestEnabled,
      'productionTrackingStages': productionTrackingStages,
      'featuredCategories': featuredCategories.map((e) => e.toMap()).toList(),
      'stripePublishableKey': stripePublishableKey,
      'razorpayKeyId': razorpayKeyId,
      'termsOfServiceUrl': termsOfServiceUrl,
      'privacyPolicyUrl': privacyPolicyUrl,
      'supportEmail': supportEmail,
      'createdOn': FieldValue.serverTimestamp(),
      'updatedOn': FieldValue.serverTimestamp(),
    };
  }
}

class FeaturedCategory {
  final String categoryId;
  final String name;
  final String image;

  FeaturedCategory({required this.categoryId, required this.name, required this.image});

  factory FeaturedCategory.fromMap(Map<String, dynamic> map) {
    return FeaturedCategory(
      categoryId: map['categoryId'] ?? '',
      name: map['name'] ?? '',
      image: map['image'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'name': name,
      'image': image,
    };
  }
}