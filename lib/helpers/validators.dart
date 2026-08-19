/// Shared form validators.
///
/// These used to hang off `BaseController`; with blocs there is no shared
/// controller base for forms, so they live here as pure functions. Use them as
/// the `validator:` argument of any [AppTextField] — never write a one-off
/// regex inline in a screen.
abstract final class AppValidators {
  /// Returns an error string if [value] is null or blank, otherwise null.
  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  /// Basic email format check.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\.\-]+$').hasMatch(value.trim());
    return ok ? null : 'Enter a valid email address';
  }

  /// Minimum-length check, e.g. for passwords.
  static String? minLength(String? value, int length, String label) {
    if (value == null || value.length < length) {
      return '$label must be at least $length characters';
    }
    return null;
  }
}
