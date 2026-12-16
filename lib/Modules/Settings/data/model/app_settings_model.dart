import 'package:equatable/equatable.dart';

class AppSettingsState extends Equatable {
  final String defaultTerms;
  final String defaultNotes;
  final int defaultDueDays;
  final bool autoRoundOff;
  final bool useIndianNumbering;

  const AppSettingsState({
    this.defaultTerms =
        '1. Payment is due within 15 days of invoice date.\n2. Interest @ 18% p.a. will be charged on delayed payments.\n3. Goods once sold will not be taken back.',
    this.defaultNotes = 'Thank you for your business! Please contact us for any billing inquiries.',
    this.defaultDueDays = 15,
    this.autoRoundOff = true,
    this.useIndianNumbering = true,
  });

  factory AppSettingsState.fromJson(Map<String, dynamic> json) {
    return AppSettingsState(
      defaultTerms: (json['default_terms'] as String?) ?? const AppSettingsState().defaultTerms,
      defaultNotes: (json['default_notes'] as String?) ?? const AppSettingsState().defaultNotes,
      defaultDueDays: (json['default_due_days'] as num?)?.toInt() ?? 15,
      autoRoundOff: (json['auto_round_off'] as bool?) ?? true,
      useIndianNumbering: (json['use_indian_numbering'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'default_terms': defaultTerms,
      'default_notes': defaultNotes,
      'default_due_days': defaultDueDays,
      'auto_round_off': autoRoundOff,
      'use_indian_numbering': useIndianNumbering,
    };
  }

  AppSettingsState copyWith({
    String? defaultTerms,
    String? defaultNotes,
    int? defaultDueDays,
    bool? autoRoundOff,
    bool? useIndianNumbering,
  }) {
    return AppSettingsState(
      defaultTerms: defaultTerms ?? this.defaultTerms,
      defaultNotes: defaultNotes ?? this.defaultNotes,
      defaultDueDays: defaultDueDays ?? this.defaultDueDays,
      autoRoundOff: autoRoundOff ?? this.autoRoundOff,
      useIndianNumbering: useIndianNumbering ?? this.useIndianNumbering,
    );
  }

  @override
  List<Object?> get props => [defaultTerms, defaultNotes, defaultDueDays, autoRoundOff, useIndianNumbering];
}
