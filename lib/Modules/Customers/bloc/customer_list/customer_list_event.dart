import 'package:equatable/equatable.dart';

abstract class CustomerListEvent extends Equatable {
  const CustomerListEvent();

  @override
  List<Object?> get props => [];
}

class InitializeCustomersEvent extends CustomerListEvent {
  const InitializeCustomersEvent();
}

class SearchCustomersEvent extends CustomerListEvent {
  final String query;

  const SearchCustomersEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class RefreshCustomersEvent extends CustomerListEvent {
  const RefreshCustomersEvent();
}
