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
import "checkout_page.dart";

class ShoppingListDetailsPage extends StatefulWidget {
  final String listId;

  const ShoppingListDetailsPage({super.key, required this.listId});

  @override
  State<ShoppingListDetailsPage> createState() =>
      _ShoppingListDetailsPageState();
}

class _ShoppingListDetailsPageState extends State<ShoppingListDetailsPage> {
  bool _groupByCategory = true;

  static const units = ["un", "kg", "g", "L", "ml", "pacote", "caixa"];

  static const categories = [
    "Outros",
    "Alimentos",
    "Bebidas",
    "Higiene",
    "Limpeza",
    "Hortifruti",
    "Laticínios",
    "Carnes",
  ];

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
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: "Nome do produto",
                        hintText: "Ex.: Leite",
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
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
                    const SizedBox(height: 14),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Preço por unidade (R\$)",
                        hintText: "0,00",
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Categoria",
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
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

  Future<void> _showSupermarketDialog(
    BuildContext context,
    ShoppingList list,
  ) async {
    final controller = TextEditingController(text: list.supermarket);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supermercado"),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: "Nome do supermercado",
            hintText: "Ex.: Supermercado Central",
            prefixIcon: Icon(Icons.store_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Salvar"),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      context.read<ShoppingBloc>().add(
        ShoppingListUpdated(list.copyWith(supermarket: controller.text.trim())),
      );
    }

    controller.dispose();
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

  void _togglePurchased(
    BuildContext context,
    ShoppingList list,
    ShoppingItem item,
  ) {
    context.read<ShoppingBloc>().add(
      ShoppingItemPurchasedToggled(listId: list.id, itemId: item.id),
    );
  }

  Widget _buildItem(
    BuildContext context,
    ShoppingList list,
    ShoppingItem item,
  ) {
    return ShoppingItemTile(
      item: item,
      onToggle: () => _togglePurchased(context, list, item),
      onEdit: () => _showItemDialog(context, listId: list.id, item: item),
      onDelete: () => _confirmDelete(context, list.id, item),
    );
  }

  Widget _buildProducts(
    BuildContext context,
    ShoppingList list,
    List<ShoppingItem> items,
  ) {
    if (!_groupByCategory) {
      return Column(
        children: items.map((item) => _buildItem(context, list, item)).toList(),
      );
    }

    final grouped = <String, List<ShoppingItem>>{};

    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []);
      grouped[item.category]!.add(item);
    }

    final sortedCategories = grouped.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sortedCategories.map((category) {
        final categoryItems = grouped[category]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    size: 17,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "(${categoryItems.length})",
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            ...categoryItems.map((item) => _buildItem(context, list, item)),
          ],
        );
      }).toList(),
    );
  }

  Future<void> _openCheckout(BuildContext context, ShoppingList list) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CheckoutPage(shoppingList: list)),
    );

    if (result == true && context.mounted) {
      context.read<ShoppingBloc>().add(const ShoppingStarted());

      Navigator.pop(context);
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
          if (list.id == widget.listId) {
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

        final pendingItems = list.items
            .where((item) => !item.isPurchased)
            .toList();

        final purchasedItems = list.items
            .where((item) => item.isPurchased)
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            title: Text(
              list.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: "Editar supermercado",
                onPressed: () => _showSupermarketDialog(context, list),
                icon: const Icon(Icons.store_outlined),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showItemDialog(context, listId: list.id),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text("Adicionar produto"),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: purchasedItems.isEmpty
                      ? null
                      : () => _openCheckout(context, list),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text("Finalizar compra"),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.3,
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shopping_basket_outlined,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      list.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.store_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            list.supermarket.isEmpty
                                ? "Supermercado não informado"
                                : list.supermarket,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _showSupermarketDialog(context, list),
                          child: const Text("Editar"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${list.purchasedItemsCount} de ${list.items.length} produtos comprados",
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: list.progress.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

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

              const SizedBox(height: 12),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  "Agrupar por categoria",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                secondary: const Icon(Icons.sort, color: AppColors.primary),
                value: _groupByCategory,
                activeTrackColor: AppColors.primary,
                onChanged: (value) {
                  setState(() {
                    _groupByCategory = value;
                  });
                },
              ),

              const SizedBox(height: 12),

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
                if (pendingItems.isNotEmpty) ...[
                  Text(
                    "Pendentes (${pendingItems.length})",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildProducts(context, list, pendingItems),
                ],

                if (purchasedItems.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text(
                    "Comprados (${purchasedItems.length})",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildProducts(context, list, purchasedItems),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
