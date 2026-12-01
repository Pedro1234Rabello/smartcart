import "package:equatable/equatable.dart";

class ShoppingItem extends Equatable {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double? unitPrice;
  final String category;
  final bool isPurchased;

  const ShoppingItem({
    required this.id,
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
    name,
    quantity,
    unit,
    unitPrice,
    category,
    isPurchased,
  ];
}
