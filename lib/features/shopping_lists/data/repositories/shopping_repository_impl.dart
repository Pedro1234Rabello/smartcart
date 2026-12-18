import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";

import "../../domain/entities/shopping_list.dart";
import "../../shopping_item.dart";
import "shopping_repository.dart";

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

  Stream<List<ShoppingList>> watchLists() {
    debugPrint("PRODUTOS: iniciando consulta ao Firestore");

    return _listsCollection
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
          debugPrint("FIRESTORE: ${snapshot.docs.length} listas recebidas");

          return snapshot.docs.map((doc) {
            return ShoppingList.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  Future<void> createList(ShoppingList shoppingList) async {
    debugPrint("REPOSITÓRIO: criando lista ${shoppingList.name}");

    await _listsCollection.doc(shoppingList.id).set(shoppingList.toMap());

    debugPrint("REPOSITÓRIO: lista criada");
  }

  Future<void> updateList(ShoppingList shoppingList) async {
    debugPrint("REPOSITÓRIO: atualizando lista");

    await _listsCollection.doc(shoppingList.id).update({
      "name": shoppingList.name,
      "supermarket": shoppingList.supermarket,
      "reminderAt": shoppingList.reminderAt?.toIso8601String(),
    });

    debugPrint("REPOSITÓRIO: lista atualizada");
  }

  Future<void> deleteList(String listId) async {
    await _listsCollection.doc(listId).delete();
  }

  Future<ShoppingList> _getList(String listId) async {
    debugPrint("BUSCANDO LISTA: $listId");

    final snapshot = await _listsCollection.doc(listId).get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw Exception("Lista não encontrada.");
    }

    debugPrint("LISTA ENCONTRADA: $listId");

    return ShoppingList.fromMap(snapshot.id, snapshot.data()!);
  }

  Future<void> _saveItems(String listId, List<ShoppingItem> items) async {
    debugPrint("SALVANDO ${items.length} PRODUTOS");

    await _listsCollection.doc(listId).update({
      "items": items.map((item) => item.toMap()).toList(),
    });

    debugPrint("PRODUTOS SALVOS NO FIRESTORE");
  }

  Future<void> addItem(String listId, ShoppingItem item) async {
    debugPrint("REPOSITÓRIO: adicionando ${item.name}");

    final list = await _getList(listId);

    await _saveItems(listId, [...list.items, item]);
  }

  Future<void> updateItem(String listId, ShoppingItem item) async {
    final stopwatch = Stopwatch()..start();

    debugPrint("========== UPDATE ITEM ==========");
    debugPrint("PRODUTO: ${item.name}");
    debugPrint("ID: ${item.id}");

    try {
      debugPrint("1 - BUSCANDO LISTA");

      final list = await _getList(listId);

      debugPrint("2 - LISTA ENCONTRADA: ${stopwatch.elapsedMilliseconds} ms");

      final itemExists = list.items.any(
        (currentItem) => currentItem.id == item.id,
      );

      debugPrint("3 - PRODUTO ENCONTRADO: $itemExists");

      if (!itemExists) {
        throw Exception("Produto não encontrado na lista.");
      }

      final updatedItems = list.items.map((currentItem) {
        if (currentItem.id == item.id) {
          return item;
        }

        return currentItem;
      }).toList();

      debugPrint("4 - PRODUTOS ATUALIZADOS: ${updatedItems.length}");

      debugPrint("5 - INICIANDO GRAVAÇÃO");

      await _saveItems(listId, updatedItems);

      debugPrint("6 - GRAVAÇÃO CONCLUÍDA: ${stopwatch.elapsedMilliseconds} ms");
    } catch (error, stackTrace) {
      debugPrint("ERRO UPDATE ITEM: $error");
      debugPrint("$stackTrace");

      rethrow;
    } finally {
      stopwatch.stop();

      debugPrint(
        "TEMPO TOTAL UPDATE ITEM: ${stopwatch.elapsedMilliseconds} ms",
      );

      debugPrint("========== FIM UPDATE ITEM ==========");
    }
  }

  Future<void> deleteItem(String listId, String itemId) async {
    final list = await _getList(listId);

    final updatedItems = list.items.where((item) => item.id != itemId).toList();

    await _saveItems(listId, updatedItems);
  }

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
