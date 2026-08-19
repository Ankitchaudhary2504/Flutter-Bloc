/// Build-time development shortcuts.
///
/// These are deliberate, temporary conveniences for working on the template
/// before a real backend exists. Each one is a plain `const bool` so the flag
/// itself is visible in code (and tree-shaken away when false) instead of
/// living as a block of commented-out code that rots.
///
/// **Flip these to `false` before shipping anything real.** They are also
/// documented in CLAUDE.md § A.8 — keep the two in sync.
abstract final class AppFlags {
  /// When true, tapping "Login" skips form validation and the
  /// [AuthRepository.login] API call entirely and drops straight into the
  /// dashboard with an in-memory fake session (nothing is persisted, so a
  /// restart returns you to the login screen).
  ///
  /// The real login path is fully implemented in [LoginBloc] and is the
  /// `else` branch of this flag — set this to `false` and it runs, no
  /// uncommenting required.
  ///
  /// The login screen also pre-fills its fields while this is true, so the
  /// live validators still pass.
  static const bool devBypassLogin = true;
}
