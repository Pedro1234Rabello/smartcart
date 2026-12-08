import "../../domain/entities/product.dart";

enum ProductsStatus { initial, loading, success, error }

class ProductsState {
  final ProductsStatus status;
  final List<Product> products;
  final List<Map<String, dynamic>> externalProducts;
  final String searchQuery;
  final String? selectedCategory;
  final bool favoritesOnly;
  final bool externalLoading;
  final String? errorMessage;

  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const [],
    this.externalProducts = const [],
    this.searchQuery = "",
    this.selectedCategory,
    this.favoritesOnly = false,
    this.externalLoading = false,
    this.errorMessage,
  });

  // Produtos que devem aparecer na tela após aplicar os filtros
  List<Product> get filteredProducts {
    return products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (product.barcode ?? "").contains(searchQuery);

      final matchesCategory =
          selectedCategory == null || product.category == selectedCategory;

      final matchesFavorite = !favoritesOnly || product.isFavorite;

      return matchesSearch && matchesCategory && matchesFavorite;
    }).toList();
  }

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    List<Map<String, dynamic>>? externalProducts,
    String? searchQuery,
    String? selectedCategory,
    bool clearSelectedCategory = false,
    bool? favoritesOnly,
    bool? externalLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      externalProducts: externalProducts ?? this.externalProducts,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: clearSelectedCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      externalLoading: externalLoading ?? this.externalLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
