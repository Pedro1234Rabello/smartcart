import "../../shopping_item.dart";
import "../../domain/entities/shopping_list.dart";

abstract class ShoppingRepository {
  Stream<List<ShoppingList>> watchLists();

  Future<void> createList(ShoppingList shoppingList);

  Future<void> updateList(ShoppingList shoppingList);

  Future<void> deleteList(String listId);

  Future<void> addItem(String listId, ShoppingItem item);

  Future<void> updateItem(String listId, ShoppingItem item);

  Future<void> deleteItem(String listId, String itemId);

  Future<void> toggleItemPurchased(String listId, String itemId);
}
