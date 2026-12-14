import 'validators.dart';

/// Each function returns null when the value is fine, or a message.

String? validateAuthEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Please enter your email';
  return validateEmail(value);
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Please enter a password';
  if (value.length < 6) return 'Password must be at least 6 characters';
  return null;
}

String? validateConfirmPassword(String? password, String? confirm) {
  if (confirm == null || confirm.isEmpty) return 'Please confirm your password';
  if (password != confirm) return 'Passwords do not match';
  return null;
}
