import 'package:equatable/equatable.dart';

enum OnboardingStatus { initial, loading, buttonLoading, success, failure }

enum OnboardingNavigation { none, dashboard }

class OnboardingState extends Equatable {
  final OnboardingStatus status;
  final OnboardingNavigation navigation;
  final int currentStep;
  final String stateCode;
  final String stateName;
  final String? logoUrl;
  final String? signatureUrl;
  final String? errorMessage;

  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.navigation = OnboardingNavigation.none,
    this.currentStep = 0,
    this.stateCode = '27',
    this.stateName = 'Maharashtra',
    this.logoUrl,
    this.signatureUrl,
    this.errorMessage,
  });

  bool get isButtonLoading => status == OnboardingStatus.buttonLoading;

  OnboardingState copyWith({
    OnboardingStatus? status,
    OnboardingNavigation? navigation,
    int? currentStep,
    String? stateCode,
    String? stateName,
    String? logoUrl,
    bool clearLogo = false,
    String? signatureUrl,
    bool clearSignature = false,
    String? errorMessage,
    bool clearNavigation = false,
    bool clearErrorMessage = false,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      navigation: clearNavigation ? OnboardingNavigation.none : (navigation ?? this.navigation),
      currentStep: currentStep ?? this.currentStep,
      stateCode: stateCode ?? this.stateCode,
      stateName: stateName ?? this.stateName,
      logoUrl: clearLogo ? null : (logoUrl ?? this.logoUrl),
      signatureUrl: clearSignature ? null : (signatureUrl ?? this.signatureUrl),
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        navigation,
        currentStep,
        stateCode,
        stateName,
        logoUrl,
        signatureUrl,
        errorMessage,
      ];
}
