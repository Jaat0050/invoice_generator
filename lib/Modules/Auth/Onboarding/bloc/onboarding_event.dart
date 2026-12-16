import 'package:equatable/equatable.dart';

abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

class NextOnboardingStepEvent extends OnboardingEvent {
  const NextOnboardingStepEvent();
}

class PreviousOnboardingStepEvent extends OnboardingEvent {
  const PreviousOnboardingStepEvent();
}

class UpdateOnboardingStateCodeEvent extends OnboardingEvent {
  final String stateCode;
  final String stateName;

  const UpdateOnboardingStateCodeEvent({required this.stateCode, required this.stateName});

  @override
  List<Object?> get props => [stateCode, stateName];
}

class UpdateOnboardingLogoEvent extends OnboardingEvent {
  final String? logoUrl;
  const UpdateOnboardingLogoEvent(this.logoUrl);

  @override
  List<Object?> get props => [logoUrl];
}

class UpdateOnboardingSignatureEvent extends OnboardingEvent {
  final String? signatureUrl;
  const UpdateOnboardingSignatureEvent(this.signatureUrl);

  @override
  List<Object?> get props => [signatureUrl];
}

class CompleteOnboardingEvent extends OnboardingEvent {
  final String businessName;
  final String gstin;
  final String city;
  final String upiId;
  final String bankName;
  final String accountNumber;
  final String ifsc;
  final String prefix;
  final String sequence;

  const CompleteOnboardingEvent({
    required this.businessName,
    required this.gstin,
    required this.city,
    required this.upiId,
    required this.bankName,
    required this.accountNumber,
    required this.ifsc,
    required this.prefix,
    required this.sequence,
  });

  @override
  List<Object?> get props => [
        businessName,
        gstin,
        city,
        upiId,
        bankName,
        accountNumber,
        ifsc,
        prefix,
        sequence,
      ];
}

class ClearOnboardingNavigationEvent extends OnboardingEvent {
  const ClearOnboardingNavigationEvent();
}
