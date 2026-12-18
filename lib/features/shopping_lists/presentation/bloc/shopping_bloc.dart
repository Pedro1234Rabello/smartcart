import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../../domain/entities/shopping_list.dart";
import "../../data/repositories/shopping_repository.dart";
import "shopping_event.dart";
import "shopping_state.dart";

class ShoppingBloc extends Bloc<ShoppingEvent, ShoppingState> {
  final ShoppingRepository repository;

  StreamSubscription<List<ShoppingList>>? _subscription;

  ShoppingBloc({required this.repository}) : super(const ShoppingInitial()) {
    on<ShoppingStarted>(_onStarted);
    on<ShoppingListCreated>(_onListCreated);
    on<ShoppingListUpdated>(_onListUpdated);
    on<ShoppingListDeleted>(_onListDeleted);
    on<ShoppingItemAdded>(_onItemAdded);
    on<ShoppingItemUpdated>(_onItemUpdated);
    on<ShoppingItemDeleted>(_onItemDeleted);
    on<ShoppingItemPurchasedToggled>(_onItemPurchasedToggled);

    on<_ShoppingDataReceived>(_onDataReceived);
    on<_ShoppingStreamFailed>(_onStreamFailed);
  }

  Future<void> _onStarted(
    ShoppingStarted event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("INICIANDO OBSERVAÇÃO DAS LISTAS");

    emit(const ShoppingLoading());

    await _subscription?.cancel();

    try {
      _subscription = repository.watchLists().listen(
        (lists) {
          if (!isClosed) {
            debugPrint("LISTAS RECEBIDAS: ${lists.length}");
            add(_ShoppingDataReceived(lists));
          }
        },
        onError: (error) {
          if (!isClosed) {
            debugPrint("ERRO NO STREAM: $error");
            add(_ShoppingStreamFailed(error.toString()));
          }
        },
      );
    } catch (error, stackTrace) {
      debugPrint("ERRO AO INICIAR STREAM: $error");
      debugPrint("$stackTrace");

      emit(ShoppingFailure(error.toString()));
    }
  }

  Future<void> _onListCreated(
    ShoppingListCreated event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("1 - INICIANDO CRIAÇÃO DA LISTA");
    debugPrint("NOME: ${event.shoppingList.name}");

    try {
      await repository.createList(event.shoppingList);

      debugPrint("2 - LISTA SALVA NO FIRESTORE");
    } catch (error, stackTrace) {
      debugPrint("ERRO AO CRIAR LISTA: $error");
      debugPrint("$stackTrace");

      rethrow;
    }
  }

  Future<void> _onListUpdated(
    ShoppingListUpdated event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("ATUALIZANDO LISTA");

    await _execute(() => repository.updateList(event.shoppingList), emit);
  }

  Future<void> _onListDeleted(
    ShoppingListDeleted event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("EXCLUINDO LISTA");

    await _execute(() => repository.deleteList(event.listId), emit);
  }

  Future<void> _onItemAdded(
    ShoppingItemAdded event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("BLOC: ADICIONANDO PRODUTO");

    await _execute(() => repository.addItem(event.listId, event.item), emit);
  }

  Future<void> _onItemUpdated(
    ShoppingItemUpdated event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("========== INÍCIO DA EDIÇÃO ==========");
    debugPrint("LISTA: ${event.listId}");
    debugPrint("PRODUTO: ${event.item.name}");
    debugPrint("ID DO PRODUTO: ${event.item.id}");

    await _execute(() async {
      debugPrint("1 - CHAMANDO REPOSITÓRIO");

      await repository.updateItem(event.listId, event.item);

      debugPrint("2 - REPOSITÓRIO FINALIZOU A EDIÇÃO");
    }, emit);

    debugPrint("========== FIM DA EDIÇÃO ==========");
  }

  Future<void> _onItemDeleted(
    ShoppingItemDeleted event,
    Emitter<ShoppingState> emit,
  ) async {
    debugPrint("BLOC: EXCLUINDO PRODUTO");

    await _execute(
      () => repository.deleteItem(event.listId, event.itemId),
      emit,
    );
  }

  Future<void> _onItemPurchasedToggled(
    ShoppingItemPurchasedToggled event,
    Emitter<ShoppingState> emit,
  ) async {
    await _execute(
      () => repository.toggleItemPurchased(event.listId, event.itemId),
      emit,
    );
  }

  void _onDataReceived(
    _ShoppingDataReceived event,
    Emitter<ShoppingState> emit,
  ) {
    debugPrint("ATUALIZANDO ESTADO COM ${event.lists.length} LISTAS");

    emit(ShoppingLoaded(lists: event.lists));
  }

  void _onStreamFailed(
    _ShoppingStreamFailed event,
    Emitter<ShoppingState> emit,
  ) {
    emit(ShoppingFailure(event.message));
  }

  Future<void> _execute(
    Future<void> Function() action,
    Emitter<ShoppingState> emit,
  ) async {
    try {
      await action();
    } catch (error, stackTrace) {
      debugPrint("ERRO NA OPERAÇÃO: $error");
      debugPrint("$stackTrace");

      final currentState = state;

      if (currentState is ShoppingLoaded) {
        emit(
          ShoppingLoaded(
            lists: currentState.lists,
            errorMessage: error.toString(),
          ),
        );
      } else {
        emit(ShoppingFailure(error.toString()));
      }
    }
  }

  @override
  Future<void> close() async {
    debugPrint("ENCERRANDO SHOPPING BLOC");

    await _subscription?.cancel();

    return super.close();
  }
}

class _ShoppingDataReceived extends ShoppingEvent {
  final List<ShoppingList> lists;

  const _ShoppingDataReceived(this.lists);

  @override
  List<Object?> get props => [lists];
}

class _ShoppingStreamFailed extends ShoppingEvent {
  final String message;

  const _ShoppingStreamFailed(this.message);

  @override
  List<Object?> get props => [message];
}
