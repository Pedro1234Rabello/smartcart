import "dart:async";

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
    emit(const ShoppingLoading());

    await _subscription?.cancel();

    try {
      _subscription = repository.watchLists().listen(
        (lists) {
          if (!isClosed) {
            add(_ShoppingDataReceived(lists));
          }
        },
        onError: (error) {
          if (!isClosed) {
            add(_ShoppingStreamFailed(error.toString()));
          }
        },
      );
    } catch (error) {
      emit(ShoppingFailure(error.toString()));
    }
  }

  void _onDataReceived(
    _ShoppingDataReceived event,
    Emitter<ShoppingState> emit,
  ) {
    emit(ShoppingLoaded(lists: event.lists));
  }

  void _onStreamFailed(
    _ShoppingStreamFailed event,
    Emitter<ShoppingState> emit,
  ) {
    emit(ShoppingFailure(event.message));
  }

  Future<void> _onListCreated(
    ShoppingListCreated event,
    Emitter<ShoppingState> emit,
  ) async {
    await _execute(() => repository.createList(event.shoppingList), emit);
  }

  Future<void> _onListUpdated(
    ShoppingListUpdated event,
    Emitter<ShoppingState> emit,
  ) async {
    await _execute(() => repository.updateList(event.shoppingList), emit);
  }

  Future<void> _onListDeleted(
    ShoppingListDeleted event,
    Emitter<ShoppingState> emit,
  ) async {
    await _execute(() => repository.deleteList(event.listId), emit);
  }

  Future<void> _onItemAdded(
    ShoppingItemAdded event,
    Emitter<ShoppingState> emit,
  ) async {
    await _execute(() => repository.addItem(event.listId, event.item), emit);
  }

  Future<void> _onItemUpdated(
    ShoppingItemUpdated event,
    Emitter<ShoppingState> emit,
  ) async {
    await _execute(() => repository.updateItem(event.listId, event.item), emit);
  }

  Future<void> _onItemDeleted(
    ShoppingItemDeleted event,
    Emitter<ShoppingState> emit,
  ) async {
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

  Future<void> _execute(
    Future<void> Function() action,
    Emitter<ShoppingState> emit,
  ) async {
    try {
      await action();
    } catch (error) {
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
