class CategoryModel {
  final String id;
  final String name;
  final String? parentId;
  final String imageUrl;
  final int level;
  final int displayOrder;
  final bool isActive;

  final String slug;

  final List<String> applicableFilters;

  CategoryModel({
    required this.id,
    required this.name,
    this.parentId,
    this.imageUrl = '',
    this.level = 0,
    this.displayOrder = 0,
    this.isActive = true,
    required this.slug,
    this.applicableFilters = const [],
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return CategoryModel(
      id: docId,
      name: map['name'] ?? '',
      parentId: map['parentId'],
      imageUrl: map['imageUrl'] ?? '',
      level: map['level'] ?? 0,
      displayOrder: map['displayOrder'] ?? 0,
      isActive: map['isActive'] ?? true,
      slug: map['slug'] ?? '',
      applicableFilters: List<String>.from(map['applicableFilters'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'parentId': parentId,
      'imageUrl': imageUrl,
      'level': level,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'slug': slug,
      'applicableFilters': applicableFilters,
    };
  }
}