import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/login_repository.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginRepository repository;

  LoginBloc({required this.repository}) : super(const LoginState()) {
    on<SubmitLoginEvent>(_onSubmitLogin);
    on<ToggleLoginPasswordVisibilityEvent>(_onTogglePassword);
    on<ClearLoginNavigationEvent>(_onClearNavigation);
  }

  Future<void> _onSubmitLogin(SubmitLoginEvent event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: LoginStatus.buttonLoading, clearErrorMessage: true, clearNavigation: true));
    try {
      await repository.login(email: event.email.trim(), password: event.password);
      emit(state.copyWith(status: LoginStatus.success, navigation: LoginNavigation.dashboard));
    } catch (e) {
      String msg = e.toString();
      if (msg.contains('email_not_confirmed') || msg.contains('Email not confirmed')) {
        msg = 'Email not confirmed yet. Please verify your email.';
      } else if (msg.contains('Invalid login credentials')) {
        msg = 'Invalid email or password. Please check your credentials.';
      } else if (msg.startsWith('Exception: ')) {
        msg = msg.substring(11);
      } else if (msg.startsWith('AuthApiException: ')) {
        msg = msg.substring(18);
      }
      emit(state.copyWith(status: LoginStatus.failure, errorMessage: msg));
    }
  }

  void _onTogglePassword(ToggleLoginPasswordVisibilityEvent event, Emitter<LoginState> emit) {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void _onClearNavigation(ClearLoginNavigationEvent event, Emitter<LoginState> emit) {
    emit(state.copyWith(clearNavigation: true, clearErrorMessage: true));
  }
}
