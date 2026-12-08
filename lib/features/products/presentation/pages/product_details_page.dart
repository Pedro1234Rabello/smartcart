import "package:flutter/material.dart";

import "../../domain/entities/product.dart";

class ProductDetailsPage extends StatelessWidget {
  final Product product;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onDelete;

  const ProductDetailsPage({
    super.key,
    required this.product,
    this.onEdit,
    this.onToggleFavorite,
    this.onDelete,
  });

  String _money(double? value) {
    if (value == null) return "Não informado";
    return "R\$ ${value.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  String _date(DateTime? date) {
    if (date == null) return "Não informado";

    return "${date.day.toString().padLeft(2, "0")}/"
        "${date.month.toString().padLeft(2, "0")}/"
        "${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalhes do produto"),
        actions: [
          if (onToggleFavorite != null)
            IconButton(
              onPressed: onToggleFavorite,
              icon: Icon(
                product.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: product.isFavorite ? Colors.red : null,
              ),
            ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 180,
                height: 180,
                color: theme.colorScheme.surfaceContainerHighest,
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.shopping_bag_outlined, size: 70),
                      )
                    : const Icon(Icons.shopping_bag_outlined, size: 70),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            product.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.brand ?? "Marca não informada",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _sectionTitle(context, "Informações do produto"),
          _infoTile("Categoria", product.category),
          _infoTile("Unidade padrão", product.defaultUnit),
          _infoTile("Marca", product.brand ?? "Não informada"),
          _infoTile("Código de barras", product.barcode ?? "Não informado"),
          const SizedBox(height: 16),
          _sectionTitle(context, "Último preço pago"),
          _infoTile("Preço", _money(product.lastPaidPrice)),
          _infoTile("Unidade", product.lastPaidUnit ?? "Não informada"),
          _infoTile("Data", _date(product.lastPaidAt)),
          const SizedBox(height: 16),
          _sectionTitle(context, "Ingredientes"),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                product.ingredients?.isNotEmpty == true
                    ? product.ingredients!
                    : "Ingredientes não disponíveis.",
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle(context, "Informações nutricionais"),
          _nutritionCard(context),
          const SizedBox(height: 24),
          if (onDelete != null)
            OutlinedButton.icon(
              onPressed: () async {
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

                if (confirm == true && context.mounted) {
                  onDelete!();
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text("Excluir produto"),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _nutritionCard(BuildContext context) {
    final nutrition = product.nutritionInfo;

    if (nutrition == null || nutrition.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text("Informações nutricionais não disponíveis."),
        ),
      );
    }

    return Card(
      child: Column(
        children: nutrition.entries.map((entry) {
          return ListTile(
            dense: true,
            title: Text(entry.key),
            trailing: Text(entry.value.toString()),
          );
        }).toList(),
      ),
    );
  }
}
