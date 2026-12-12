import "package:flutter/material.dart";

import "../../domain/entities/product.dart";
import "product_details_page.dart";
import "product_form_page.dart";
import "barcode_scanner_page.dart";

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
    "Alimentos",
    "Bebidas",
    "Higiene",
    "Limpeza",
    "Hortifruti",
    "Laticínios",
    "Carnes",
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Abre o formulário de cadastro ou edição.
  Future<void> _openForm({Product? product}) async {
    if (widget.onSave == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormPage(
          product: product,
          onSave: widget.onSave,
          onScanBarcode: () async {
            final barcode = await Navigator.push<String>(
              context,
              MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
            );

            return barcode;
          },
        ),
      ),
    );
  }

  // Abre os detalhes do produto.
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
          onToggleFavorite: () {
            _toggleFavorite(product);
          },
          onDelete: () {
            _deleteProduct(product);
          },
        ),
      ),
    );
  }

  // Favoritar ou desfavoritar.
  Future<void> _toggleFavorite(Product product) async {
    if (widget.onToggleFavorite == null) return;

    try {
      await widget.onToggleFavorite!(product);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erro ao atualizar favorito: $e")));
    }
  }

  // Excluir produto.
  Future<void> _deleteProduct(Product product) async {
    if (widget.onDelete == null) return;

    try {
      await widget.onDelete!(product.id);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Erro ao excluir produto: $e")));
    }
  }

  // Campo de pesquisa.
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: "Buscar produto...",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();

                    setState(() {
                      _searchQuery = "";
                    });
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  // Categorias.
  Widget _buildCategories() {
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: const Text("Todas"),
              selected: _selectedCategory == null,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = null;
                });
              },
            ),
          ),
          ..._categories.map((category) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(category),
                selected: _selectedCategory == category,
                onSelected: (_) {
                  setState(() {
                    _selectedCategory = _selectedCategory == category
                        ? null
                        : category;
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  // Conteúdo principal.
  Widget _buildContent(List<Product> products) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(widget.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    }

    if (products.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            leading: _buildProductImage(product),
            title: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.category),
                Text("Unidade: ${product.defaultUnit}"),
                if (product.brand != null && product.brand!.isNotEmpty)
                  Text("Marca: ${product.brand}"),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                product.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: product.isFavorite ? Colors.red : null,
              ),
              onPressed: widget.onToggleFavorite == null
                  ? null
                  : () => _toggleFavorite(product),
            ),
            onTap: () => _openDetails(product),
          ),
        );
      },
    );
  }

  // Imagem do produto.
  Widget _buildProductImage(Product product) {
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          product.imageUrl!,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return _imagePlaceholder();
          },
        ),
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.shopping_bag_outlined, size: 28),
    );
  }

  // Estado vazio.
  Widget _buildEmptyState() {
    final hasFilters =
        _searchQuery.isNotEmpty || _selectedCategory != null || _favoritesOnly;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilters ? Icons.search_off : Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              hasFilters
                  ? "Nenhum produto encontrado"
                  : "Nenhum produto cadastrado",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? "Tente alterar os filtros ou a pesquisa."
                  : "Adicione produtos para organizar suas compras.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Produtos"),
        actions: [
          IconButton(
            tooltip: _favoritesOnly ? "Mostrar todos" : "Mostrar favoritos",
            icon: Icon(_favoritesOnly ? Icons.favorite : Icons.favorite_border),
            onPressed: () {
              setState(() {
                _favoritesOnly = !_favoritesOnly;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchField(),
          _buildCategories(),
          Expanded(child: _buildContent(_filteredProducts)),
        ],
      ),
      floatingActionButton: widget.onSave == null
          ? null
          : FloatingActionButton(
              heroTag: "products_fab",
              onPressed: () => _openForm(),
              child: const Icon(Icons.add),
            ),
    );
  }
}
