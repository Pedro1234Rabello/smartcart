import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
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

  String _nutritionLabel(String key) {
    const labels = {
      "calories": "Calorias",
      "proteins": "Proteínas",
      "carbohydrates": "Carboidratos",
      "fat": "Gorduras",
    };

    return labels[key] ?? key;
  }

  String _nutritionValue(String key, dynamic value) {
    final suffix = switch (key) {
      "calories" => " kcal",
      "proteins" || "carbohydrates" || "fat" => " g",
      _ => "",
    };

    return "$value$suffix";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Detalhes do produto",
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          if (onToggleFavorite != null)
            IconButton(
              tooltip: product.isFavorite
                  ? "Remover dos favoritos"
                  : "Adicionar aos favoritos",
              onPressed: onToggleFavorite,
              icon: Icon(
                product.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: product.isFavorite
                    ? AppColors.error
                    : AppColors.textSecondary,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _productHeader(),

          const SizedBox(height: 22),

          _sectionTitle("Informações do produto", Icons.inventory_2_outlined),

          _informationCard([
            _infoTile("Categoria", product.category),
            _infoTile("Unidade padrão", product.defaultUnit),
            _infoTile("Marca", product.brand ?? "Não informada"),
            _infoTile("Código de barras", product.barcode ?? "Não informado"),
          ]),

          const SizedBox(height: 22),

          _sectionTitle("Última compra", Icons.receipt_long_outlined),

          _priceCard(),

          const SizedBox(height: 22),

          _sectionTitle("Ingredientes", Icons.list_alt_rounded),

          _contentCard(
            product.ingredients?.trim().isNotEmpty == true
                ? product.ingredients!
                : "Ingredientes não disponíveis.",
          ),

          const SizedBox(height: 22),

          _sectionTitle(
            "Informações nutricionais",
            Icons.monitor_heart_outlined,
          ),

          _nutritionCard(),

          const SizedBox(height: 24),

          if (onEdit != null)
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text("Editar produto"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          if (onDelete != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text("Excluir produto"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _productHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 155,
                height: 155,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: _productImage(),
              ),

              if (product.isFavorite)
                Positioned(
                  top: 5,
                  right: 5,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            product.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkBackground,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            product.brand?.trim().isNotEmpty == true
                ? product.brand!
                : "Marca não informada",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _tag(Icons.category_outlined, product.category),
              _tag(Icons.straighten, product.defaultUnit),
            ],
          ),
        ],
      ),
    );
  }

  Widget _productImage() {
    final imageUrl = product.imageUrl?.trim() ?? "";

    if (imageUrl.isEmpty) {
      return _imagePlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.network(
        imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          );
        },
        errorBuilder: (_, __, ___) {
          return _imagePlaceholder();
        },
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.shopping_basket_outlined,
        size: 65,
        color: AppColors.primary,
      ),
    );
  }

  Widget _tag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _informationCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: _cardDecoration(),
      child: Column(children: children),
    );
  }

  Widget _infoTile(String title, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: highlight ? AppColors.primary : AppColors.darkBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Último preço registrado",
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            _money(product.lastPaidPrice),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: AppColors.textSecondary.withValues(alpha: 0.12)),
          _infoTile("Unidade", product.lastPaidUnit ?? "Não informada"),
          _infoTile("Data da compra", _date(product.lastPaidAt)),
        ],
      ),
    );
  }

  Widget _contentCard(String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Text(
        content,
        style: const TextStyle(
          fontSize: 13,
          height: 1.7,
          color: AppColors.darkBackground,
        ),
      ),
    );
  }

  Widget _nutritionCard() {
    final nutrition = product.nutritionInfo;

    if (nutrition == null || nutrition.isEmpty) {
      return _contentCard("Informações nutricionais não disponíveis.");
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: _cardDecoration(),
      child: Column(
        children: nutrition.entries.map((entry) {
          return _infoTile(
            _nutritionLabel(entry.key),
            _nutritionValue(entry.key, entry.value),
          );
        }).toList(),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.025),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Excluir produto",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkBackground,
            ),
          ),
          content: Text(
            'Deseja realmente excluir "${product.name}"?',
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                "Cancelar",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                "Excluir",
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && context.mounted) {
      onDelete?.call();
      Navigator.pop(context);
    }
  }
}
