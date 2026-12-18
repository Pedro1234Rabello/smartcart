import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../../../../app/theme/app_colors.dart";
import "../../data/repositories/shopping_repository_impl.dart";
import "../../domain/entities/shopping_list.dart";
import "../bloc/shopping_bloc.dart";
import "../bloc/shopping_event.dart";
import "../bloc/shopping_state.dart";
import "../widgets/shopping_lists_widgets.dart";
import "shopping_list_details_page.dart";
import "shopping_list.dart";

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

  // =====================================================
  // CRIAR OU EDITAR LISTA
  // =====================================================

  Future<void> _showListDialog(
    BuildContext context, {
    ShoppingList? list,
  }) async {
    final result = await showShoppingListDialog(
      context,
      initialName: list?.name ?? "",
      initialSupermarket: list?.supermarket ?? "",
    );

    if (result == null || !context.mounted) return;

    final bloc = context.read<ShoppingBloc>();

    if (list == null) {
      bloc.add(
        ShoppingListCreated(
          ShoppingList(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: result.name,
            supermarket: result.supermarket,
            createdAt: DateTime.now(),
          ),
        ),
      );
    } else {
      bloc.add(
        ShoppingListUpdated(
          list.copyWith(name: result.name, supermarket: result.supermarket),
        ),
      );
    }
  }

  // =====================================================
  // EXCLUIR LISTA
  // =====================================================

  Future<void> _deleteList(BuildContext context, ShoppingList list) async {
    final confirmed = await showDeleteShoppingListDialog(context, list.name);

    if (confirmed == true && context.mounted) {
      context.read<ShoppingBloc>().add(ShoppingListDeleted(list.id));
    }
  }

  // =====================================================
  // ABRIR DETALHES
  // =====================================================

  void _openList(BuildContext context, ShoppingList list) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ShoppingBloc>(),
          child: ShoppingListDetailsPage(listId: list.id),
        ),
      ),
    );
  }

  // =====================================================
  // CONSTRUIR TELA
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // APP BAR
      appBar: AppBar(
        title: const Text(
          "Minhas listas",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),

      // BOTÃO NOVA LISTA
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showListDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add),
        label: const Text(
          "Nova lista",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      // CONTEÚDO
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
          // CARREGAMENTO

          if (state is ShoppingInitial || state is ShoppingLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          // ERRO

          if (state is ShoppingFailure) {
            return ShoppingListsErrorState(
              message: state.message,
              onRetry: () {
                context.read<ShoppingBloc>().add(const ShoppingStarted());
              },
            );
          }

          // LISTAS

          if (state is! ShoppingLoaded) {
            return const SizedBox.shrink();
          }

          final lists = state.lists;

          // ESTADO VAZIO

          if (lists.isEmpty) {
            return ShoppingListsEmptyState(
              onCreate: () => _showListDialog(context),
            );
          }

          // LISTAS CADASTRADAS

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            children: [
              ShoppingListsHeader(listCount: lists.length),

              const SizedBox(height: 22),

              ...lists.map(
                (list) => ShoppingListCard(
                  list: list,
                  formattedTotal: _money(list.estimatedTotal),
                  onTap: () => _openList(context, list),
                  onEdit: () => _showListDialog(context, list: list),
                  onDelete: () => _deleteList(context, list),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
