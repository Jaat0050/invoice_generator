import 'package:equatable/equatable.dart';
import '../data/model/item_model.dart';

enum ItemStatus { initial, loading, buttonLoading, success, failure }

class ItemState extends Equatable {
  final ItemStatus status;
  final List<ItemModel> items;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final bool itemSaved;

  const ItemState({
    this.status = ItemStatus.initial,
    this.items = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.itemSaved = false,
  });

  bool get isLoading => status == ItemStatus.loading;
  bool get isButtonLoading => status == ItemStatus.buttonLoading;

  ItemState copyWith({
    ItemStatus? status,
    List<ItemModel>? items,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    bool? itemSaved,
    bool clearMessages = false,
  }) {
    return ItemState(
      status: status ?? this.status,
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages ? null : (successMessage ?? this.successMessage),
      itemSaved: clearMessages ? false : (itemSaved ?? this.itemSaved),
    );
  }

  @override
  List<Object?> get props => [status, items, searchQuery, errorMessage, successMessage, itemSaved];
}
