import "package:flutter/material.dart";

import "../../domain/entities/product.dart";
import "product_details_page.dart";
import "product_form_page.dart";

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

  String _selectedCategory = "Todas";
  bool _onlyFavorites = false;

  final List<String> _categories = [
    "Todas",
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
    final search = _searchController.text.toLowerCase().trim();

    return widget.products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(search) ||
          (product.barcode?.contains(search) ?? false) ||
          (product.brand?.toLowerCase().contains(search) ?? false);

      final matchesCategory =
          _selectedCategory == "Todas" || product.category == _selectedCategory;

      final matchesFavorite = !_onlyFavorites || product.isFavorite;

      return matchesSearch && matchesCategory && matchesFavorite;
    }).toList()..sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _money(double? value) {
    if (value == null) return "Não informado";
    return "R\$ ${value.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  Future<void> _openForm({Product? product}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductFormPage(product: product, onSave: widget.onSave),
      ),
    );
  }

  Future<void> _openDetails(Product product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          onEdit: () => _openForm(product: product),
          onToggleFavorite: widget.onToggleFavorite == null
              ? null
              : () => widget.onToggleFavorite!(product),
          onDelete: widget.onDelete == null
              ? null
              : () => widget.onDelete!(product.id),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Excluir produto"),
        content: Text('Deseja excluir "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Excluir"),
          ),
        ],
      ),
    );

    if (confirm == true && widget.onDelete != null) {
      await widget.onDelete!(product.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Produtos"),
        actions: [
          IconButton(
            tooltip: "Mostrar favoritos",
            onPressed: () {
              setState(() => _onlyFavorites = !_onlyFavorites);
            },
            icon: Icon(
              _onlyFavorites ? Icons.favorite : Icons.favorite_border,
              color: _onlyFavorites ? Colors.red : null,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text("Novo produto"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Buscar por nome, marca ou código de barras",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = category == _selectedCategory;

                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildContent(theme)),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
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

    final products = _filteredProducts;

    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            const Text(
              "Nenhum produto encontrado",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Text("Experimente alterar sua pesquisa ou filtros."),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 54,
                height: 54,
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.shopping_bag_outlined),
                      )
                    : const Icon(Icons.shopping_bag_outlined, size: 30),
              ),
            ),
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${product.category} • ${product.defaultUnit}"),
                if (product.brand != null && product.brand!.isNotEmpty)
                  Text(product.brand!),
                Text(
                  "Último preço: ${_money(product.lastPaidPrice)}",
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == "details") {
                  _openDetails(product);
                } else if (value == "edit") {
                  _openForm(product: product);
                } else if (value == "delete") {
                  _confirmDelete(product);
                } else if (value == "favorite" &&
                    widget.onToggleFavorite != null) {
                  widget.onToggleFavorite!(product);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: "details",
                  child: Text("Ver detalhes"),
                ),
                const PopupMenuItem(value: "edit", child: Text("Editar")),
                PopupMenuItem(
                  value: "favorite",
                  child: Text(
                    product.isFavorite
                        ? "Remover dos favoritos"
                        : "Adicionar aos favoritos",
                  ),
                ),
                const PopupMenuItem(value: "delete", child: Text("Excluir")),
              ],
            ),
            onTap: () => _openDetails(product),
          ),
        );
      },
    );
  }
}
