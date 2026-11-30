import "package:equatable/equatable.dart";

class ShoppingItem extends Equatable {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double unitPrice;
  final String category;
  final bool isPurchased;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.unit = "un",
    this.unitPrice = 0,
    this.category = "Outros",
    this.isPurchased = false,
  });

  double get subtotal => quantity * unitPrice;

  ShoppingItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    double? unitPrice,
    String? category,
    bool? isPurchased,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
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
      unitPrice: (map["unitPrice"] as num?)?.toDouble() ?? 0,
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
