class Product {
  final String id;
  final String name;
  final String category;
  final String defaultUnit;
  final String? brand;
  final String? barcode;
  final String? imageUrl;
  final String? ingredients;
  final Map<String, dynamic>? nutritionInfo;
  final bool isFavorite;
  final double? lastPaidPrice;
  final String? lastPaidUnit;
  final DateTime? lastPaidAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.defaultUnit,
    this.brand,
    this.barcode,
    this.imageUrl,
    this.ingredients,
    this.nutritionInfo,
    this.isFavorite = false,
    this.lastPaidPrice,
    this.lastPaidUnit,
    this.lastPaidAt,
    required this.createdAt,
    required this.updatedAt,
  });

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? defaultUnit,
    String? brand,
    String? barcode,
    String? imageUrl,
    String? ingredients,
    Map<String, dynamic>? nutritionInfo,
    bool? isFavorite,
    double? lastPaidPrice,
    String? lastPaidUnit,
    DateTime? lastPaidAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      ingredients: ingredients ?? this.ingredients,
      nutritionInfo: nutritionInfo ?? this.nutritionInfo,
      isFavorite: isFavorite ?? this.isFavorite,
      lastPaidPrice: lastPaidPrice ?? this.lastPaidPrice,
      lastPaidUnit: lastPaidUnit ?? this.lastPaidUnit,
      lastPaidAt: lastPaidAt ?? this.lastPaidAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "category": category,
      "defaultUnit": defaultUnit,
      "brand": brand,
      "barcode": barcode,
      "imageUrl": imageUrl,
      "ingredients": ingredients,
      "nutritionInfo": nutritionInfo,
      "isFavorite": isFavorite,
      "lastPaidPrice": lastPaidPrice,
      "lastPaidUnit": lastPaidUnit,
      "lastPaidAt": lastPaidAt?.toIso8601String(),
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map, {required String id}) {
    return Product(
      id: id,
      name: map["name"] ?? "",
      category: map["category"] ?? "Outros",
      defaultUnit: map["defaultUnit"] ?? "un",
      brand: map["brand"],
      barcode: map["barcode"],
      imageUrl: map["imageUrl"],
      ingredients: map["ingredients"],
      nutritionInfo: map["nutritionInfo"] == null
          ? null
          : Map<String, dynamic>.from(map["nutritionInfo"]),
      isFavorite: map["isFavorite"] ?? false,
      lastPaidPrice: (map["lastPaidPrice"] as num?)?.toDouble(),
      lastPaidUnit: map["lastPaidUnit"],
      lastPaidAt: map["lastPaidAt"] == null
          ? null
          : DateTime.tryParse(map["lastPaidAt"].toString()),
      createdAt:
          DateTime.tryParse(map["createdAt"]?.toString() ?? "") ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map["updatedAt"]?.toString() ?? "") ??
          DateTime.now(),
    );
  }
}
