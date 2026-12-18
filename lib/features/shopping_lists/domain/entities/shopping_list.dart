import "package:equatable/equatable.dart";

import "../../shopping_item.dart";

class ShoppingList extends Equatable {
  final String id;
  final String name;
  final String supermarket;
  final DateTime createdAt;
  final List<ShoppingItem> items;
  final DateTime? reminderAt;

  const ShoppingList({
    required this.id,
    required this.name,
    this.supermarket = "",
    required this.createdAt,
    this.items = const [],
    this.reminderAt,
  });

  double get estimatedTotal {
    return _sum(items);
  }

  double get purchasedTotal {
    return _sum(items.where((item) => item.isPurchased).toList());
  }

  double _sum(List<ShoppingItem> products) {
    final total = products.fold<double>(
      0,
      (sum, item) => sum + (item.subtotal ?? 0),
    );

    return (total * 100).roundToDouble() / 100;
  }

  int get purchasedItemsCount {
    return items.where((item) => item.isPurchased).length;
  }

  int get pendingItemsCount {
    return items.where((item) => !item.isPurchased).length;
  }

  int get itemsWithoutPriceCount {
    return items.where((item) => item.unitPrice == null).length;
  }

  int get purchasedItemsWithoutPriceCount {
    return items
        .where((item) => item.isPurchased && item.unitPrice == null)
        .length;
  }

  bool get hasPartialEstimatedTotal {
    return itemsWithoutPriceCount > 0;
  }

  bool get hasPartialPurchasedTotal {
    return purchasedItemsWithoutPriceCount > 0;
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
    DateTime? reminderAt,
    bool clearReminder = false,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      supermarket: supermarket ?? this.supermarket,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      reminderAt: clearReminder ? null : reminderAt ?? this.reminderAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "supermarket": supermarket,
      "createdAt": createdAt.toIso8601String(),
      "items": items.map((item) => item.toMap()).toList(),
      "reminderAt": reminderAt?.toIso8601String(),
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
      reminderAt: DateTime.tryParse(map["reminderAt"]?.toString() ?? ""),
    );
  }

  @override
  List<Object?> get props => [id, name, supermarket, createdAt, items, reminderAt];
}
