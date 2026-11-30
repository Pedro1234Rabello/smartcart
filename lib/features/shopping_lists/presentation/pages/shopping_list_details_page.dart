import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../../../../app/theme/app_colors.dart";
import "../../shopping_item.dart";
import "../../domain/entities/shopping_list.dart";
import "../bloc/shopping_bloc.dart";
import "../bloc/shopping_event.dart";
import "../bloc/shopping_state.dart";
import "../widgets/shopping_item_tile.dart";
import "../widgets/shopping_totals.dart";

class ShoppingListDetailsPage extends StatelessWidget {
  final String listId;

  const ShoppingListDetailsPage({super.key, required this.listId});

  Future<void> _showItemDialog(
    BuildContext context, {
    required String listId,
    ShoppingItem? item,
  }) async {
    final nameController = TextEditingController(text: item?.name ?? "");
    final quantityController = TextEditingController(
      text: (item?.quantity ?? 1).toString(),
    );
    final priceController = TextEditingController(
      text: (item?.unitPrice ?? 0).toStringAsFixed(2),
    );

    String selectedUnit = item?.unit ?? "un";
    String selectedCategory = item?.category ?? "Outros";

    const units = ["un", "kg", "g", "L", "ml", "pacote", "caixa"];
    const categories = [
      "Outros",
      "Alimentos",
      "Bebidas",
      "Higiene",
      "Limpeza",
      "Hortifruti",
      "Laticínios",
      "Carnes",
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                item == null ? "Adicionar produto" : "Editar produto",
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: "Nome do produto",
                        hintText: "Ex.: Leite",
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: quantityController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: "Quantidade",
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedUnit,
                            decoration: const InputDecoration(
                              labelText: "Unidade",
                            ),
                            items: units.map((unit) {
                              return DropdownMenuItem(
                                value: unit,
                                child: Text(unit),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedUnit = value;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Preço por unidade (R\$)",
                        hintText: "0,00",
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: "Categoria"),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text("Cancelar"),
                ),
                FilledButton(
                  onPressed: () {
                    final quantity = double.tryParse(
                      quantityController.text.trim().replaceAll(",", "."),
                    );

                    final price = double.tryParse(
                      priceController.text.trim().replaceAll(",", "."),
                    );

                    if (nameController.text.trim().isEmpty ||
                        quantity == null ||
                        quantity <= 0 ||
                        price == null ||
                        price < 0) {
                      return;
                    }

                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text("Salvar"),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && context.mounted) {
      final quantity = double.parse(
        quantityController.text.trim().replaceAll(",", "."),
      );

      final price = double.parse(
        priceController.text.trim().replaceAll(",", "."),
      );

      final newItem = ShoppingItem(
        id: item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: nameController.text.trim(),
        quantity: quantity,
        unit: selectedUnit,
        unitPrice: price,
        category: selectedCategory,
        isPurchased: item?.isPurchased ?? false,
      );

      if (item == null) {
        context.read<ShoppingBloc>().add(
          ShoppingItemAdded(listId: listId, item: newItem),
        );
      } else {
        context.read<ShoppingBloc>().add(
          ShoppingItemUpdated(listId: listId, item: newItem),
        );
      }
    }

    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String listId,
    ShoppingItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Excluir produto?"),
        content: Text('Deseja remover "${item.name}" da lista?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Excluir"),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ShoppingBloc>().add(
        ShoppingItemDeleted(listId: listId, itemId: item.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingBloc, ShoppingState>(
      builder: (context, state) {
        if (state is ShoppingLoading || state is ShoppingInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is! ShoppingLoaded) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text("Não foi possível carregar a lista."),
            ),
          );
        }

        ShoppingList? shoppingList;

        for (final list in state.lists) {
          if (list.id == listId) {
            shoppingList = list;
            break;
          }
        }

        if (shoppingList == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text("Esta lista não foi encontrada.")),
          );
        }

        final list = shoppingList;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            title: Text(
              list.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showItemDialog(context, listId: list.id),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text("Adicionar produto"),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            children: [
              if (list.supermarket.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.store_outlined,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      list.supermarket,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
              ShoppingTotals(shoppingList: list),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Produtos",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    "${list.items.length} itens",
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (list.items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.shopping_basket_outlined,
                        size: 42,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Sua lista está vazia",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Adicione produtos para começar suas compras.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              else ...[
                ...list.items
                    .where((item) => !item.isPurchased)
                    .map(
                      (item) => ShoppingItemTile(
                        item: item,
                        onToggle: () {
                          context.read<ShoppingBloc>().add(
                            ShoppingItemPurchasedToggled(
                              listId: list.id,
                              itemId: item.id,
                            ),
                          );
                        },
                        onEdit: () => _showItemDialog(
                          context,
                          listId: list.id,
                          item: item,
                        ),
                        onDelete: () => _confirmDelete(context, list.id, item),
                      ),
                    ),
                if (list.purchasedItemsCount > 0) ...[
                  const SizedBox(height: 18),
                  const Text(
                    "Comprados",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...list.items
                      .where((item) => item.isPurchased)
                      .map(
                        (item) => ShoppingItemTile(
                          item: item,
                          onToggle: () {
                            context.read<ShoppingBloc>().add(
                              ShoppingItemPurchasedToggled(
                                listId: list.id,
                                itemId: item.id,
                              ),
                            );
                          },
                          onEdit: () => _showItemDialog(
                            context,
                            listId: list.id,
                            item: item,
                          ),
                          onDelete: () =>
                              _confirmDelete(context, list.id, item),
                        ),
                      ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
