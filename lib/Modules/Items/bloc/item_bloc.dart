import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/model/item_model.dart';
import '../data/repo/item_repository.dart';
import 'item_event.dart';
import 'item_state.dart';

class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final ItemRepository repository;

  ItemBloc({required this.repository}) : super(const ItemState()) {
    on<InitializeItemsEvent>(_onLoad);
    on<SearchItemsEvent>(_onSearch);
    on<AddItemEvent>(_onAdd);
    on<ClearItemFeedbackEvent>((e, emit) => emit(state.copyWith(clearMessages: true)));
  }

  Future<void> _onLoad(InitializeItemsEvent event, Emitter<ItemState> emit) async {
    emit(state.copyWith(status: ItemStatus.loading, clearMessages: true));
    try {
      final items = await repository.getItems(searchQuery: state.searchQuery);
      emit(state.copyWith(status: ItemStatus.success, items: items));
    } catch (e) {
      emit(state.copyWith(status: ItemStatus.failure, errorMessage: 'Error loading items: $e'));
    }
  }

  Future<void> _onSearch(SearchItemsEvent event, Emitter<ItemState> emit) async {
    emit(state.copyWith(status: ItemStatus.loading, searchQuery: event.query, clearMessages: true));
    try {
      final items = await repository.getItems(searchQuery: event.query);
      emit(state.copyWith(status: ItemStatus.success, items: items));
    } catch (e) {
      emit(state.copyWith(status: ItemStatus.failure, errorMessage: 'Error loading items: $e'));
    }
  }

  Future<void> _onAdd(AddItemEvent event, Emitter<ItemState> emit) async {
    emit(state.copyWith(status: ItemStatus.buttonLoading, clearMessages: true));
    try {
      await repository.addItem(
        ItemModel(
          id: 0,
          businessId: 1,
          name: event.name.trim(),
          hsnSac: event.hsnSac.trim().isEmpty ? null : event.hsnSac.trim(),
          rate: event.rate,
          unit: event.unit,
          taxRate: event.taxRate,
          itemType: event.itemType,
        ),
      );
      final items = await repository.getItems(searchQuery: state.searchQuery);
      emit(state.copyWith(
        status: ItemStatus.success,
        items: items,
        successMessage: 'Item added to catalog!',
        itemSaved: true,
      ));
    } catch (e) {
      emit(state.copyWith(status: ItemStatus.failure, errorMessage: 'Failed to add item: $e'));
    }
  }
}
