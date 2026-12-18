import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../domain/entities/product.dart";

class ProductsFirestore {
  final FirebaseFirestore _firestore;

  ProductsFirestore({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _productsCollection(String userId) {
    return _firestore.collection("users").doc(userId).collection("products");
  }

  // Converter documentos do Firestore em produtos.
  List<Product> _convertDocuments(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    debugPrint("PRODUTOS: iniciando conversão");

    final stopwatch = Stopwatch()..start();

    final products = snapshot.docs.map((doc) {
      try {
        return Product.fromMap(doc.data(), id: doc.id);
      } catch (e) {
        debugPrint("ERRO NO PRODUTO ${doc.id}: $e");
        throw Exception("Erro ao converter o produto ${doc.id}: $e");
      }
    }).toList();

    debugPrint(
      "PRODUTOS: conversão concluída em "
      "${stopwatch.elapsedMilliseconds} ms",
    );

    stopwatch.stop();

    return products;
  }

  // Listar produtos.
  Future<List<Product>> getProducts(String userId) async {
    final stopwatch = Stopwatch()..start();

    debugPrint("PRODUTOS: iniciando consulta ao Firestore");

    try {
      final snapshot = await _productsCollection(userId).orderBy("name").get();

      debugPrint("PRODUTOS: consulta concluída");
      debugPrint("PRODUTOS: documentos encontrados: ${snapshot.docs.length}");
      debugPrint(
        "PRODUTOS: tempo da consulta: "
        "${stopwatch.elapsedMilliseconds} ms",
      );

      final products = _convertDocuments(snapshot);

      debugPrint("PRODUTOS: carregamento finalizado");

      return products;
    } catch (e, stackTrace) {
      debugPrint("PRODUTOS: ERRO AO CARREGAR: $e");
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    } finally {
      stopwatch.stop();
      debugPrint("PRODUTOS: tempo total: ${stopwatch.elapsedMilliseconds} ms");
    }
  }

  // Buscar produto pelo ID.
  Future<Product?> getProductById(String userId, String productId) async {
    final doc = await _productsCollection(userId).doc(productId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Product.fromMap(doc.data()!, id: doc.id);
  }

  // Pesquisar por nome ou código de barras.
  Future<List<Product>> searchProducts(String userId, String query) async {
    final products = await getProducts(userId);
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return products;
    }

    return products.where((product) {
      final name = product.name.toLowerCase();
      final brand = (product.brand ?? "").toLowerCase();
      final barcode = product.barcode ?? "";

      return name.contains(normalizedQuery) ||
          brand.contains(normalizedQuery) ||
          barcode.contains(normalizedQuery);
    }).toList();
  }

  // Filtrar por categoria.
  Future<List<Product>> getProductsByCategory(
    String userId,
    String category,
  ) async {
    final snapshot = await _productsCollection(userId)
        .where("category", isEqualTo: category)
        .orderBy("name")
        .get();

    return _convertDocuments(snapshot);
  }

  // Listar favoritos.
  Future<List<Product>> getFavoriteProducts(String userId) async {
    final snapshot = await _productsCollection(userId)
        .where("isFavorite", isEqualTo: true)
        .orderBy("name")
        .get();

    return _convertDocuments(snapshot);
  }

  // Cadastrar produto.
  Future<void> addProduct(String userId, Product product) async {
    final barcode = product.barcode?.trim();

    if (barcode != null && barcode.isNotEmpty) {
      final exists = await barcodeExists(userId, barcode);

      if (exists) {
        throw Exception(
          "Já existe um produto cadastrado com esse código de barras.",
        );
      }
    }

    await _productsCollection(userId).add(product.toMap());
  }

  // Atualizar produto.
  Future<void> updateProduct(String userId, Product product) async {
    final barcode = product.barcode?.trim();

    if (barcode != null && barcode.isNotEmpty) {
      final exists = await barcodeExists(
        userId,
        barcode,
        excludeProductId: product.id,
      );

      if (exists) {
        throw Exception("Esse código de barras já pertence a outro produto.");
      }
    }

    final batch = _firestore.batch();
    batch.update(_productsCollection(userId).doc(product.id), product.toMap());

    final openLists = await _firestore
        .collection("users")
        .doc(userId)
        .collection("shopping_lists")
        .get();

    for (final listDocument in openLists.docs) {
      final data = listDocument.data();
      final rawItems = data["items"] as List<dynamic>? ?? [];
      var changed = false;
      final updatedItems = rawItems.map((rawItem) {
        if (rawItem is! Map) return rawItem;
        final item = Map<String, dynamic>.from(rawItem);
        if (item["productId"] == product.id) {
          item["name"] = product.name;
          item["category"] = product.category;
          item["brand"] = product.brand;
          item["imageUrl"] = product.imageUrl;
          changed = true;
        }
        return item;
      }).toList();

      if (changed) {
        batch.update(listDocument.reference, {"items": updatedItems});
      }
    }

    await batch.commit();
  }

  // Excluir produto.
  Future<void> deleteProduct(String userId, String productId) async {
    await _productsCollection(userId).doc(productId).delete();
  }

  // Verificar código de barras duplicado.
  Future<bool> barcodeExists(
    String userId,
    String barcode, {
    String? excludeProductId,
  }) async {
    final snapshot = await _productsCollection(userId)
        .where("barcode", isEqualTo: barcode)
        .limit(2)
        .get();

    return snapshot.docs.any((doc) => doc.id != excludeProductId);
  }

  // Alternar favorito.
  Future<void> toggleFavorite(String userId, String productId) async {
    final reference = _productsCollection(userId).doc(productId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw Exception("Produto não encontrado.");
      }

      final currentFavorite = snapshot.data()?["isFavorite"] as bool? ?? false;

      transaction.update(reference, {
        "isFavorite": !currentFavorite,
        "updatedAt": DateTime.now().toIso8601String(),
      });
    });
  }

  // Atualizar último preço pago.
  Future<void> updateLastPaidPrice({
    required String userId,
    required String productId,
    required double price,
    required String unit,
    required DateTime date,
  }) async {
    await _productsCollection(userId).doc(productId).update({
      "lastPaidPrice": price,
      "lastPaidUnit": unit,
      "lastPaidAt": date.toIso8601String(),
      "updatedAt": DateTime.now().toIso8601String(),
    });
  }
}
