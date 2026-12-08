import "../../domain/entities/product.dart";

abstract class ProductsEvent {}

class LoadProducts extends ProductsEvent {}

class SearchProducts extends ProductsEvent {
  final String query;

  SearchProducts(this.query);
}

class FilterProductsByCategory extends ProductsEvent {
  final String? category;

  FilterProductsByCategory(this.category);
}

class ToggleFavoritesFilter extends ProductsEvent {}

class ToggleProductFavorite extends ProductsEvent {
  final String productId;

  ToggleProductFavorite(this.productId);
}

class AddProduct extends ProductsEvent {
  final Product product;

  AddProduct(this.product);
}

class UpdateProduct extends ProductsEvent {
  final Product product;

  UpdateProduct(this.product);
}

class DeleteProduct extends ProductsEvent {
  final String productId;

  DeleteProduct(this.productId);
}

class SearchExternalProductsByName extends ProductsEvent {
  final String name;

  SearchExternalProductsByName(this.name);
}

class SearchExternalProductByBarcode extends ProductsEvent {
  final String barcode;

  SearchExternalProductByBarcode(this.barcode);
}

class ClearExternalProducts extends ProductsEvent {}
