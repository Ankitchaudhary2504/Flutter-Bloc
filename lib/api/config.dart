class Config {
  const Config._();

  // TODO: point this at your real backend before running the app.
  // Never hardcode a base URL anywhere else — every network call reads it
  // from here via DioClient.
  static const String baseUrl = 'https://api.example.com/';

  // ── Auth ────────────────────────────────────────────────────────────────────
  // TODO: add your API endpoint constants here, grouped by feature area, e.g.:
  // static const String logout = 'auth/logout';
  static const String login = 'auth/login';
}
