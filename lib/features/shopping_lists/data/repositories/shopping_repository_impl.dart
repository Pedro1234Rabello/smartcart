import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";

import "../../shopping_item.dart";
import "../../domain/entities/shopping_list.dart";
import "../repositories/shopping_repository.dart";

class ShoppingRepositoryImpl implements ShoppingRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  ShoppingRepositoryImpl({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : firestore = firestore ?? FirebaseFirestore.instance,
      auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _listsCollection {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception("Usuário não autenticado.");
    }

    return firestore
        .collection("users")
        .doc(user.uid)
        .collection("shopping_lists");
  }

  @override
  Stream<List<ShoppingList>> watchLists() {
    return _listsCollection
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ShoppingList.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  @override
  Future<void> createList(ShoppingList shoppingList) async {
    await _listsCollection.doc(shoppingList.id).set(shoppingList.toMap());
  }

  @override
  Future<void> updateList(ShoppingList shoppingList) async {
    await _listsCollection.doc(shoppingList.id).update({
      "name": shoppingList.name,
      "supermarket": shoppingList.supermarket,
    });
  }

  @override
  Future<void> deleteList(String listId) async {
    await _listsCollection.doc(listId).delete();
  }

  Future<ShoppingList> _getList(String listId) async {
    final snapshot = await _listsCollection.doc(listId).get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw Exception("Lista não encontrada.");
    }

    return ShoppingList.fromMap(snapshot.id, snapshot.data()!);
  }

  Future<void> _saveItems(String listId, List<ShoppingItem> items) async {
    await _listsCollection.doc(listId).update({
      "items": items.map((item) => item.toMap()).toList(),
    });
  }

  @override
  Future<void> addItem(String listId, ShoppingItem item) async {
    final list = await _getList(listId);

    await _saveItems(listId, [...list.items, item]);
  }

  @override
  Future<void> updateItem(String listId, ShoppingItem item) async {
    final list = await _getList(listId);

    final updatedItems = list.items.map((currentItem) {
      return currentItem.id == item.id ? item : currentItem;
    }).toList();

    await _saveItems(listId, updatedItems);
  }

  @override
  Future<void> deleteItem(String listId, String itemId) async {
    final list = await _getList(listId);

    final updatedItems = list.items.where((item) => item.id != itemId).toList();

    await _saveItems(listId, updatedItems);
  }

  @override
  Future<void> toggleItemPurchased(String listId, String itemId) async {
    final list = await _getList(listId);

    final updatedItems = list.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(isPurchased: !item.isPurchased);
      }

      return item;
    }).toList();

    await _saveItems(listId, updatedItems);
  }
}
