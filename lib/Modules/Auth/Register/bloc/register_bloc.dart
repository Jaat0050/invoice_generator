import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/register_repository.dart';
import 'register_event.dart';
import 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final RegisterRepository repository;

  static const Map<String, String> stateCodes = {
    'Jammu & Kashmir': '01',
    'Himachal Pradesh': '02',
    'Punjab': '03',
    'Chandigarh': '04',
    'Uttarakhand': '05',
    'Haryana': '06',
    'Delhi': '07',
    'Rajasthan': '08',
    'Uttar Pradesh': '09',
    'Bihar': '10',
    'West Bengal': '19',
    'Madhya Pradesh': '23',
    'Gujarat': '24',
    'Maharashtra': '27',
    'Karnataka': '29',
    'Kerala': '32',
    'Tamil Nadu': '33',
    'Telangana': '36',
    'Andhra Pradesh': '37',
  };

  RegisterBloc({required this.repository}) : super(const RegisterState()) {
    on<SelectRegisterStateEvent>(_onSelectState);
    on<SubmitRegisterEvent>(_onSubmit);
    on<ClearRegisterNavigationEvent>(_onClearNavigation);
  }

  void _onSelectState(SelectRegisterStateEvent event, Emitter<RegisterState> emit) {
    emit(
      state.copyWith(
        selectedState: event.stateName,
        selectedStateCode: stateCodes[event.stateName] ?? '27',
      ),
    );
  }

  Future<void> _onSubmit(SubmitRegisterEvent event, Emitter<RegisterState> emit) async {
    emit(state.copyWith(status: RegisterStatus.buttonLoading, clearErrorMessage: true, clearNavigation: true));
    try {
      final result = await repository.register(
        name: event.name.trim(),
        email: event.email.trim(),
        password: event.password,
        businessName: event.businessName.trim(),
        phone: event.phone.trim(),
        state: state.selectedState,
        stateCode: state.selectedStateCode,
      );
      emit(
        state.copyWith(
          status: RegisterStatus.success,
          navigation: result.hasActiveSession ? RegisterNavigation.dashboard : RegisterNavigation.verifyEmail,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: RegisterStatus.failure, errorMessage: 'Registration failed: $e'));
    }
  }

  void _onClearNavigation(ClearRegisterNavigationEvent event, Emitter<RegisterState> emit) {
    emit(state.copyWith(clearNavigation: true, clearErrorMessage: true));
  }
}
