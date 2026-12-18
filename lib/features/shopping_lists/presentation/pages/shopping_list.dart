import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";

// =====================================================
// RESULTADO DO DIÁLOGO
// =====================================================

class ShoppingListDialogResult {
  final String name;
  final String supermarket;

  const ShoppingListDialogResult({
    required this.name,
    required this.supermarket,
  });
}

// =====================================================
// CRIAR OU EDITAR LISTA
// =====================================================

Future<ShoppingListDialogResult?> showShoppingListDialog(
  BuildContext context, {
  String initialName = "",
  String initialSupermarket = "",
}) {
  return showDialog<ShoppingListDialogResult>(
    context: context,
    builder: (_) => ShoppingListDialog(
      initialName: initialName,
      initialSupermarket: initialSupermarket,
    ),
  );
}

class ShoppingListDialog extends StatefulWidget {
  final String initialName;
  final String initialSupermarket;

  const ShoppingListDialog({
    super.key,
    required this.initialName,
    required this.initialSupermarket,
  });

  @override
  State<ShoppingListDialog> createState() => _ShoppingListDialogState();
}

class _ShoppingListDialogState extends State<ShoppingListDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _supermarketController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.initialName);

    _supermarketController = TextEditingController(
      text: widget.initialSupermarket,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _supermarketController.dispose();

    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.background,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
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

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      ShoppingListDialogResult(
        name: _nameController.text.trim(),
        supermarket: _supermarketController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialName.isNotEmpty;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isEditing ? "Editar lista" : "Nova lista",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // NOME DA LISTA

              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  label: "Nome da lista",
                  hint: "Ex.: Compras do mês",
                  icon: Icons.list_alt,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Informe o nome da lista.";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              // SUPERMERCADO
              TextFormField(
                controller: _supermarketController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  label: "Supermercado",
                  hint: "Ex.: Supermercado Central",
                  icon: Icons.store_outlined,
                ),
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
          child: Text(isEditing ? "Salvar alterações" : "Criar lista"),
        ),
      ],
    );
  }
}

// =====================================================
// EXCLUIR LISTA
// =====================================================

Future<bool> showDeleteShoppingListDialog(
  BuildContext context,
  String listName,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                "Excluir lista",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          "Deseja realmente excluir a lista \"$listName\"?",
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
