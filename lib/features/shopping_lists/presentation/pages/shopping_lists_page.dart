import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../../../../app/theme/app_colors.dart";
import "../../data/repositories/shopping_repository_impl.dart";
import "../../domain/entities/shopping_list.dart";
import "../bloc/shopping_bloc.dart";
import "../bloc/shopping_event.dart";
import "../bloc/shopping_state.dart";
import "shopping_list_details_page.dart";

class ShoppingListsPage extends StatelessWidget {
  const ShoppingListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ShoppingBloc(repository: ShoppingRepositoryImpl())
            ..add(const ShoppingStarted()),
      child: const _ShoppingListsView(),
    );
  }
}

class _ShoppingListsView extends StatelessWidget {
  const _ShoppingListsView();

  String _money(double value) {
    return "R\$ ${value.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  Future<void> _showListDialog(
    BuildContext context, {
    ShoppingList? list,
  }) async {
    final nameController = TextEditingController(text: list?.name ?? "");

    final supermarketController = TextEditingController(
      text: list?.supermarket ?? "",
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(list == null ? "Nova lista" : "Editar lista"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: "Nome da lista",
                  hintText: "Ex.: Compras do mês",
                  prefixIcon: Icon(Icons.shopping_cart_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: supermarketController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: "Supermercado",
                  hintText: "Opcional",
                  prefixIcon: Icon(Icons.store_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, true);
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );

    if (result == true && context.mounted) {
      final bloc = context.read<ShoppingBloc>();

      if (list == null) {
        bloc.add(
          ShoppingListCreated(
            ShoppingList(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              name: nameController.text.trim(),
              supermarket: supermarketController.text.trim(),
              createdAt: DateTime.now(),
            ),
          ),
        );
      } else {
        bloc.add(
          ShoppingListUpdated(
            list.copyWith(
              name: nameController.text.trim(),
              supermarket: supermarketController.text.trim(),
            ),
          ),
        );
      }
    }

    nameController.dispose();
    supermarketController.dispose();
  }

  Future<void> _deleteList(BuildContext context, ShoppingList list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Excluir lista?"),
        content: Text('Tem certeza de que deseja excluir "${list.name}"?'),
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
      context.read<ShoppingBloc>().add(ShoppingListDeleted(list.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Minhas listas",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showListDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Nova lista"),
      ),
      body: BlocConsumer<ShoppingBloc, ShoppingState>(
        listener: (context, state) {
          if (state is ShoppingLoaded && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }

          if (state is ShoppingFailure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is ShoppingInitial || state is ShoppingLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state is ShoppingFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Não foi possível carregar suas listas.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        context.read<ShoppingBloc>().add(
                          const ShoppingStarted(),
                        );
                      },
                      child: const Text("Tentar novamente"),
                    ),
                  ],
                ),
              ),
            );
          }

          final lists = (state as ShoppingLoaded).lists;

          if (lists.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        size: 48,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Nenhuma lista criada",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Crie sua primeira lista para organizar suas compras.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => _showListDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text("Criar primeira lista"),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: [
              const Text(
                "Organize suas compras",
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              Text(
                "${lists.length} ${lists.length == 1 ? "lista aberta" : "listas abertas"}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...lists.map((list) {
                final totalItems = list.items.length;
                final purchased = list.purchasedItemsCount;

                final itemsWithoutPrice = list.items
                    .where((item) => item.unitPrice == null)
                    .length;

                final progress = totalItems == 0
                    ? 0.0
                    : list.progress.clamp(0.0, 1.0);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<ShoppingBloc>(),
                            child: ShoppingListDetailsPage(listId: list.id),
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.shopping_basket_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  list.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == "edit") {
                                    _showListDialog(context, list: list);
                                  } else if (value == "delete") {
                                    _deleteList(context, list);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: "edit",
                                    child: Text("Editar"),
                                  ),
                                  PopupMenuItem(
                                    value: "delete",
                                    child: Text("Excluir"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (list.supermarket.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.store_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  list.supermarket,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "$totalItems produtos",
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                _money(list.estimatedTotal),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (itemsWithoutPrice > 0) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  size: 15,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    "$itemsWithoutPrice produtos sem preço. "
                                    "Total estimado parcial.",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: AppColors.primaryLight,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "$purchased de $totalItems comprados",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                "${(progress * 100).round()}%",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
