import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../shopping_item.dart";

// =====================================================
// ESTILO DOS CAMPOS
// =====================================================

InputDecoration _dialogInputDecoration({
  required String label,
  String? hint,
  IconData? icon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon != null ? Icon(icon) : null,
    filled: true,
    fillColor: AppColors.background,
    labelStyle: const TextStyle(color: AppColors.textSecondary),
    hintStyle: const TextStyle(color: AppColors.textSecondary),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );
}

// =====================================================
// TÍTULO DOS DIÁLOGOS
// =====================================================

Widget _dialogTitle(String title, IconData icon) {
  return Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    ],
  );
}

// =====================================================
// EXCLUIR PRODUTO
// =====================================================

Future<bool> showDeleteItemConfirmation(
  BuildContext context,
  String itemName,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: _dialogTitle("Excluir produto", Icons.delete_outline),
        content: Text(
          "Deseja realmente excluir \"$itemName\"?",
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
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
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Excluir"),
          ),
        ],
      );
    },
  );

  return result ?? false;
}

// =====================================================
// EDITAR SUPERMERCADO
// =====================================================

class SupermarketDialog extends StatefulWidget {
  final String initialValue;

  const SupermarketDialog({super.key, required this.initialValue});

  @override
  State<SupermarketDialog> createState() => _SupermarketDialogState();
}

class _SupermarketDialogState extends State<SupermarketDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: _dialogTitle("Supermercado", Icons.store_outlined),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: _dialogInputDecoration(
          label: "Nome do supermercado",
          hint: "Ex.: Supermercado Central",
          icon: Icons.store,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "Cancelar",
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text("Salvar"),
        ),
      ],
    );
  }
}

// =====================================================
// ADICIONAR OU EDITAR PRODUTO
// =====================================================

class ShoppingItemDialog extends StatefulWidget {
  final ShoppingItem? item;
  final List<String> units;
  final List<String> categories;

  const ShoppingItemDialog({
    super.key,
    required this.item,
    required this.units,
    required this.categories,
  });

  @override
  State<ShoppingItemDialog> createState() => _ShoppingItemDialogState();
}

class _ShoppingItemDialogState extends State<ShoppingItemDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;

  late String _selectedUnit;
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    _nameController = TextEditingController(text: item?.name ?? "");

    _quantityController = TextEditingController(
      text: item?.quantity.toString() ?? "1",
    );

    _priceController = TextEditingController(
      text: item?.unitPrice?.toString() ?? "",
    );

    _selectedUnit = widget.units.contains(item?.unit)
        ? item!.unit
        : widget.units.first;

    _selectedCategory = widget.categories.contains(item?.category)
        ? item!.category
        : widget.categories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  double? _parseNumber(String value) {
    return double.tryParse(value.trim().replaceAll(",", "."));
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Informe o nome do produto.";
    }

    return null;
  }

  String? _validateQuantity(String? value) {
    final quantity = _parseNumber(value ?? "");

    if (quantity == null || quantity <= 0) {
      return "Informe uma quantidade válida.";
    }
    if (["un", "pacote", "caixa"].contains(_selectedUnit) &&
        quantity != quantity.truncateToDouble()) {
      return "Use uma quantidade inteira para esta unidade.";
    }

    return null;
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final price = _parseNumber(value);

    if (price == null || price < 0) {
      return "Informe um preço válido.";
    }

    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final oldItem = widget.item;

    final result = ShoppingItem(
      id: oldItem?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      productId: oldItem?.productId,
      brand: oldItem?.brand,
      imageUrl: oldItem?.imageUrl,
      name: _nameController.text.trim(),
      quantity: _parseNumber(_quantityController.text)!,
      unit: _selectedUnit,
      unitPrice: _priceController.text.trim().isEmpty
          ? null
          : _parseNumber(_priceController.text)!,
      category: _selectedCategory,
      isPurchased: oldItem?.isPurchased ?? false,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.item != null;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: _dialogTitle(
        isEditing ? "Editar produto" : "Novo produto",
        Icons.shopping_basket_outlined,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // NOME

              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: _dialogInputDecoration(
                  label: "Nome do produto",
                  hint: "Ex.: Arroz",
                  icon: Icons.shopping_bag_outlined,
                ),
                validator: _validateName,
              ),

              const SizedBox(height: 14),

              // QUANTIDADE
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _dialogInputDecoration(
                  label: "Quantidade",
                  hint: "Ex.: 2",
                  icon: Icons.numbers,
                ),
                validator: _validateQuantity,
              ),

              const SizedBox(height: 14),

              // UNIDADE
              DropdownButtonFormField<String>(
                value: _selectedUnit,
                decoration: _dialogInputDecoration(
                  label: "Unidade",
                  icon: Icons.straighten,
                ),
                items: widget.units.map((unit) {
                  return DropdownMenuItem<String>(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedUnit = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 14),

              // PREÇO UNITÁRIO
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _dialogInputDecoration(
                  label: "Preço unitário",
                  hint: "Ex.: 5,99",
                  icon: Icons.attach_money,
                ),
                validator: _validatePrice,
              ),

              const SizedBox(height: 14),

              // CATEGORIA
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: _dialogInputDecoration(
                  label: "Categoria",
                  icon: Icons.category_outlined,
                ),
                items: widget.categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "Cancelar",
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(isEditing ? "Salvar alterações" : "Adicionar"),
        ),
      ],
    );
  }
}
