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
import "../widgets/shopping_list_details_widgets.dart";
import "checkout_page.dart";
import "shopping_list_dialogs.dart";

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

  // =====================================================
  // ADICIONAR OU EDITAR PRODUTO
  // =====================================================

  Future<void> _showItemDialog(
    BuildContext context, {
    required String listId,
    ShoppingItem? item,
  }) async {
    final result = await showDialog<ShoppingItem>(
      context: context,
      builder: (dialogContext) {
        return ShoppingItemDialog(
          item: item,
          units: units,
          categories: categories,
        );
      },
    );

    if (!mounted || result == null) return;

    final bloc = context.read<ShoppingBloc>();

    if (item == null) {
      bloc.add(ShoppingItemAdded(listId: listId, item: result));
    } else {
      bloc.add(ShoppingItemUpdated(listId: listId, item: result));
    }
  }

  // =====================================================
  // EDITAR SUPERMERCADO
  // =====================================================

  Future<void> _showSupermarketDialog(
    BuildContext context,
    ShoppingList list,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SupermarketDialog(initialValue: list.supermarket);
      },
    );

    if (!mounted || result == null) return;

    context.read<ShoppingBloc>().add(
      ShoppingListUpdated(list.copyWith(supermarket: result)),
    );
  }

  // =====================================================
  // EXCLUIR PRODUTO
  // =====================================================

  Future<void> _confirmDelete(
    BuildContext context,
    String listId,
    ShoppingItem item,
  ) async {
    final confirmed = await showDeleteItemConfirmation(context, item.name);

    if (confirmed && mounted) {
      context.read<ShoppingBloc>().add(
        ShoppingItemDeleted(listId: listId, itemId: item.id),
      );
    }
  }

  // =====================================================
  // MARCAR PRODUTO COMO COMPRADO
  // =====================================================

  void _togglePurchased(
    BuildContext context,
    ShoppingList list,
    ShoppingItem item,
  ) {
    context.read<ShoppingBloc>().add(
      ShoppingItemPurchasedToggled(listId: list.id, itemId: item.id),
    );
  }

  // =====================================================
  // CONSTRUIR PRODUTO
  // =====================================================

  Widget _buildItem(
    BuildContext context,
    ShoppingList list,
    ShoppingItem item,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ShoppingItemTile(
        item: item,
        onToggle: () => _togglePurchased(context, list, item),
        onEdit: () => _showItemDialog(context, listId: list.id, item: item),
        onDelete: () => _confirmDelete(context, list.id, item),
      ),
    );
  }

  // =====================================================
  // AGRUPAR PRODUTOS
  // =====================================================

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
            ShoppingCategoryHeader(
              category: category,
              itemCount: categoryItems.length,
            ),
            ...categoryItems.map((item) => _buildItem(context, list, item)),
          ],
        );
      }).toList(),
    );
  }

  // =====================================================
  // FINALIZAR COMPRA
  // =====================================================

  Future<void> _openCheckout(BuildContext context, ShoppingList list) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CheckoutPage(shoppingList: list)),
    );

    if (result == true && mounted) {
      context.read<ShoppingBloc>().add(const ShoppingStarted());

      Navigator.pop(context);
    }
  }

  // =====================================================
  // CONSTRUIR TELA
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingBloc, ShoppingState>(
      builder: (context, state) {
        // CARREGAMENTO

        if (state is ShoppingLoading || state is ShoppingInitial) {
          return const ShoppingListLoading();
        }

        // ERRO DE CARREGAMENTO

        if (state is! ShoppingLoaded) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(backgroundColor: AppColors.background),
            body: const Center(
              child: Text(
                "Não foi possível carregar a lista.",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        // LOCALIZAR LISTA

        ShoppingList? shoppingList;

        for (final list in state.lists) {
          if (list.id == widget.listId) {
            shoppingList = list;
            break;
          }
        }

        // LISTA NÃO ENCONTRADA

        if (shoppingList == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(backgroundColor: AppColors.background),
            body: const Center(
              child: Text(
                "Esta lista não foi encontrada.",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        final list = shoppingList;

        // SEPARAR PRODUTOS

        final pendingItems = list.items
            .where((item) => !item.isPurchased)
            .toList();

        final purchasedItems = list.items
            .where((item) => item.isPurchased)
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,

          // APP BAR
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: const Text(
              "Minha lista",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            actions: [
              IconButton(
                tooltip: "Editar supermercado",
                onPressed: () {
                  _showSupermarketDialog(context, list);
                },
                icon: const Icon(
                  Icons.store_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),

          // BOTÃO ADICIONAR PRODUTO
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              _showItemDialog(context, listId: list.id);
            },
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 3,
            icon: const Icon(Icons.add),
            label: const Text(
              "Adicionar produto",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // BOTÃO FINALIZAR COMPRA
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: purchasedItems.isEmpty
                      ? null
                      : () => _openCheckout(context, list),
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  label: const Text(
                    "Finalizar compra",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.25,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // CONTEÚDO DA TELA
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              // CABEÇALHO

              ShoppingListHeader(
                list: list,
                onEditSupermarket: () {
                  _showSupermarketDialog(context, list);
                },
              ),

              const SizedBox(height: 18),

              // TOTAIS
              ShoppingTotals(shoppingList: list),

              const SizedBox(height: 26),

              // TÍTULO DOS PRODUTOS
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Produtos",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${list.items.length} itens",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // AGRUPAMENTO POR CATEGORIA
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.sort,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    "Agrupar por categoria",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    "Organizar produtos por tipo",
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  value: _groupByCategory,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) {
                    setState(() {
                      _groupByCategory = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 18),

              // PRODUTOS
              if (list.items.isEmpty)
                const ShoppingListEmptyState()
              else ...[
                // PENDENTES

                if (pendingItems.isNotEmpty) ...[
                  ShoppingSectionTitle(
                    title: "Pendentes",
                    count: pendingItems.length,
                    icon: Icons.shopping_cart_outlined,
                  ),

                  _buildProducts(context, list, pendingItems),
                ],

                // COMPRADOS
                if (purchasedItems.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  ShoppingSectionTitle(
                    title: "Comprados",
                    count: purchasedItems.length,
                    icon: Icons.check_circle_outline,
                    color: AppColors.primary,
                  ),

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
