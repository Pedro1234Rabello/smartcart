import "package:cloud_firestore/cloud_firestore.dart";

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

  // Converter valores para String.
  static String? _toNullableString(dynamic value) {
    if (value == null) return null;

    return value.toString();
  }

  // Converter valores para DateTime.
  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value.toString());
  }

  // Converter informações nutricionais.
  static Map<String, dynamic>? _toNutritionInfo(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  // Criar uma cópia do produto.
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

  // Converter produto para Map.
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

  // Converter Map do Firestore para Product.
  factory Product.fromMap(Map<String, dynamic> map, {required String id}) {
    return Product(
      id: id,
      name: _toNullableString(map["name"]) ?? "",
      category: _toNullableString(map["category"]) ?? "Outros",
      defaultUnit: _toNullableString(map["defaultUnit"]) ?? "un",
      brand: _toNullableString(map["brand"]),
      barcode: _toNullableString(map["barcode"]),
      imageUrl: _toNullableString(map["imageUrl"]),
      ingredients: _toNullableString(map["ingredients"]),
      nutritionInfo: _toNutritionInfo(map["nutritionInfo"]),
      isFavorite: map["isFavorite"] == true,
      lastPaidPrice: map["lastPaidPrice"] is num
          ? (map["lastPaidPrice"] as num).toDouble()
          : double.tryParse(map["lastPaidPrice"]?.toString() ?? ""),
      lastPaidUnit: _toNullableString(map["lastPaidUnit"]),
      lastPaidAt: _toDateTime(map["lastPaidAt"]),
      createdAt: _toDateTime(map["createdAt"]) ?? DateTime.now(),
      updatedAt: _toDateTime(map["updatedAt"]) ?? DateTime.now(),
    );
  }
}
