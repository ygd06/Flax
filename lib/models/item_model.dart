class ItemModel {
  final String id;
  final String sellerId;
  final String name;
  final String description;
  final String sku;
  final String primaryCategoryId;
  final List<String> categoryPath;
  final double basePrice;
  final double? discountedPrice;
  final int minOrderQuantity;
  final int totalStock;
  final bool hasVariants;
  final List<ProductVariant> variants;
  final List<WholesaleTier> wholesaleTiers;
  final List<String> images;
  final List<String> videoUrls;
  final Map<String, String> specifications;
  final List<ItemInformation> information;

  final String brand;
  final String originCountry;
  final int? leadTimeDays;
  final int createdAt;
  final List<String> searchKeywords;
  final ItemStats stats;
  final double trendingScore;
  final bool isArchived;
  final bool isActive;

  ItemModel({
    required this.id,
    required this.sellerId,
    required this.name,
    required this.description,
    this.sku = '',
    required this.primaryCategoryId,
    this.categoryPath = const [],
    required this.basePrice,
    this.discountedPrice,
    this.minOrderQuantity = 1,
    this.totalStock = 0,
    this.hasVariants = false,
    this.variants = const [],
    this.wholesaleTiers = const [],
    this.images = const [],
    this.videoUrls = const [],
    this.specifications = const {},
    this.information = const [],
    this.brand = '',
    this.originCountry = '',
    this.leadTimeDays,
    required this.createdAt,
    this.searchKeywords = const [],
    required this.stats,
    this.trendingScore = 0.0,
    this.isArchived = false,
    this.isActive = true,
  });

  ItemModel copyWith({
    String? id,
    String? sellerId,
    String? name,
    String? description,
    String? sku,
    String? primaryCategoryId,
    List<String>? categoryPath,
    double? basePrice,
    double? discountedPrice,
    int? minOrderQuantity,
    int? totalStock,
    bool? hasVariants,
    List<ProductVariant>? variants,
    List<WholesaleTier>? wholesaleTiers,
    List<String>? images,
    List<String>? videoUrls,
    Map<String, String>? specifications,
    List<ItemInformation>? information,
    String? brand,
    String? originCountry,
    int? leadTimeDays,
    int? createdAt,
    List<String>? searchKeywords,
    ItemStats? stats,
    double? trendingScore,
    bool? isArchived,
    bool? isActive,
  }) {
    return ItemModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      primaryCategoryId: primaryCategoryId ?? this.primaryCategoryId,
      categoryPath: categoryPath ?? this.categoryPath,
      basePrice: basePrice ?? this.basePrice,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      minOrderQuantity: minOrderQuantity ?? this.minOrderQuantity,
      totalStock: totalStock ?? this.totalStock,
      hasVariants: hasVariants ?? this.hasVariants,
      variants: variants ?? this.variants,
      wholesaleTiers: wholesaleTiers ?? this.wholesaleTiers,
      images: images ?? this.images,
      videoUrls: videoUrls ?? this.videoUrls,
      specifications: specifications ?? this.specifications,
      information: information ?? this.information,
      brand: brand ?? this.brand,
      originCountry: originCountry ?? this.originCountry,
      leadTimeDays: leadTimeDays ?? this.leadTimeDays,
      createdAt: createdAt ?? this.createdAt,
      searchKeywords: searchKeywords ?? this.searchKeywords,
      stats: stats ?? this.stats,
      trendingScore: trendingScore ?? this.trendingScore,
      isArchived: isArchived ?? this.isArchived,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sellerId': sellerId,
      'name': name,
      'description': description,
      'sku': sku,
      'primaryCategoryId': primaryCategoryId,
      'categoryPath': categoryPath,
      'basePrice': basePrice,
      'discountedPrice': discountedPrice,
      'minOrderQuantity': minOrderQuantity,
      'totalStock': totalStock,
      'hasVariants': hasVariants,
      'variants': variants.map((x) => x.toMap()).toList(),
      'wholesaleTiers': wholesaleTiers.map((x) => x.toMap()).toList(),
      'images': images,
      'videoUrls': videoUrls,
      'specifications': specifications,
      'information': information.map((x) => x.toMap()).toList(),
      'brand': brand,
      'originCountry': originCountry,
      'leadTimeDays': leadTimeDays,
      'createdAt': createdAt,
      'searchKeywords': searchKeywords,
      'stats': stats.toMap(),
      'trendingScore': trendingScore,
      'isArchived': isArchived,
      'isActive': isActive,
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map, String docId) {
    return ItemModel(
      id: docId,
      sellerId: map['sellerId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      sku: map['sku'] ?? '',
      primaryCategoryId: map['primaryCategoryId'] ?? '',
      categoryPath: List<String>.from(map['categoryPath'] ?? []),
      basePrice: (map['basePrice'] ?? 0).toDouble(),
      discountedPrice: map['discountedPrice']?.toDouble(),
      minOrderQuantity: map['minOrderQuantity'] ?? 1,
      totalStock: map['totalStock'] ?? 0,
      hasVariants: map['hasVariants'] ?? false,
      variants: (map['variants'] as List<dynamic>?)
          ?.map((x) => ProductVariant.fromMap(x as Map<String, dynamic>))
          .toList() ?? [],
      wholesaleTiers: (map['wholesaleTiers'] as List<dynamic>?)
          ?.map((x) => WholesaleTier.fromMap(x as Map<String, dynamic>))
          .toList() ?? [],
      images: List<String>.from(map['images'] ?? []),
      videoUrls: List<String>.from(map['videoUrls'] ?? []),
      specifications: Map<String, String>.from(map['specifications'] ?? {}),
      information: (map['information'] as List<dynamic>?)
          ?.map((x) => ItemInformation.fromMap(x as Map<String, dynamic>))
          .toList() ?? [],
      brand: map['brand'] ?? '',
      originCountry: map['originCountry'] ?? '',
      leadTimeDays: map['leadTimeDays'],
      createdAt: map['createdAt'] ?? 0,
      searchKeywords: List<String>.from(map['searchKeywords'] ?? []),
      stats: ItemStats.fromMap(map['stats'] ?? {}),
      trendingScore: (map['trendingScore'] ?? 0.0).toDouble(),
      isArchived: map['isArchived'] ?? false,
      isActive: map['isActive'] ?? true,
    );
  }
}

class ItemInformation {
  final String title;
  final String content;
  final String? imageUrl;

  ItemInformation({
    required this.title,
    required this.content,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'content': content,
    'imageUrl': imageUrl,
  };

  factory ItemInformation.fromMap(Map<String, dynamic> map) {
    return ItemInformation(
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
    );
  }
}

class ItemStats {
  final int soldCount;
  final int viewCount;
  final int cartAddCount;
  final int wishlistCount;
  final double revenue;
  final double averageRating;
  final int reviewCount;
  final int? lastSoldAt;

  ItemStats({
    this.soldCount = 0,
    this.viewCount = 0,
    this.cartAddCount = 0,
    this.wishlistCount = 0,
    this.revenue = 0.0,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.lastSoldAt,
  });

  factory ItemStats.fromMap(Map<String, dynamic> map) => ItemStats(
    soldCount: (map['soldCount'] ?? 0).toInt(),
    viewCount: (map['viewCount'] ?? 0).toInt(),
    cartAddCount: (map['cartAddCount'] ?? 0).toInt(),
    wishlistCount: (map['wishlistCount'] ?? 0).toInt(),
    revenue: (map['revenue'] ?? 0).toDouble(),
    averageRating: (map['averageRating'] ?? 0).toDouble(),
    reviewCount: (map['reviewCount'] ?? 0).toInt(),
    lastSoldAt: map['lastSoldAt'],
  );

  Map<String, dynamic> toMap() => {
    'soldCount': soldCount,
    'viewCount': viewCount,
    'cartAddCount': cartAddCount,
    'wishlistCount': wishlistCount,
    'revenue': revenue,
    'averageRating': averageRating,
    'reviewCount': reviewCount,
    'lastSoldAt': lastSoldAt,
  };
}

class WholesaleTier {
  final int minQuantity;
  final double pricePerUnit;

  WholesaleTier({required this.minQuantity, required this.pricePerUnit});

  Map<String, dynamic> toMap() => {
    'minQuantity': minQuantity,
    'pricePerUnit': pricePerUnit,
  };

  factory WholesaleTier.fromMap(Map<String, dynamic> map) {
    return WholesaleTier(
      minQuantity: map['minQuantity'] ?? 0,
      pricePerUnit: (map['pricePerUnit'] ?? 0).toDouble(),
    );
  }
}

class ProductVariant {
  final String id;
  final String name;
  final String sku;
  final String color;
  final String? colorHex;
  final String size;
  final int stockQuantity;

  ProductVariant({
    required this.id,
    required this.name,
    required this.sku,
    required this.color,
    this.colorHex,
    required this.size,
    required this.stockQuantity,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'sku': sku,
    'color': color,
    'colorHex': colorHex,
    'size': size,
    'stockQuantity': stockQuantity,
  };

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      sku: map['sku'] ?? '',
      color: map['color'] ?? '',
      colorHex: map['colorHex'],
      size: map['size'] ?? '',
      stockQuantity: map['stockQuantity'] ?? 0,
    );
  }
}
