import "package:cloud_firestore/cloud_firestore.dart";

import "../../domain/entities/product.dart";

class ProductsFirestore {
  final FirebaseFirestore _firestore;

  ProductsFirestore({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _productsCollection(String userId) {
    return _firestore.collection("users").doc(userId).collection("products");
  }

  // Listar produtos
  Future<List<Product>> getProducts(String userId) async {
    final snapshot = await _productsCollection(userId).orderBy("name").get();

    return snapshot.docs.map((doc) {
      return Product.fromMap(doc.data(), id: doc.id);
    }).toList();
  }

  // Buscar produto pelo ID
  Future<Product?> getProductById(String userId, String productId) async {
    final doc = await _productsCollection(userId).doc(productId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Product.fromMap(doc.data()!, id: doc.id);
  }

  // Pesquisar por nome ou código de barras
  Future<List<Product>> searchProducts(String userId, String query) async {
    final products = await getProducts(userId);
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return products;
    }

    return products.where((product) {
      final name = product.name.toLowerCase();
      final barcode = product.barcode ?? "";

      return name.contains(normalizedQuery) ||
          barcode.contains(normalizedQuery);
    }).toList();
  }

  // Filtrar por categoria
  Future<List<Product>> getProductsByCategory(
    String userId,
    String category,
  ) async {
    final snapshot = await _productsCollection(userId)
        .where("category", isEqualTo: category)
        .orderBy("name")
        .get();

    return snapshot.docs.map((doc) {
      return Product.fromMap(doc.data(), id: doc.id);
    }).toList();
  }

  // Listar favoritos
  Future<List<Product>> getFavoriteProducts(String userId) async {
    final snapshot = await _productsCollection(userId)
        .where("isFavorite", isEqualTo: true)
        .get();

    return snapshot.docs.map((doc) {
      return Product.fromMap(doc.data(), id: doc.id);
    }).toList();
  }

  // Cadastrar produto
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

  // Atualizar produto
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

    await _productsCollection(userId).doc(product.id).update(product.toMap());
  }

  // Excluir produto
  Future<void> deleteProduct(String userId, String productId) async {
    await _productsCollection(userId).doc(productId).delete();
  }

  // Verificar código de barras duplicado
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

  // Alternar favorito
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

  // Atualizar último preço pago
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
