import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../../../../app/theme/app_colors.dart";
import "../../../products/data/datasources/products_firestore.dart";
import "../../../products/domain/entities/product.dart";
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
    "Hortifruti",
    "Mercearia",
    "Carnes e peixes",
    "Laticínios",
    "Padaria",
    "Bebidas",
    "Congelados",
    "Higiene pessoal",
    "Limpeza",
    "Outros",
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
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) throw Exception("Usuário não autenticado.");
        final existingProducts = await ProductsFirestore().getProducts(user.uid);
        if (!mounted) return;
        Product? existing;
        for (final product in existingProducts) {
          if (product.name.trim().toLowerCase() == result.name.trim().toLowerCase()) {
            existing = product;
            break;
          }
        }

        String productId;
        var productBrand = result.brand;
        var productImageUrl = result.imageUrl;
        if (existing != null) {
          productId = existing.id;
          productBrand = existing.brand;
          productImageUrl = existing.imageUrl;
        } else {
          final now = DateTime.now();
          final productReference = await FirebaseFirestore.instance
              .collection("users")
              .doc(user.uid)
              .collection("products")
              .add(Product(
                id: "",
                name: result.name,
                category: result.category,
                defaultUnit: result.unit,
                createdAt: now,
                updatedAt: now,
              ).toMap());
          productId = productReference.id;
        }

        bloc.add(ShoppingItemAdded(
          listId: listId,
          item: result.copyWith(
            productId: productId,
            brand: productBrand,
            imageUrl: productImageUrl,
          ),
        ));
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Não foi possível salvar o produto no catálogo.")),
        );
      }
    } else {
      bloc.add(ShoppingItemUpdated(listId: listId, item: result));
    }
  }

  Future<void> _addFromCatalog(BuildContext context, ShoppingList list) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Usuário não autenticado.");
      final products = await ProductsFirestore().getProducts(user.uid);
      if (!context.mounted) return;

      if (products.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Seu catálogo ainda não possui produtos.")),
        );
        return;
      }

      final selected = await showDialog<Product>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text("Adicionar do catálogo"),
          content: SizedBox(
            width: 420,
            height: 420,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: products.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final product = products[index];
                final priceAvailable = product.lastPaidPrice != null &&
                    product.lastPaidUnit == product.defaultUnit;
                return ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(product.name),
                  subtitle: Text(
                    "${product.category} • ${product.defaultUnit}"
                    "${priceAvailable ? " • Último preço: R\$ ${product.lastPaidPrice!.toStringAsFixed(2)}" : ""}",
                  ),
                  onTap: () => Navigator.pop(dialogContext, product),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancelar"),
            ),
          ],
        ),
      );

      if (selected == null || !mounted) return;
      if (list.items.any((item) => item.productId == selected.id)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Este produto já está na lista.")),
        );
        return;
      }

      final useLastPrice = selected.lastPaidPrice != null &&
          selected.lastPaidUnit == selected.defaultUnit;
      context.read<ShoppingBloc>().add(
        ShoppingItemAdded(
          listId: list.id,
          item: ShoppingItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            productId: selected.id,
            brand: selected.brand,
            imageUrl: selected.imageUrl,
            name: selected.name,
            quantity: 1,
            unit: selected.defaultUnit,
            unitPrice: useLastPrice ? selected.lastPaidPrice : null,
            category: selected.category,
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Não foi possível consultar o catálogo.")),
      );
    }
  }


  Future<void> _manageReminder(BuildContext context, ShoppingList list) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(list.reminderAt == null ? "Agendar lembrete" : "Alterar lembrete"),
              onTap: () => Navigator.pop(sheetContext, "schedule"),
            ),
            if (list.reminderAt != null)
              ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: const Text("Cancelar lembrete"),
                onTap: () => Navigator.pop(sheetContext, "cancel"),
              ),
          ],
        ),
      ),
    );

    if (action == "cancel" && mounted) {
      context.read<ShoppingBloc>().add(
        ShoppingListUpdated(list.copyWith(clearReminder: true)),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lembrete removido da lista.")),
      );
      return;
    }
    if (action != "schedule" || !mounted) return;

    final now = DateTime.now();
    final initial = list.reminderAt != null && list.reminderAt!.isAfter(now)
        ? list.reminderAt!
        : now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      helpText: "Data do lembrete",
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: "Horário do lembrete",
    );
    if (time == null || !mounted) return;

    final reminder = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!reminder.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escolha uma data e horário futuros.")),
      );
      return;
    }

    context.read<ShoppingBloc>().add(
      ShoppingListUpdated(list.copyWith(reminderAt: reminder)),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Lembrete salvo na sua conta.")),
    );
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
                tooltip: list.reminderAt == null ? "Agendar lembrete" : "Gerenciar lembrete",
                onPressed: () => _manageReminder(context, list),
                icon: Icon(
                  list.reminderAt == null
                      ? Icons.notifications_none_outlined
                      : Icons.notifications_active,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                tooltip: "Adicionar do catálogo",
                onPressed: () => _addFromCatalog(context, list),
                icon: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
              ),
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
