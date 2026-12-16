import 'package:equatable/equatable.dart';

abstract class ItemEvent extends Equatable {
  const ItemEvent();

  @override
  List<Object?> get props => [];
}

class InitializeItemsEvent extends ItemEvent {
  const InitializeItemsEvent();
}

class SearchItemsEvent extends ItemEvent {
  final String query;

  const SearchItemsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class AddItemEvent extends ItemEvent {
  final String name;
  final String hsnSac;
  final double rate;
  final String unit;
  final double taxRate;
  final String itemType;

  const AddItemEvent({
    required this.name,
    required this.hsnSac,
    required this.rate,
    required this.unit,
    required this.taxRate,
    this.itemType = 'product',
  });

  @override
  List<Object?> get props => [name, hsnSac, rate, unit, taxRate, itemType];
}

class ClearItemFeedbackEvent extends ItemEvent {
  const ClearItemFeedbackEvent();
}
