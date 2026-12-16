import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/onboarding_repository.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final OnboardingRepository repository;

  OnboardingBloc({required this.repository}) : super(const OnboardingState()) {
    on<NextOnboardingStepEvent>((e, emit) {
      if (state.currentStep < 2) {
        emit(state.copyWith(currentStep: state.currentStep + 1));
      }
    });
    on<PreviousOnboardingStepEvent>((e, emit) {
      if (state.currentStep > 0) {
        emit(state.copyWith(currentStep: state.currentStep - 1));
      }
    });
    on<UpdateOnboardingStateCodeEvent>((e, emit) {
      emit(state.copyWith(stateCode: e.stateCode, stateName: e.stateName));
    });
    on<UpdateOnboardingLogoEvent>((e, emit) {
      emit(state.copyWith(logoUrl: e.logoUrl, clearLogo: e.logoUrl == null));
    });
    on<UpdateOnboardingSignatureEvent>((e, emit) {
      emit(state.copyWith(signatureUrl: e.signatureUrl, clearSignature: e.signatureUrl == null));
    });
    on<CompleteOnboardingEvent>(_onComplete);
    on<ClearOnboardingNavigationEvent>((e, emit) {
      emit(state.copyWith(clearNavigation: true, clearErrorMessage: true));
    });
  }

  Future<void> _onComplete(CompleteOnboardingEvent event, Emitter<OnboardingState> emit) async {
    emit(state.copyWith(status: OnboardingStatus.buttonLoading, clearErrorMessage: true));
    try {
      final current = await repository.getCurrentBusiness();
      final updated = current.copyWith(
        name: event.businessName.trim().isEmpty ? current.name : event.businessName.trim(),
        gstin: event.gstin.trim().isEmpty ? null : event.gstin.trim().toUpperCase(),
        city: event.city.trim(),
        state: state.stateName,
        stateCode: state.stateCode,
        logoUrl: state.logoUrl,
        signatureUrl: state.signatureUrl,
        upiId: event.upiId.trim().isEmpty ? null : event.upiId.trim(),
        bankName: event.bankName.trim().isEmpty ? null : event.bankName.trim(),
        bankAccountNumber: event.accountNumber.trim().isEmpty ? null : event.accountNumber.trim(),
        bankIfsc: event.ifsc.trim().isEmpty ? null : event.ifsc.trim().toUpperCase(),
        invoicePrefix: event.prefix.trim().isEmpty ? 'INV-' : event.prefix.trim(),
        nextInvoiceNumber: int.tryParse(event.sequence.trim()) ?? 1001,
      );

      await repository.saveBusinessSetup(updated);
      emit(state.copyWith(status: OnboardingStatus.success, navigation: OnboardingNavigation.dashboard));
    } catch (e) {
      emit(state.copyWith(status: OnboardingStatus.failure, errorMessage: 'Failed to save setup: $e'));
    }
  }
}
