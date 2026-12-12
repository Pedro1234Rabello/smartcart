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

  List<Product> get filteredProducts {
    final query = searchQuery.trim().toLowerCase();

    final result = products.where((product) {
      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          (product.brand ?? "").toLowerCase().contains(query) ||
          (product.barcode ?? "").contains(query);

      final matchesCategory =
          selectedCategory == null || product.category == selectedCategory;

      final matchesFavorite = !favoritesOnly || product.isFavorite;

      return matchesSearch && matchesCategory && matchesFavorite;
    }).toList();

    return result;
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
