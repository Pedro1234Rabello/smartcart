import "package:equatable/equatable.dart";

import "../../shopping_item.dart";
import "../../domain/entities/shopping_list.dart";

abstract class ShoppingEvent extends Equatable {
  const ShoppingEvent();

  @override
  List<Object?> get props => [];
}

class ShoppingStarted extends ShoppingEvent {
  const ShoppingStarted();
}

class ShoppingListCreated extends ShoppingEvent {
  final ShoppingList shoppingList;

  const ShoppingListCreated(this.shoppingList);

  @override
  List<Object?> get props => [shoppingList];
}

class ShoppingListUpdated extends ShoppingEvent {
  final ShoppingList shoppingList;

  const ShoppingListUpdated(this.shoppingList);

  @override
  List<Object?> get props => [shoppingList];
}

class ShoppingListDeleted extends ShoppingEvent {
  final String listId;

  const ShoppingListDeleted(this.listId);

  @override
  List<Object?> get props => [listId];
}

class ShoppingItemAdded extends ShoppingEvent {
  final String listId;
  final ShoppingItem item;

  const ShoppingItemAdded({required this.listId, required this.item});

  @override
  List<Object?> get props => [listId, item];
}

class ShoppingItemUpdated extends ShoppingEvent {
  final String listId;
  final ShoppingItem item;

  const ShoppingItemUpdated({required this.listId, required this.item});

  @override
  List<Object?> get props => [listId, item];
}

class ShoppingItemDeleted extends ShoppingEvent {
  final String listId;
  final String itemId;

  const ShoppingItemDeleted({required this.listId, required this.itemId});

  @override
  List<Object?> get props => [listId, itemId];
}

class ShoppingItemPurchasedToggled extends ShoppingEvent {
  final String listId;
  final String itemId;

  const ShoppingItemPurchasedToggled({
    required this.listId,
    required this.itemId,
  });

  @override
  List<Object?> get props => [listId, itemId];
}
