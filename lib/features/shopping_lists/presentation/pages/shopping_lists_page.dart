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
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: supermarketController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: "Supermercado",
                  hintText: "Opcional",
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

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            itemCount: lists.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final list = lists[index];

              return Card(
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
                          Row(
                            children: [
                              const Icon(
                                Icons.store_outlined,
                                size: 15,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 5),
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
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${list.items.length} produtos",
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              _money(list.estimatedTotal),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: list.progress,
                            minHeight: 7,
                            backgroundColor: AppColors.primaryLight,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${list.purchasedItemsCount} de ${list.items.length} comprados",
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
