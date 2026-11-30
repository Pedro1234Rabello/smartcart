import "package:equatable/equatable.dart";

import "../../shopping_item.dart";

class ShoppingList extends Equatable {
  final String id;
  final String name;
  final String supermarket;
  final DateTime createdAt;
  final List<ShoppingItem> items;

  const ShoppingList({
    required this.id,
    required this.name,
    this.supermarket = "",
    required this.createdAt,
    this.items = const [],
  });

  double get estimatedTotal {
    return items.fold(0, (total, item) => total + item.subtotal);
  }

  double get purchasedTotal {
    return items
        .where((item) => item.isPurchased)
        .fold(0, (total, item) => total + item.subtotal);
  }

  int get purchasedItemsCount {
    return items.where((item) => item.isPurchased).length;
  }

  int get pendingItemsCount {
    return items.where((item) => !item.isPurchased).length;
  }

  double get progress {
    if (items.isEmpty) return 0;
    return purchasedItemsCount / items.length;
  }

  ShoppingList copyWith({
    String? id,
    String? name,
    String? supermarket,
    DateTime? createdAt,
    List<ShoppingItem>? items,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      supermarket: supermarket ?? this.supermarket,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "supermarket": supermarket,
      "createdAt": createdAt.toIso8601String(),
      "items": items.map((item) => item.toMap()).toList(),
    };
  }

  factory ShoppingList.fromMap(String id, Map<String, dynamic> map) {
    final rawItems = map["items"] as List<dynamic>? ?? [];

    return ShoppingList(
      id: id,
      name: map["name"]?.toString() ?? "Nova lista",
      supermarket: map["supermarket"]?.toString() ?? "",
      createdAt:
          DateTime.tryParse(map["createdAt"]?.toString() ?? "") ??
          DateTime.now(),
      items: rawItems
          .whereType<Map>()
          .map((item) => ShoppingItem.fromMap(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, name, supermarket, createdAt, items];
}
