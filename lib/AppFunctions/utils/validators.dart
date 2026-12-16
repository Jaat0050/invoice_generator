import 'package:validator_regex/validator_regex.dart';

class Validators {
  Validators._();

  static String? required(String? value, [String message = 'This field is required']) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!Validator.email(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      return 'Please enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? gstin(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final gstinRegex = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$');
    if (!gstinRegex.hasMatch(value.trim().toUpperCase())) {
      return 'Invalid GSTIN format (e.g. 27ABCDE1234F1Z5)';
    }
    return null;
  }

  static String? pan(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    if (!panRegex.hasMatch(value.trim().toUpperCase())) {
      return 'Invalid PAN format (e.g. ABCDE1234F)';
    }
    return null;
  }

  static String? positiveNumber(String? value, [String message = 'Please enter a valid number']) {
    if (value == null || value.trim().isEmpty) return null;
    final numVal = double.tryParse(value.trim());
    if (numVal == null || numVal <= 0) {
      return message;
    }
    return null;
  }
}
