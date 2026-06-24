import 'package:cloud_firestore/cloud_firestore.dart';
import 'attachment_model.dart';

class StoreModel {
  final String id;
  final String ownerId;

  // --- Branding & Identity ---
  final String storeName;
  final String legalName;
  final String description;
  final String logoUrl;
  final String coverImageUrl;
  final List<String> showcaseImages;
  final String slogan;

  // --- Location & Contact ---
  final String primaryEmail;
  final String primaryPhone;
  final String website;
  final StoreAddress address;
  final SocialLinks? socialLinks;

  // --- Business & Compliance ---
  final BusinessInfo businessInfo;
  final bool isVerified;
  final bool isActive;
  final bool isPromoted;
  final String verificationStatus;
  final List<Attachment> verificationDocuments;

  // --- Operations & Fashion Specifics ---
  final List<String> categories;
  final StoreSettings settings;

  // --- Analytics & Dashboard ---
  final StoreStats stats;

  // --- System ---
  final double averageRating;
  final int ratingCount;
  final int createdAt;
  final int updatedAt;
  final List<String> searchKeywords;
  final Map<String, dynamic> metadata;

  StoreModel({
    required this.id,
    required this.ownerId,
    required this.storeName,
    required this.legalName,
    this.description = '',
    this.logoUrl = '',
    this.coverImageUrl = '',
    this.showcaseImages = const [],
    this.slogan = '',
    required this.primaryEmail,
    required this.primaryPhone,
    this.website = '',
    required this.address,
    this.socialLinks,
    required this.businessInfo,
    this.isVerified = false,
    this.isActive = true,
    this.isPromoted = false,
    this.verificationStatus = 'pending',
    this.verificationDocuments = const [],
    this.categories = const [],
    required this.settings,
    required this.stats,
    this.averageRating = 0.0,
    this.ratingCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.searchKeywords = const [],
    this.metadata = const {},
  });

  factory StoreModel.fromMap(Map<String, dynamic> map, String docId) {
    return StoreModel(
      id: docId,
      ownerId: map['ownerId'] ?? '',
      storeName: map['storeName'] ?? '',
      legalName: map['legalName'] ?? '',
      description: map['description'] ?? '',
      logoUrl: map['logoUrl'] ?? '',
      coverImageUrl: map['coverImageUrl'] ?? '',
      showcaseImages: List<String>.from(map['showcaseImages'] ?? []),
      slogan: map['slogan'] ?? '',
      primaryEmail: map['primaryEmail'] ?? '',
      primaryPhone: map['primaryPhone'] ?? '',
      website: map['website'] ?? '',

      address: StoreAddress.fromMap(map['address'] ?? {}),
      socialLinks: map['socialLinks'] != null ? SocialLinks.fromMap(map['socialLinks']) : null,
      businessInfo: BusinessInfo.fromMap(map['businessInfo'] ?? {}),
      settings: StoreSettings.fromMap(map['settings'] ?? {}),
      stats: StoreStats.fromMap(map['stats'] ?? {}),

      isVerified: map['isVerified'] ?? false,
      isActive: map['isActive'] ?? true,
      isPromoted: map['isPromoted'] ?? false,
      verificationStatus: map['verificationStatus'] ?? 'pending',

      verificationDocuments: (map['verificationDocuments'] as List<dynamic>?)
          ?.map((x) => Attachment.fromMap(x))
          .toList() ?? [],

      categories: List<String>.from(map['categories'] ?? []),

      averageRating: (map['averageRating'] ?? 0).toDouble(),
      ratingCount: (map['ratingCount'] ?? 0).toInt(),

      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).millisecondsSinceEpoch
          : map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).millisecondsSinceEpoch
          : map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch,

      searchKeywords: List<String>.from(map['searchKeywords'] ?? []),
      metadata: map['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'storeName': storeName,
      'legalName': legalName,
      'description': description,
      'logoUrl': logoUrl,
      'coverImageUrl': coverImageUrl,
      'showcaseImages': showcaseImages,
      'slogan': slogan,
      'primaryEmail': primaryEmail,
      'primaryPhone': primaryPhone,
      'website': website,
      'address': address.toMap(),
      'socialLinks': socialLinks?.toMap(),
      'businessInfo': businessInfo.toMap(),
      'isVerified': isVerified,
      'isActive': isActive,
      'isPromoted': isPromoted,
      'verificationStatus': verificationStatus,
      'verificationDocuments': verificationDocuments.map((x) => x.toMap()).toList(),
      'categories': categories,
      'settings': settings.toMap(),
      'stats': stats.toMap(),
      'averageRating': averageRating,
      'ratingCount': ratingCount,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'searchKeywords': searchKeywords,
      'metadata': metadata,
    };
  }
}

class StoreStats {
  final int totalOrders;
  final int pendingOrders;
  final int processingOrders;
  final int dispatchedOrders;
  final int deliveredOrders;
  final int cancelledOrders;
  final int returnedOrders;
  final double totalRevenue;
  final int totalProducts;
  final int archivedProducts;
  final int profileViews;

  final double trendingScore;
  final int? lastActiveAt;

  StoreStats({
    this.totalOrders = 0,
    this.pendingOrders = 0,
    this.processingOrders = 0,
    this.dispatchedOrders = 0,
    this.deliveredOrders = 0,
    this.cancelledOrders = 0,
    this.returnedOrders = 0,
    this.totalRevenue = 0.0,
    this.totalProducts = 0,
    this.archivedProducts = 0,
    this.profileViews = 0,
    this.trendingScore = 0.0,
    this.lastActiveAt,
  });

