import 'package:equatable/equatable.dart';

abstract class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

class SelectRegisterStateEvent extends RegisterEvent {
  final String stateName;

  const SelectRegisterStateEvent(this.stateName);

  @override
  List<Object?> get props => [stateName];
}

class SubmitRegisterEvent extends RegisterEvent {
  final String name;
  final String businessName;
  final String email;
  final String phone;
  final String password;

  const SubmitRegisterEvent({
    required this.name,
    required this.businessName,
    required this.email,
    required this.phone,
    required this.password,
  });

  @override
  List<Object?> get props => [name, businessName, email, phone, password];
}

class ClearRegisterNavigationEvent extends RegisterEvent {
  const ClearRegisterNavigationEvent();
}
