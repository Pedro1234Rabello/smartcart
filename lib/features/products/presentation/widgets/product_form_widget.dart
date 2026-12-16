import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "product_form_components.dart";

class ProductFormWidget extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController brand;
  final TextEditingController barcode;
  final TextEditingController image;
  final TextEditingController ingredients;
  final TextEditingController calories;
  final TextEditingController proteins;
  final TextEditingController carbs;
  final TextEditingController fats;
  final TextEditingController price;

  final List<String> categories;
  final List<String> units;

  final String category;
  final String unit;
  final String purchaseDate;

  final bool isFavorite;
  final bool searching;
  final bool saving;
  final bool openingDate;
  final bool editing;

  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onUnitChanged;
  final ValueChanged<bool> onFavoriteChanged;

  final VoidCallback onScan;
  final VoidCallback onSelectDate;
  final VoidCallback onSave;

  const ProductFormWidget({
    super.key,
    required this.name,
    required this.brand,
    required this.barcode,
    required this.image,
    required this.ingredients,
    required this.calories,
    required this.proteins,
    required this.carbs,
    required this.fats,
    required this.price,
    required this.categories,
    required this.units,
    required this.category,
    required this.unit,
    required this.purchaseDate,
    required this.isFavorite,
    required this.searching,
    required this.saving,
    required this.openingDate,
    required this.editing,
    required this.onCategoryChanged,
    required this.onUnitChanged,
    required this.onFavoriteChanged,
    required this.onScan,
    required this.onSelectDate,
    required this.onSave,
  });

  Widget _categoryAndUnit() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            children: [
              ProductFormComponents.dropdown(
                label: "Categoria",
                value: category,
                items: categories,
                icon: Icons.category_outlined,
                onChanged: onCategoryChanged,
              ),
              const SizedBox(height: 14),
              ProductFormComponents.dropdown(
                label: "Unidade",
                value: unit,
                items: units,
                icon: Icons.straighten,
                onChanged: onUnitChanged,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ProductFormComponents.dropdown(
                label: "Categoria",
                value: category,
                items: categories,
                icon: Icons.category_outlined,
                onChanged: onCategoryChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ProductFormComponents.dropdown(
                label: "Unidade",
                value: unit,
                items: units,
                icon: Icons.straighten,
                onChanged: onUnitChanged,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _nutritionFields() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 400;

        final fields = [
          ProductFormComponents.textField(
            label: "Calorias (kcal)",
            controller: calories,
            icon: Icons.local_fire_department_outlined,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
          ),
          ProductFormComponents.textField(
            label: "Proteínas (g)",
            controller: proteins,
            icon: Icons.fitness_center,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
          ),
          ProductFormComponents.textField(
            label: "Carboidratos (g)",
            controller: carbs,
            icon: Icons.grain,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
          ),
          ProductFormComponents.textField(
            label: "Gorduras (g)",
            controller: fats,
            icon: Icons.opacity,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
          ),
        ];

        if (!twoColumns) {
          return Column(
            children: [
              for (final field in fields) ...[
                field,
                const SizedBox(height: 14),
              ],
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: fields[0]),
                const SizedBox(width: 12),
                Expanded(child: fields[1]),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: fields[2]),
                const SizedBox(width: 12),
                Expanded(child: fields[3]),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const numeric = TextInputType.numberWithOptions(decimal: true);

    return Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              ProductFormComponents.section(
                title: "Dados do produto",
                icon: Icons.inventory_2_outlined,
                subtitle: "Identifique e organize seu produto.",
                children: [
                  ProductFormComponents.textField(
                    label: "Nome do produto",
                    controller: name,
                    icon: Icons.shopping_bag_outlined,
                    hint: "Ex.: Leite integral",
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Informe o nome do produto.";
                      }

                      return null;
                    },
                  ),
                  ProductFormComponents.textField(
                    label: "Marca (opcional)",
                    controller: brand,
                    icon: Icons.sell_outlined,
                    hint: "Nome da marca",
                  ),
                  _categoryAndUnit(),
                ],
              ),

              const SizedBox(height: 16),

              ProductFormComponents.barcodeField(
                controller: barcode,
                searching: searching,
                onScan: onScan,
              ),

              const SizedBox(height: 16),

              ProductFormComponents.section(
                title: "Informações da compra",
                icon: Icons.receipt_long_outlined,
                subtitle: "Registre o último preço e a data da compra.",
                children: [
                  ProductFormComponents.textField(
                    label: "Preço pago (R\$)",
                    controller: price,
                    icon: Icons.attach_money,
                    hint: "Ex.: 12,90",
                    keyboard: numeric,
                  ),
                  ProductFormComponents.dateTile(
                    purchaseDate: purchaseDate,
                    openingDate: openingDate,
                    onSelectDate: onSelectDate,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              ProductFormComponents.section(
                title: "Informações adicionais",
                icon: Icons.info_outline,
                subtitle: "Adicione detalhes para identificar o produto.",
                children: [
                  ProductFormComponents.textField(
                    label: "URL da imagem (opcional)",
                    controller: image,
                    icon: Icons.image_outlined,
                    hint: "https://...",
                    keyboard: TextInputType.url,
                  ),
                  ProductFormComponents.textField(
                    label: "Ingredientes (opcional)",
                    controller: ingredients,
                    icon: Icons.list_alt,
                    hint: "Informe os ingredientes...",
                    maxLines: 4,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              ProductFormComponents.section(
                title: "Informações nutricionais",
                icon: Icons.monitor_heart_outlined,
                subtitle: "Valores nutricionais por 100 g ou 100 ml.",
                children: [_nutritionFields()],
              ),

              const SizedBox(height: 16),

              ProductFormComponents.favoriteTile(
                isFavorite: isFavorite,
                onChanged: onFavoriteChanged,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(
                color: AppColors.textSecondary.withValues(alpha: 0.12),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SafeArea(
            top: false,
            child: ProductFormComponents.saveButton(
              saving: saving,
              searching: searching,
              editing: editing,
              onSave: onSave,
            ),
          ),
        ),
      ],
    );
  }
}
