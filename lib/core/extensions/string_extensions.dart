extension StringValidation on String {
  /// Exactly 10 digit characters, no letters or symbols allowed.
  bool get isValidPhone => RegExp(r'^\d{10}$').hasMatch(trim());

  /// Standard email: local-part @ domain . tld (tld ≥ 2 chars).
  bool get isValidEmail => RegExp(
        r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
      ).hasMatch(trim());
}