  factory StoreStats.fromMap(Map<String, dynamic> map) => StoreStats(
    totalOrders: (map['totalOrders'] ?? 0).toInt(),
    pendingOrders: (map['pendingOrders'] ?? 0).toInt(),
    processingOrders: (map['processingOrders'] ?? 0).toInt(),
    dispatchedOrders: (map['dispatchedOrders'] ?? 0).toInt(),
    deliveredOrders: (map['deliveredOrders'] ?? 0).toInt(),
    cancelledOrders: (map['cancelledOrders'] ?? 0).toInt(),
    returnedOrders: (map['returnedOrders'] ?? 0).toInt(),
    totalRevenue: (map['totalRevenue'] ?? 0).toDouble(),
    totalProducts: (map['totalProducts'] ?? 0).toInt(),
    archivedProducts: (map['archivedProducts'] ?? 0).toInt(),
    profileViews: (map['profileViews'] ?? 0).toInt(),
    trendingScore: (map['trendingScore'] ?? 0.0).toDouble(),
    lastActiveAt: map['lastActiveAt'],
  );

  Map<String, dynamic> toMap() => {
    'totalOrders': totalOrders,
    'pendingOrders': pendingOrders,
    'processingOrders': processingOrders,
    'dispatchedOrders': dispatchedOrders,
    'deliveredOrders': deliveredOrders,
    'cancelledOrders': cancelledOrders,
    'returnedOrders': returnedOrders,
    'totalRevenue': totalRevenue,
    'totalProducts': totalProducts,
    'archivedProducts': archivedProducts,
    'profileViews': profileViews,
    'trendingScore': trendingScore,
    'lastActiveAt': lastActiveAt,
  };
}

class BusinessInfo {
  final String gstNumber;
  final String panNumber;
  final String bankName;
  final String bankAccountNumber;
  final String bankIfsc;
  final String businessType;
  final int yearEstablished;

  BusinessInfo({
    this.gstNumber = '',
    this.panNumber = '',
    this.bankName = '',
    this.bankAccountNumber = '',
    this.bankIfsc = '',
    this.businessType = 'Wholesaler',
    this.yearEstablished = 0,
  });

  factory BusinessInfo.fromMap(Map<String, dynamic> map) => BusinessInfo(
    gstNumber: map['gstNumber'] ?? '',
    panNumber: map['panNumber'] ?? '',
    bankName: map['bankName'] ?? '',
    bankAccountNumber: map['bankAccountNumber'] ?? '',
    bankIfsc: map['bankIfsc'] ?? '',
    businessType: map['businessType'] ?? 'Wholesaler',
    yearEstablished: (map['yearEstablished'] ?? 0).toInt(),
  );

  Map<String, dynamic> toMap() => {
    'gstNumber': gstNumber,
    'panNumber': panNumber,
    'bankName': bankName,
    'bankAccountNumber': bankAccountNumber,
    'bankIfsc': bankIfsc,
    'businessType': businessType,
    'yearEstablished': yearEstablished,
  };
}

class StoreAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final double? latitude;
  final double? longitude;

  StoreAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    this.latitude,
    this.longitude,
  });

  factory StoreAddress.fromMap(Map<String, dynamic> map) => StoreAddress(
    street: map['street'] ?? '',
    city: map['city'] ?? '',
    state: map['state'] ?? '',
    zipCode: map['zipCode'] ?? '',
    country: map['country'] ?? '',
    latitude: (map['latitude'] as num?)?.toDouble(),
    longitude: (map['longitude'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'street': street,
    'city': city,
    'state': state,
    'zipCode': zipCode,
    'country': country,
    'latitude': latitude,
    'longitude': longitude,
  };
}

class StoreSettings {
  final int defaultMinQuantityPerOrder;
  final String productionCapacity;
  final int maxQuantityPerOrder;
  final String shippingPolicy;
  final bool acceptCustomOrders;
  final bool acceptReturns;

  StoreSettings({
    this.defaultMinQuantityPerOrder = 10,
    this.maxQuantityPerOrder = 25000,
    this.productionCapacity = '',
    this.shippingPolicy = '',
    this.acceptCustomOrders = false,
    this.acceptReturns = false,
  });

  factory StoreSettings.fromMap(Map<String, dynamic> map) => StoreSettings(
    defaultMinQuantityPerOrder: (map['defaultMinQuantityPerOrder'] ?? 5).toInt(),
    maxQuantityPerOrder: (map['maxQuantityPerOrder'] ?? 25000).toInt(),
    productionCapacity: map['productionCapacity'] ?? '',
    shippingPolicy: map['shippingPolicy'] ?? '',
    acceptCustomOrders: map['acceptCustomOrders'] ?? true,
    acceptReturns: map['acceptReturns'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'defaultMinQuantityPerOrder': defaultMinQuantityPerOrder,
    'productionCapacity': productionCapacity,
    'shippingPolicy': shippingPolicy,
    'acceptCustomOrders': acceptCustomOrders,
    'acceptReturns': acceptReturns,
  };
}

class SocialLinks {
  final String instagram;
  final String facebook;
  final String linkedin;
  final String whatsapp;
  final String x;

  SocialLinks({
    this.instagram = '',
    this.facebook = '',
    this.linkedin = '',
    this.whatsapp = '',
    this.x = '',
  });

  factory SocialLinks.fromMap(Map<String, dynamic> map) => SocialLinks(
    instagram: map['instagram'] ?? '',
    facebook: map['facebook'] ?? '',
    linkedin: map['linkedin'] ?? '',
    whatsapp: map['whatsapp'] ?? '',
    x: map['x'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'instagram': instagram,
    'facebook': facebook,
    'linkedin': linkedin,
    'whatsapp': whatsapp,
    'x': x,
  };
}
