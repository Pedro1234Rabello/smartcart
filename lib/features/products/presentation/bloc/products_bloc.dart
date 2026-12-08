import "package:flutter_bloc/flutter_bloc.dart";

import "../../domain/repositories/products_repository.dart";
import "products_event.dart";
import "products_state.dart";

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductsRepository _repository;

  ProductsBloc({required ProductsRepository repository})
    : _repository = repository,
      super(const ProductsState()) {
    on<LoadProducts>(_onLoadProducts);
    on<SearchProducts>(_onSearchProducts);
    on<FilterProductsByCategory>(_onFilterProductsByCategory);
    on<ToggleFavoritesFilter>(_onToggleFavoritesFilter);
    on<ToggleProductFavorite>(_onToggleProductFavorite);
    on<AddProduct>(_onAddProduct);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);
    on<SearchExternalProductsByName>(_onSearchExternalProductsByName);
    on<SearchExternalProductByBarcode>(_onSearchExternalProductByBarcode);
    on<ClearExternalProducts>(_onClearExternalProducts);
  }

  // Carregar produtos do Firestore
  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductsState> emit,
  ) async {
    emit(state.copyWith(status: ProductsStatus.loading, clearError: true));

    try {
      final products = await _repository.getProducts();

      emit(state.copyWith(status: ProductsStatus.success, products: products));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Pesquisar produtos cadastrados
  void _onSearchProducts(SearchProducts event, Emitter<ProductsState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  // Filtrar por categoria
  void _onFilterProductsByCategory(
    FilterProductsByCategory event,
    Emitter<ProductsState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCategory: event.category,
        clearSelectedCategory: event.category == null,
      ),
    );
  }

  // Mostrar somente favoritos
  void _onToggleFavoritesFilter(
    ToggleFavoritesFilter event,
    Emitter<ProductsState> emit,
  ) {
    emit(state.copyWith(favoritesOnly: !state.favoritesOnly));
  }

  // Alternar favorito de um produto
  Future<void> _onToggleProductFavorite(
    ToggleProductFavorite event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      await _repository.toggleFavorite(event.productId);

      final products = await _repository.getProducts();

      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: products,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Cadastrar produto
  Future<void> _onAddProduct(
    AddProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      await _repository.addProduct(event.product);

      final products = await _repository.getProducts();

      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: products,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Editar produto
  Future<void> _onUpdateProduct(
    UpdateProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      await _repository.updateProduct(event.product);

      final products = await _repository.getProducts();

      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: products,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Excluir produto
  Future<void> _onDeleteProduct(
    DeleteProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      await _repository.deleteProduct(event.productId);

      final products = await _repository.getProducts();

      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: products,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Pesquisar na Open Food Facts pelo nome
  Future<void> _onSearchExternalProductsByName(
    SearchExternalProductsByName event,
    Emitter<ProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        externalLoading: true,
        externalProducts: [],
        clearError: true,
      ),
    );

    try {
      final results = await _repository.searchExternalByName(event.name);

      emit(state.copyWith(externalLoading: false, externalProducts: results));
    } catch (e) {
      emit(state.copyWith(externalLoading: false, errorMessage: e.toString()));
    }
  }

  // Pesquisar na Open Food Facts pelo código de barras
  Future<void> _onSearchExternalProductByBarcode(
    SearchExternalProductByBarcode event,
    Emitter<ProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        externalLoading: true,
        externalProducts: [],
        clearError: true,
      ),
    );

    try {
      final result = await _repository.searchExternalByBarcode(event.barcode);

      emit(
        state.copyWith(
          externalLoading: false,
          externalProducts: result == null ? [] : [result],
        ),
      );
    } catch (e) {
      emit(state.copyWith(externalLoading: false, errorMessage: e.toString()));
    }
  }

  // Limpar resultados da pesquisa externa
  void _onClearExternalProducts(
    ClearExternalProducts event,
    Emitter<ProductsState> emit,
  ) {
    emit(
      state.copyWith(
        externalProducts: [],
        externalLoading: false,
        clearError: true,
      ),
    );
  }
}
