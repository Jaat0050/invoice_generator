import 'package:equatable/equatable.dart';
import '../../data/model/customer_model.dart';

abstract class CustomerFormEvent extends Equatable {
  const CustomerFormEvent();

  @override
  List<Object?> get props => [];
}

class SaveCustomerEvent extends CustomerFormEvent {
  final CustomerModel customer;
  final bool isEdit;

  const SaveCustomerEvent({required this.customer, required this.isEdit});

  @override
  List<Object?> get props => [customer, isEdit];
}

class ClearCustomerFormFeedbackEvent extends CustomerFormEvent {
  const ClearCustomerFormFeedbackEvent();
}
