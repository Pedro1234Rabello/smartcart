import "package:equatable/equatable.dart";

class ShoppingItem extends Equatable {
  final String id;
  final String? productId;
  final String? brand;
  final String? imageUrl;
  final String name;
  final double quantity;
  final String unit;
  final double? unitPrice;
  final String category;
  final bool isPurchased;

  const ShoppingItem({
    required this.id,
    this.productId,
    this.brand,
    this.imageUrl,
    required this.name,
    this.quantity = 1,
    this.unit = "un",
    this.unitPrice,
    this.category = "Outros",
    this.isPurchased = false,
  });

  double? get subtotal {
    if (unitPrice == null) return null;

    return _roundCurrency(quantity * unitPrice!);
  }

  double _roundCurrency(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  ShoppingItem copyWith({
    String? id,
    String? productId,
    String? brand,
    String? imageUrl,
    String? name,
    double? quantity,
    String? unit,
    double? unitPrice,
    bool clearUnitPrice = false,
    String? category,
    bool? isPurchased,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: clearUnitPrice ? null : unitPrice ?? this.unitPrice,
      category: category ?? this.category,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "productId": productId,
      "brand": brand,
      "imageUrl": imageUrl,
      "name": name,
      "quantity": quantity,
      "unit": unit,
      "unitPrice": unitPrice,
      "category": category,
      "isPurchased": isPurchased,
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map["id"]?.toString() ?? "",
      productId: map["productId"]?.toString(),
      brand: map["brand"]?.toString(),
      imageUrl: map["imageUrl"]?.toString(),
      name: map["name"]?.toString() ?? "",
      quantity: (map["quantity"] as num?)?.toDouble() ?? 1,
      unit: map["unit"]?.toString() ?? "un",
      unitPrice: (map["unitPrice"] as num?)?.toDouble(),
      category: map["category"]?.toString() ?? "Outros",
      isPurchased: map["isPurchased"] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    brand,
    imageUrl,
    name,
    quantity,
    unit,
    unitPrice,
    category,
    isPurchased,
  ];
}
