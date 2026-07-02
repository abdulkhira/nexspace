import 'package:flutter/material.dart';

/// Utility class for form validation
class ValidationUtils {
  ValidationUtils._();

  /// Validates Indian mobile number
  /// Returns null if valid, otherwise returns error message
  static String? validateMobileNumber(String? value, {BuildContext? context}) {
    if (value == null || value.isEmpty) {
      return 'Please enter mobile number';
    }

    // Remove any spaces, dashes, or country code prefixes
    String cleaned = value.replaceAll(RegExp(r'\s+'), '');
    cleaned = cleaned.replaceAll('-', '');
    cleaned = cleaned.replaceAll('+', '');

    // Check if starts with country code and remove it
    if (cleaned.startsWith('91') && cleaned.length > 10) {
      cleaned = cleaned.substring(2);
    }

    // Check if contains only digits
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'Mobile number must contain only digits';
    }

    // Check length - must be exactly 10 digits
    if (cleaned.length < 10) {
      return 'Mobile number must be 10 digits';
    }

    if (cleaned.length > 10) {
      return 'Mobile number must be exactly 10 digits';
    }

    // Check if starts with valid Indian mobile prefix (6-9)
    if (!RegExp(r'^[6-9]').hasMatch(cleaned)) {
      return 'Please enter a valid mobile number';
    }

    return null;
  }

  /// Validates if mobile number is in proper format for API
  /// Returns cleaned 10-digit number or null if invalid
  static String? getCleanMobileNumber(String? value) {
    if (value == null || value.isEmpty) return null;

    // Remove any spaces, dashes, or country code prefixes
    String cleaned = value.replaceAll(RegExp(r'\s+'), '');
    cleaned = cleaned.replaceAll('-', '');
    cleaned = cleaned.replaceAll('+', '');

    // Check if starts with country code and remove it
    if (cleaned.startsWith('91') && cleaned.length > 10) {
      cleaned = cleaned.substring(2);
    }

    // Must be exactly 10 digits and start with 6-9
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned)) {
      return null;
    }

    return cleaned;
  }

  /// Checks if mobile number format is valid (boolean check)
  static bool isValidMobileNumber(String? value) {
    return validateMobileNumber(value) == null;
  }

  /// Validates email format
  static bool isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// Validates password strength (min 6 characters, both letters and numbers)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain both letters and numbers';
    }
    return null;
  }
}
