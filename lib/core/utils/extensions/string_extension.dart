/// Convenience extensions on [String].
extension StringExtension on String {
  /// Capitalises the first character.
  String get capitalised =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Returns `true` when the string is a valid email address.
  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);

  /// Returns `true` when the string is a valid phone number (basic check).
  bool get isValidPhone =>
      RegExp(r'^\+?[\d\s\-]{7,15}$').hasMatch(this);
}
