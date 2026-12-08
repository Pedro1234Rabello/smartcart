import "package:firebase_auth/firebase_auth.dart";

import "../../domain/entities/product.dart";
import "../../domain/repositories/products_repository.dart";
import "../datasources/products_firestore.dart";
import "../datasources/open_food_facts_api.dart";

class ProductsRepositoryImpl implements ProductsRepository {
  final ProductsFirestore _firestore;
  final OpenFoodFactsApi _api;
  final FirebaseAuth _auth;

  ProductsRepositoryImpl({
    ProductsFirestore? firestore,
    OpenFoodFactsApi? api,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? ProductsFirestore(),
       _api = api ?? OpenFoodFactsApi(),
       _auth = auth ?? FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("Usuário não autenticado.");
    }

    return user.uid;
  }

  @override
  Future<List<Product>> getProducts() {
    return _firestore.getProducts(_userId);
  }

  @override
  Future<Product?> getProductById(String id) {
    return _firestore.getProductById(_userId, id);
  }

  @override
  Future<List<Product>> searchProducts(String query) {
    return _firestore.searchProducts(_userId, query);
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) {
    return _firestore.getProductsByCategory(_userId, category);
  }

  @override
  Future<List<Product>> getFavoriteProducts() {
    return _firestore.getFavoriteProducts(_userId);
  }

  @override
  Future<void> addProduct(Product product) {
    return _firestore.addProduct(_userId, product);
  }

  @override
  Future<void> updateProduct(Product product) {
    return _firestore.updateProduct(_userId, product);
  }

  @override
  Future<void> deleteProduct(String id) {
    return _firestore.deleteProduct(_userId, id);
  }

  @override
  Future<void> toggleFavorite(String id) {
    return _firestore.toggleFavorite(_userId, id);
  }

  @override
  Future<bool> barcodeExists(String barcode, {String? excludeProductId}) {
    return _firestore.barcodeExists(
      _userId,
      barcode,
      excludeProductId: excludeProductId,
    );
  }

  @override
  Future<void> updateLastPaidPrice({
    required String productId,
    required double price,
    required String unit,
    required DateTime date,
  }) {
    return _firestore.updateLastPaidPrice(
      userId: _userId,
      productId: productId,
      price: price,
      unit: unit,
      date: date,
    );
  }

  // Pesquisar na Open Food Facts pelo código de barras
  Future<Map<String, dynamic>?> searchExternalByBarcode(String barcode) {
    return _api.searchByBarcode(barcode);
  }

  // Pesquisar na Open Food Facts pelo nome
  Future<List<Map<String, dynamic>>> searchExternalByName(String name) {
    return _api.searchByName(name);
  }
}
