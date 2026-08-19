# flutter_master_bloc

A reusable Flutter starter template built on **BLoC**. Clone it, rename it,
point it at your backend, and start building features — the plumbing
(networking, session handling, DI, routing, theming, shared widgets) is
already done.

> **The full project reference lives in [`CLAUDE.md`](./CLAUDE.md).** That file
> is the single source of truth for what exists today (Part A) and the rules
> every new file must follow (Part B). Read it before writing code. This README
> is only the quick start.

---

## Stack

| Concern | Package |
|---|---|
| State management | `flutter_bloc` / `bloc` — event-driven `Bloc` only, no `Cubit` |
| Value equality | `equatable`, hand-written — **no codegen anywhere** |
| Dependency injection | `get_it` (`sl<T>()`) |
| Routing | `go_router` with a redirect-based auth guard |
| Networking | `dio` |
| Persistence | `shared_preferences` + `flutter_secure_storage` |
| Launch screen | `flutter_native_splash` |
| Icons | `iconsax` |

No `build_runner`. No `freezed`. No `json_serializable`. Deliberately.

---

## Run it

```bash
flutter pub get
flutter run                              # defaults to the dev environment
flutter run --dart-define=ENV=staging
flutter build apk --dart-define=ENV=prod
```

VS Code launch configs for Dev / Staging / Prod are in `.vscode/launch.json`.

```bash
flutter analyze
flutter test
```

**Login is currently bypassed** so you can reach the dashboard without a
backend: `AppFlags.devBypassLogin` in `lib/app/app_flags.dart` is `true`. The
fields are pre-filled; tap Login and you're in. Nothing is persisted, so a
restart returns you to the login screen. Set the flag to `false` and the real
API path runs — no uncommenting required. See CLAUDE.md § A.8.

---

## Start a new project from this template

1. **Rename the Dart package.** Change `name:` in `pubspec.yaml` and
   find-and-replace `package:flutter_master_bloc/` across `test/`.
2. **Rename the app ID.** `android/app/build.gradle.kts` (`namespace` and
   `applicationId`) and the iOS bundle identifier in Xcode — both are still
   `com.example.flutter_template`.
3. **Set the app display name** in `lib/app/app.dart` (`title:`), plus
   `AndroidManifest.xml` and `Info.plist`.
4. **Point at your backend.** Fill in the three URLs in `Config._baseUrls`
   (`lib/api/config.dart`) and add your endpoint constants below them.
5. **Re-theme.** Edit `lib/app_colors/app_colors.dart`, then keep the
   `flutter_native_splash:` colors in `pubspec.yaml` in sync.
6. **Add your icon + splash logo.** Drop `assets/images/app_logo.png` and
   `assets/images/splash_logo.png`, uncomment the `image:` lines in the
   `flutter_native_splash:` block, then:
   ```bash
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```
7. **Wire up real auth.** Adjust `LoginRequest` / `LoginResponse` / `UserModel`
   to match your API, then set `AppFlags.devBypassLogin = false`.

---

## Architecture in one screen

```
Screen  ──event──▶  Bloc  ──▶  Repository  ──▶  ApiWrapper  ──▶  DioClient
   ▲                  │
   └────state─────────┘
```

- **`AuthBloc` is the single source of truth for "is anyone signed in".**
  Login, logout and session expiry all converge on it.
- **`AppRouter._redirect` is the only place navigation is gated.** No screen
  calls `context.go()` to enforce auth — it fires a bloc event, and the router
  follows via `refreshListenable`.
- **`lib/api/` never imports a widget, a bloc or the router.** It reports
  upward on two pure-Dart buses (`ApiErrorBus`, `AuthEventBus`); listeners in
  `lib/helpers/` turn those into snackbars and auth events.

---

## Adding a feature

Model → endpoint constant → repository → register in `service_locator.dart` →
bloc (`bloc/` folder, three files) → screen → route + `BlocProvider` → tests.

The exact rules — folder shape, naming, what may import what — are in
**CLAUDE.md Part B**. `screens/auth/login_screen/` is the reference
implementation; copy its shape.
