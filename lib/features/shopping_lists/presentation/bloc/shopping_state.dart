import "package:equatable/equatable.dart";

import "../../domain/entities/shopping_list.dart";

abstract class ShoppingState extends Equatable {
  const ShoppingState();

  @override
  List<Object?> get props => [];
}

class ShoppingInitial extends ShoppingState {
  const ShoppingInitial();
}

class ShoppingLoading extends ShoppingState {
  const ShoppingLoading();
}

class ShoppingLoaded extends ShoppingState {
  final List<ShoppingList> lists;
  final String? errorMessage;

  const ShoppingLoaded({required this.lists, this.errorMessage});

  @override
  List<Object?> get props => [lists, errorMessage];
}

class ShoppingFailure extends ShoppingState {
  final String message;

  const ShoppingFailure(this.message);

  @override
  List<Object?> get props => [message];
}
