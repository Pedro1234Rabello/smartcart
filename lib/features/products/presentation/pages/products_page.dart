import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../domain/entities/product.dart";
import "product_details_page.dart";
import "product_form_page.dart";
import "barcode_scanner_page.dart";
import "products_page_components.dart";

class ProductsPage extends StatefulWidget {
  final List<Product> products;
  final bool isLoading;
  final String? errorMessage;

  final Future<void> Function(Product product)? onToggleFavorite;
  final Future<void> Function(String id)? onDelete;
  final Future<void> Function(Product product)? onSave;

  const ProductsPage({
    super.key,
    required this.products,
    this.isLoading = false,
    this.errorMessage,
    this.onToggleFavorite,
    this.onDelete,
    this.onSave,
  });

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = "";
  String? _selectedCategory;
  bool _favoritesOnly = false;

  final List<String> _categories = const [
    "Hortifruti",
    "Mercearia",
    "Carnes e peixes",
    "Laticínios",
    "Padaria",
    "Bebidas",
    "Congelados",
    "Higiene pessoal",
    "Limpeza",
    "Outros",
  ];

  List<Product> get _filteredProducts {
    final query = _searchQuery.toLowerCase().trim();

    final filtered = widget.products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
          (product.brand?.toLowerCase().contains(query) ?? false) ||
          (product.barcode?.contains(query) ?? false);

      final matchesCategory =
          _selectedCategory == null || product.category == _selectedCategory;

      final matchesFavorite = !_favoritesOnly || product.isFavorite;

      return matchesSearch && matchesCategory && matchesFavorite;
    }).toList();

    filtered.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );

    return filtered;
  }

  int get _favoriteCount =>
      widget.products.where((product) => product.isFavorite).length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Product? product}) async {
    if (widget.onSave == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormPage(
          product: product,
          onSave: widget.onSave,
          onScanBarcode: () async {
            return Navigator.push<String>(
              context,
              MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
            );
          },
        ),
      ),
    );
  }

  void _openDetails(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          onEdit: () {
            Navigator.pop(context);
            _openForm(product: product);
          },
          onToggleFavorite: () => _toggleFavorite(product),
          onDelete: () => _deleteProduct(product),
        ),
      ),
    );
  }

  Future<void> _toggleFavorite(Product product) async {
    if (widget.onToggleFavorite == null) return;

    try {
      await widget.onToggleFavorite!(product);
    } catch (e) {
      if (!mounted) return;
      _showMessage("Erro ao atualizar favorito: $e");
    }
  }

  Future<void> _deleteProduct(Product product) async {
    if (widget.onDelete == null) return;

    try {
      await widget.onDelete!(product.id);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage("Erro ao excluir produto: $e");
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkBackground,
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = "";
      _selectedCategory = null;
      _favoritesOnly = false;
    });
  }

  Widget _buildContent() {
    if (widget.isLoading) {
      return ProductsPageComponents.loadingState();
    }

    if (widget.errorMessage != null) {
      return ProductsPageComponents.errorState(widget.errorMessage!);
    }

    final products = _filteredProducts;

    if (products.isEmpty) {
      final hasFilters =
          _searchQuery.isNotEmpty ||
          _selectedCategory != null ||
          _favoritesOnly;

      return ProductsPageComponents.emptyState(
        hasFilters: hasFilters,
        canAdd: widget.onSave != null,
        onClearFilters: _clearFilters,
        onAdd: () => _openForm(),
      );
    }

    return Column(
      children: [
        ProductsPageComponents.sectionHeader(products.length),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 11),
            itemBuilder: (context, index) {
              final product = products[index];

              return ProductsPageComponents.productCard(
                product: product,
                onTap: () => _openDetails(product),
                onFavorite: widget.onToggleFavorite == null
                    ? null
                    : () => _toggleFavorite(product),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Produtos",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _favoritesOnly ? "Mostrar todos" : "Mostrar favoritos",
            onPressed: () {
              setState(() {
                _favoritesOnly = !_favoritesOnly;
              });
            },
            icon: Icon(
              _favoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: _favoritesOnly ? AppColors.error : AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          ProductsPageComponents.header(
            total: widget.products.length,
            favorites: _favoriteCount,
          ),
          ProductsPageComponents.searchField(
            controller: _searchController,
            query: _searchQuery,
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
            onClear: () {
              _searchController.clear();
              setState(() => _searchQuery = "");
            },
          ),
          const SizedBox(height: 15),
          ProductsPageComponents.categories(
            categories: _categories,
            selectedCategory: _selectedCategory,
            onSelected: (category) {
              setState(() => _selectedCategory = category);
            },
          ),
          Expanded(child: _buildContent()),
        ],
      ),
      floatingActionButton: widget.onSave == null
          ? null
          : FloatingActionButton.extended(
              heroTag: "products_fab",
              onPressed: () => _openForm(),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add),
              label: const Text(
                "Novo produto",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
    );
  }
}
