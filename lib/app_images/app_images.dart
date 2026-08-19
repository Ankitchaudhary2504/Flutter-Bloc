/// Central registry of asset image paths.
///
/// Drop your images into `assets/images/` (already declared in pubspec.yaml)
/// and add a constant here instead of stringly-typed paths at call sites.
///
/// Example:
/// ```dart
/// static const String logo = '$_base/logo.png';
/// ```
class AppImages {
  AppImages._();

  // ignore: unused_field
  static const String _base = 'assets/images';

  // TODO: add your image asset constants here, e.g.:
  // static const String logo = '$_base/logo.png';
}
