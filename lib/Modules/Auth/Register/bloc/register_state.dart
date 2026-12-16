import 'package:equatable/equatable.dart';

enum RegisterStatus { initial, loading, buttonLoading, success, failure }

enum RegisterNavigation { none, dashboard, verifyEmail }

class RegisterState extends Equatable {
  final RegisterStatus status;
  final RegisterNavigation navigation;
  final String selectedState;
  final String selectedStateCode;
  final String? errorMessage;

  const RegisterState({
    this.status = RegisterStatus.initial,
    this.navigation = RegisterNavigation.none,
    this.selectedState = 'Maharashtra',
    this.selectedStateCode = '27',
    this.errorMessage,
  });

  bool get isLoading => status == RegisterStatus.loading;
  bool get isButtonLoading => status == RegisterStatus.buttonLoading;

  RegisterState copyWith({
    RegisterStatus? status,
    RegisterNavigation? navigation,
    String? selectedState,
    String? selectedStateCode,
    String? errorMessage,
    bool clearNavigation = false,
    bool clearErrorMessage = false,
  }) {
    return RegisterState(
      status: status ?? this.status,
      navigation: clearNavigation ? RegisterNavigation.none : (navigation ?? this.navigation),
      selectedState: selectedState ?? this.selectedState,
      selectedStateCode: selectedStateCode ?? this.selectedStateCode,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, navigation, selectedState, selectedStateCode, errorMessage];
}
