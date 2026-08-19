import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth/user_model.dart';

/// Owns the persisted auth token + current user.
///
/// This is a PLAIN Dart class — it holds no reactive state and knows nothing
/// about blocs or widgets. [AuthBloc] is the only thing that mutates it, and
/// [AuthBloc]'s state is what the UI listens to. Keeping the service dumb is
/// what makes it safe for [DioClient] (which has no bloc access) to read the
/// token synchronously on every request.
///
/// Registered as an eager singleton in `di/service_locator.dart` — `init()` is
/// awaited before `runApp` so the session is already restored when the first
/// frame builds.
class UserSessionService {
  late final SharedPreferences _prefs;

  static const _keyToken = 'auth_token';
  static const _keyUser = 'current_user';

  // Keychain key used to detect a fresh install.
  // SharedPreferences (NSUserDefaults on iOS) survives app deletion, but the
  // Keychain does NOT. If SharedPreferences has a token but the Keychain
  // sentinel is missing, the app was deleted and reinstalled → wipe stale data.
  static const _keySentinel = 'app_installed_v1';

  // flutter_secure_storage 10.x uses custom AES-GCM/RSA-OAEP ciphers on Android
  // by default (Jetpack Security / EncryptedSharedPreferences was deprecated
  // upstream and its `encryptedSharedPreferences` flag is deprecated in v10,
  // removed in v11). The defaults are the secure path and auto-migrate data
  // written by v9, so do NOT re-add `aOptions: AndroidOptions(...)` here.
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  String _authToken = '';
  UserModel? _currentUser;

  /// Bearer token for the current session, or '' when signed out.
  String get authToken => _authToken;

  /// The signed-in user, or null when signed out.
  UserModel? get currentUser => _currentUser;

  bool get isLoggedIn => _authToken.isNotEmpty;

  /// Restores the persisted session. Awaited once, in `setupServiceLocator()`.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    // ── Fresh-install guard ────────────────────────────────────────────────
    final sentinel = await _secureStorage.read(key: _keySentinel);
    if (sentinel == null) {
      // First run after install — clear any leftover SharedPreferences data.
      await _prefs.remove(_keyToken);
      await _prefs.remove(_keyUser);
      // Write the sentinel so subsequent launches skip this branch.
      await _secureStorage.write(key: _keySentinel, value: '1');
    }

    _authToken = _prefs.getString(_keyToken) ?? '';

    final userJson = _prefs.getString(_keyUser);
    if (userJson != null && userJson.isNotEmpty) {
      try {
        _currentUser = UserModel.fromJson(
          jsonDecode(userJson) as Map<String, dynamic>,
        );
      } catch (_) {
        // Corrupt data — ignore, the user will need to re-login.
        _currentUser = null;
      }
    }
  }

  /// Persists a new session. Called by [AuthBloc] after a successful login.
  Future<void> saveSession(String token, UserModel user) async {
    _authToken = token;
    _currentUser = user;
    await _prefs.setString(_keyToken, token);
    await _prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  /// Wipes the session. Called by [AuthBloc] on logout or session expiry.
  Future<void> clearSession() async {
    _authToken = '';
    _currentUser = null;
    await _prefs.remove(_keyToken);
    await _prefs.remove(_keyUser);
  }
}
