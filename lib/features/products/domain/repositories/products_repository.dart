import "../entities/product.dart";

abstract class ProductsRepository {
  // Listar produtos
  Future<List<Product>> getProducts();

  // Buscar produto pelo ID
  Future<Product?> getProductById(String id);

  // Pesquisar produtos cadastrados
  Future<List<Product>> searchProducts(String query);

  // Filtrar por categoria
  Future<List<Product>> getProductsByCategory(String category);

  // Listar favoritos
  Future<List<Product>> getFavoriteProducts();

  // Cadastrar produto
  Future<void> addProduct(Product product);

  // Atualizar produto
  Future<void> updateProduct(Product product);

  // Excluir produto
  Future<void> deleteProduct(String id);

  // Alternar favorito
  Future<void> toggleFavorite(String id);

  // Verificar código de barras duplicado
  Future<bool> barcodeExists(String barcode, {String? excludeProductId});

  // Atualizar último preço pago
  Future<void> updateLastPaidPrice({
    required String productId,
    required double price,
    required String unit,
    required DateTime date,
  });

  // Pesquisar na Open Food Facts pelo código de barras
  Future<Map<String, dynamic>?> searchExternalByBarcode(String barcode);

  // Pesquisar na Open Food Facts pelo nome
  Future<List<Map<String, dynamic>>> searchExternalByName(String name);
}
