import 'dart:convert';

bool validDisplayName(String name) =>
    name.trim().isNotEmpty && name.trim().runes.length <= 120;

bool validAccountEmail(String email) =>
    RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(email.trim());

bool validNewPassword(String password) =>
    password.runes.length >= 12 &&
    utf8.encode(password).length <= 128 &&
    !RegExp(r'[\s\p{Cc}]', unicode: true).hasMatch(password) &&
    RegExp(r'\p{L}', unicode: true).hasMatch(password) &&
    RegExp(r'\p{Nd}', unicode: true).hasMatch(password);

/// Accept the text from a reset email without navigating to its URL.
String? passwordResetToken(String input) {
  final value = input.trim();
  if (value.isEmpty) return null;
  if (!value.contains('://')) return value;
  final uri = Uri.tryParse(value);
  if (uri == null ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      !uri.path.endsWith('/reset-password')) {
    return null;
  }
  final tokens = uri.queryParametersAll['token'];
  if (tokens == null || tokens.length != 1 || tokens.single.trim().isEmpty) {
    return null;
  }
  return tokens.single.trim();
}
