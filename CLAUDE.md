# PROJECT REFERENCE — READ THIS ONE FILE FIRST

This single file is meant to be the **entire onboarding context** for this
project. If this file is handed to you with no other context, it must be
enough for you to understand: what this project is, its exact current
state, what is real vs. placeholder, what is a deliberate temporary hack,
and the strict rules to follow for any new code.

It has two parts:

- **PART A — CURRENT SNAPSHOT**: an accurate, as-of-now description of the
  actual code in this repo. Not aspirational, not generic — this is what
  really exists right now, including known temporary hacks. If the code
  changes, this part must be re-scanned and updated to match; do not let it
  drift out of sync with reality.
- **PART B — STRICT RULES**: the non-negotiable rulebook for all future
  work in this codebase (folder structure, layering, widget reuse, naming).
  This does not change often and applies regardless of what's in Part A.

**Do not improvise a different folder structure. Do not create a new common
widget when one already exists that does the job. Do not bypass the layers
described in Part B "just this once."** If something genuinely isn't
covered, extend the existing pattern — don't invent a parallel convention.
**See B.0 for the mandatory checklist to run before writing any new code.**

---

# PART A — CURRENT PROJECT SNAPSHOT

## A.1 What this project is

A **BLoC**-based Flutter starter template. It was originally extracted from a
real shipped app ("Sangathan VUF") as a GetX template, then fully converted to
BLoC — GetX is gone from the codebase entirely (state management, DI **and**
routing). All client-specific business logic was stripped out; what remains is
pure, reusable app scaffolding: networking, session handling, theming,
navigation, DI, and a shared widget library. The goal: clone this repo, rename
it, point it at a new backend, and start building business features
immediately without redoing this plumbing.

Stack:

| Concern | Package |
|---|---|
| State management | **flutter_bloc / bloc** (event-driven `Bloc`, no `Cubit`) |
| Value equality | **equatable** — hand-written, **no codegen anywhere** |
| Dependency injection | **get_it** (`sl<T>()`) |
| Routing | **go_router** (declarative, redirect-based auth guard) |
| Networking | **dio** |
| Persistence | **shared_preferences** + **flutter_secure_storage** |
| Launch screen | **flutter_native_splash** |
| Icons | **iconsax** |

There is **no `build_runner`, no `freezed`, no `json_serializable`, no
`injectable`** — this was a deliberate choice so the template never needs a
codegen step. Every state, event and model is written by hand.

## A.2 Exact current file tree

```
lib/
├── main.dart                      # bootstrap ONLY: splash preserve → Bloc.observer → DI → runApp
├── api/
│   ├── api_error_bus.dart         # pure-Dart broadcast bus for non-silent ApiExceptions
│   ├── api_exceptions.dart
│   ├── api_wrapper.dart           # constructor-injected DioClient; get/post/put/delete + typed variants
│   ├── auth_event_bus.dart        # pure-Dart bus firing on 401-with-token (session expired)
│   ├── config.dart                # Config.baseUrl (single backend, no env switching) + endpoint constants
│   ├── connectivity_service.dart  # pure Stream<bool> source — no navigation, no widgets
│   ├── dio_client.dart
│   └── repositories/
│       └── auth_repository.dart
├── app/
│   ├── app.dart                   # root widget: global BlocProviders + MaterialApp.router
│   ├── app_bloc_observer.dart     # debug-only transition/error logging for every bloc
│   ├── app_flags.dart             # AppFlags.devBypassLogin — see A.8
│   └── app_keys.dart              # appNavigatorKey + appScaffoldMessengerKey
├── app_colors/
│   ├── app_colors.dart
│   └── app_styles.dart
├── app_images/
│   └── app_images.dart
├── blocs/                         # APP-LIFETIME blocs only (see B.1)
│   ├── auth/
│   │   ├── auth_bloc.dart
│   │   ├── auth_event.dart        # `part of auth_bloc.dart`
│   │   └── auth_state.dart        # `part of auth_bloc.dart`
│   └── connectivity/
│       ├── connectivity_bloc.dart
│       ├── connectivity_event.dart
│       └── connectivity_state.dart
├── di/
│   └── service_locator.dart       # `sl` (GetIt) + setupServiceLocator()
├── helpers/
│   ├── api_error_listener.dart    # ApiErrorBus → CommonSnackbar
│   ├── app_image_picker.dart      # now takes a BuildContext
│   ├── base_bloc_state.dart       # ScreenStatus enum + BaseBlocState
│   ├── date_utils.dart
│   ├── session_expiry_handler.dart# AuthEventBus → AuthBloc(AuthSessionExpired)
│   ├── state_wrapper.dart         # BlocBuilder-driven loading/error/empty/idle
│   ├── url_launcher_helper.dart
│   ├── validators.dart            # AppValidators (was BaseController's validators)
│   └── common_widgets/
│       ├── app_drawer.dart
│       ├── app_empty_state.dart
│       ├── app_error_view.dart
│       ├── app_form_section_label.dart
│       ├── app_image_viewer.dart
│       ├── app_loader.dart
│       ├── app_network_image.dart
│       ├── app_otp_field.dart
│       ├── app_phone_field.dart
│       ├── app_primary_button.dart
│       ├── app_section_header.dart
│       ├── app_tab_placeholder.dart
│       ├── app_text_field.dart
│       └── common_snackbar.dart
├── models/
│   └── auth/
│       ├── login_request.dart
│       ├── login_response.dart
│       └── user_model.dart        # extends Equatable (carried inside AuthState)
├── routes/
│   ├── app_router.dart            # the GoRouter: route table + the ONLY navigation guard
│   ├── app_routes.dart            # path constants, name constants, publicRoutes set
│   └── bloc_refresh_listenable.dart  # bloc streams → Listenable for GoRouter
├── screens/
│   ├── auth/login_screen/
│   │   ├── bloc/
│   │   │   ├── login_bloc.dart
│   │   │   ├── login_event.dart
│   │   │   └── login_state.dart
│   │   └── login_screen.dart
│   ├── dashboard/
│   │   ├── bloc/
│   │   │   ├── dashboard_bloc.dart
│   │   │   ├── dashboard_event.dart
│   │   │   └── dashboard_state.dart
│   │   └── dashboard_screen.dart
│   ├── no_internet_screen/
│   │   └── no_internet_screen.dart
│   └── splash_screen/
│       └── splash_screen.dart
└── services/
    └── user_session_service.dart  # plain class — no reactive state, no bloc knowledge

test/
├── api_error_handler_test.dart    # every ApiErrorHandler branch (timeouts/401/403/422/5xx/cancel/unknown)
├── auth_bloc_test.dart            # every AuthBloc transition (bloc_test + mocktail)
├── environment_test.dart          # Config.baseUrl sanity check
├── login_bloc_test.dart           # LoginBloc form + submit paths, incl. the dev-bypass short-circuit
└── widget_test.dart               # AppPrimaryButton tap/loading-state smoke tests
```

Notes on this tree:

- **`bindings/` is gone.** GetX bindings were replaced by `di/service_locator.dart`
  (app-lifetime singletons) plus a `BlocProvider` per route inside
  `routes/app_router.dart` (screen blocs).
- **`routes/app_pages.dart` is gone**, replaced by `routes/app_router.dart`.
- **`helpers/base_controller.dart` is gone**, split into
  `helpers/base_bloc_state.dart` (the state machine) and
  `helpers/validators.dart` (the form validators it also carried).
- **`screens/<feature>/controller/` folders are gone**, replaced by
  `screens/<feature>/bloc/`.
- `splash_screen` and `no_internet_screen` deliberately have **no bloc** — they
  are pure UI driven by `AuthBloc`/`ConnectivityBloc` state via the router
  redirect. See A.4.
- `AppOtpField`, `AppPhoneField`, `AppImageViewer`, `AppTabPlaceholder`,
  `AppImagePicker`, `UrlLauncherHelper`, `AppStyles.cardDecoration`, and
  `BaseBlocState`/`StateWrapper` exist but are **not currently called from any
  screen** — they're pre-built, ready-to-use infrastructure for the next
  feature, not dead code to prune.

## A.3 Dependencies (exact, as of the current `pubspec.yaml`)

Package name is **`flutter_master_bloc`** (imports are
`package:flutter_master_bloc/...`).

```yaml
environment: sdk: ^3.11.5

dependencies:
  flutter_bloc: ^9.1.1              # BlocProvider/BlocBuilder/BlocListener/BlocSelector
  bloc: ^9.2.1                      # Bloc, BlocObserver — imported directly by pure-Dart code
  equatable: ^2.1.0                 # value equality for every Event/State/model
  get_it: ^9.2.1                    # service locator
  go_router: ^17.3.0                # routing + redirect guard
  dio: ^5.9.2
  connectivity_plus: '>=7.0.0 <7.1.0'   # pinned — see below
  shared_preferences: ^2.5.5
  flutter_secure_storage: ^10.3.1
  iconsax: ^0.0.8
  cached_network_image: ^3.4.1
  image_picker: ^1.2.3
  url_launcher: ^6.3.2
  package_info_plus: ^10.1.0
  flutter_native_splash: ^2.4.8
  cupertino_icons: ^1.0.8

dev_dependencies:
  bloc_test: ^10.0.0
  mocktail: ^1.0.5
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4
```

Notably **absent** (removed or never added — see A.9 for why):
`get`, `build_runner`, `freezed`, `json_serializable`, `injectable`,
`webview_flutter`, `firebase_core`, `firebase_messaging`, `screen_protector`,
`in_app_update`, `flutter_contacts`.

### Version-sensitive details worth knowing

- **`flutter_secure_storage` 10.x** dropped the Jetpack `EncryptedSharedPreferences`
  backend. `AndroidOptions(encryptedSharedPreferences: true)` is deprecated in
  v10 and **removed in v11** — so `UserSessionService` uses plain
  `FlutterSecureStorage()` with the new default ciphers (AES-GCM /
  RSA-OAEP), which auto-migrate v9 data. **Do not re-add `aOptions`.**
  Android minSdk 23+, iOS 12+.
- **`connectivity_plus` 7.x** requires Android Gradle Plugin **≥ 8.12.1**,
  Gradle wrapper ≥ 8.13 and Kotlin 2.2.0. `android/settings.gradle.kts` was
  bumped to AGP `8.12.1` (wrapper is `8.14`, Kotlin `2.2.20`).
  `onConnectivityChanged` emits `List<ConnectivityResult>`, which is why
  `ConnectivityService._isOnline` folds a list rather than a single value.
- **`connectivity_plus` is deliberately pinned to `>=7.0.0 <7.1.0`.** From
  7.1.0 its iOS `PathMonitorConnectivityProvider.swift` calls
  `NWPath.isUltraConstrained` (satellite detection). That symbol only exists
  in the **iOS 26 SDK**, and the `#available(iOS 26.0, *)` around it is a
  *runtime* check — the symbol must still resolve at compile time. On any
  Xcode older than **26.1.1** the iOS build dies with
  `Value of type 'NWPath' has no member 'isUltraConstrained'`.
  Nothing in this template uses `ConnectivityResult.satellite` (7.1.0+ only),
  so the pin costs us nothing functionally. **Once the team is on Xcode
  26.1.1+, change the constraint back to `^7.3.1`** to regain the iOS
  serial-queue crash fix and the Android broadcast-receiver flag fix. Do not
  bump it blind — `flutter pub upgrade` will happily re-break the iOS build.

## A.4 Routes and the navigation guard

Routes live in `routes/app_routes.dart`; the `GoRouter` is built in
`routes/app_router.dart`.

| Constant | Path | Screen | Bloc provided at the route | Notes |
|---|---|---|---|---|
| `Routes.splash` | `/` | `SplashScreen` | *(none)* | `initialLocation` |
| `Routes.login` | `/login` | `LoginScreen` | `LoginBloc` | the only entry in `Routes.publicRoutes` |
| `Routes.dashboard` | `/dashboard` | `DashboardScreen` | `DashboardBloc` | bottom-nav shell, 2 placeholder tabs |
| `Routes.noInternet` | `/no-internet` | `NoInternetScreen` | *(none)* | reached/left purely by redirect |

**All navigation gating happens in exactly one function: `AppRouter._redirect`.**
No screen calls `context.go(...)` to enforce auth. Evaluation order:

1. **Offline** (`ConnectivityBloc.state.isOffline`) → `/no-internet`.
2. Back online while on `/no-internet` → wherever auth says the user belongs.
3. `AuthStatus.unknown` (session not resolved yet) → hold on `/` (splash).
4. `AuthStatus.authenticated` → bounce away from `/` and `/login` to `/dashboard`.
5. `AuthStatus.unauthenticated` → anything not in `Routes.publicRoutes` → `/login`.

The router re-runs that redirect because `refreshListenable` is a
`BlocRefreshListenable` wrapping **both** `AuthBloc.stream` and
`ConnectivityBloc.stream`. That is the whole mechanism: *fire a bloc event,
the router follows.* Logout, session expiry and successful login all use it.

**When you add a signed-out-reachable screen** (forgot password, register, OTP),
you must add its path to `Routes.publicRoutes` or the guard will bounce it to
`/login`.

## A.5 Theme values currently set

`lib/app_colors/app_colors.dart` (still generic placeholders — not yet a
real brand):

- `primaryColor` = `#2F54EB`, `primaryColorLight` = `#5B79F0`, `primaryColorDark` = `#1935A6`
- `secondaryColor` = `#13A085`
- Functional: `errorColor` `#D32F2F`, `successColor` `#388E3C`, `warningColor` `#F9A825`

## A.6 Backend base URL

Kept deliberately simple — **one backend, one URL**, no dev/staging/prod
switching. `lib/api/config.dart` has a single `Config.baseUrl` constant,
still a placeholder:

```
https://api.example.com/
```

Only one real endpoint constant exists so far: `Config.login = 'auth/login'`.
`.vscode/launch.json` has one plain run config (plus a profile-mode variant).

If a future need for multiple backends (dev/staging/prod) comes up, reintroduce
an `Environment` enum + `--dart-define=ENV=...` resolution the same way it was
done before — don't invent a different mechanism.

## A.7 Native splash currently configured

Color-only (no logo yet) in the `flutter_native_splash:` block of
`pubspec.yaml`: `color: "#2F54EB"`, `color_dark: "#1935A6"` — matches
`AppColors.primaryColor`/`primaryColorDark` exactly. The `image:` lines are
present but commented out, waiting on a real logo asset at
`assets/images/splash_logo.png`. Native assets have already been generated
once (Android drawable/styles variants + iOS storyboard/launch images exist
on disk) — re-run `dart run flutter_native_splash:create` after any pubspec
block change.

## A.8 KNOWN TEMPORARY / DEV-ONLY STATE — ACTIVE RIGHT NOW

**Read this before touching auth.** There is now exactly **one** dev shortcut
left, and it is a live `const bool` rather than a block of commented-out code:

**`AppFlags.devBypassLogin` (in `lib/app/app_flags.dart`) is `true`.**

While it is true:

- `LoginBloc._onSubmitted` short-circuits: it fires
  `AuthBloc.add(AuthDevBypassRequested())` and returns **without** calling
  `AuthRepository.login`. `AuthBloc` then emits `authenticated` with a
  throwaway in-memory `_devUser` and **persists nothing**, so an app restart
  returns you to the login screen.
- `LoginState.initial()` **pre-fills** the email/password fields
  (`dev@example.com` / `password`) so the *live* validators still pass and
  you can tap straight through.
- The real login path is the `else` branch of that flag and is fully
  implemented — **set `devBypassLogin = false` and it runs. Nothing needs
  uncommenting.**
- `test/login_bloc_test.dart` skips the real-path group while the flag is on,
  with an explicit skip reason, and instead asserts the bypass short-circuit.

**The two shortcuts from the GetX version are gone (restored to real behaviour),
by explicit request during the conversion:**

- The `validator:` lines on the login form are **live** again
  (`AppValidators.email`, `AppValidators.required`).
- The drawer's **logout confirmation dialog works**: it fires
  `AuthLogoutRequested`, `AuthBloc` clears the session, and the router
  redirect lands on `/login`.

**If you are asked to "fix" login and this flag is still `true`, ask whether to
flip it rather than assuming it's a bug.**

## A.9 What's NOT yet built / deliberately excluded

- No real backend wired up — `Config.baseUrl` is still an `example.com`
  placeholder (see A.6).
- No feature screens beyond the auth/dashboard skeleton — dashboard has
  exactly 2 placeholder tabs (`AppTabPlaceholder`), no real content.
- **No `Cubit` anywhere.** Every state holder is a full event-driven `Bloc`,
  by explicit decision — see B.5.
- **No codegen.** `freezed`/`json_serializable`/`injectable` were all
  considered and rejected so the template never needs `build_runner`.
- **Webview screen/binding** were removed in the GetX era and were not
  reinstated. If you need an in-app browser, build it following the
  `screens/<feature>/bloc/` pattern in Part B.
- **Firebase/FCM push notifications** — never added. If needed: add
  `firebase_core`/`firebase_messaging`, run `flutterfire configure` per
  project (generates a project-specific `firebase_options.dart` — never
  copy that file between projects), wire init into `main.dart` between
  `FlutterNativeSplash.preserve` and `remove`.
- **Mobile+OTP auth flow** — not built. Current auth is bare email/password.
  `AppOtpField`/`AppPhoneField` already exist in `common_widgets/` if an OTP
  flow gets built later (remember to add its route to `Routes.publicRoutes`).
- **Screenshot/recording protection** (`screen_protector`) and **Android
  in-app forced update** (`in_app_update`) — never added.
- No CI config, no `.env`/`flutter_dotenv`, no localization/l10n, no
  Firebase Crashlytics — all legitimate per-project choices intentionally
  left out of the template.
- Rename/setup automation script (to auto-rename the package + bundle IDs
  in one command) — discussed, **on hold per explicit request**, not built.
  Note the Dart package is already `flutter_master_bloc`, but the Android
  `namespace`/`applicationId` and the iOS bundle ID are still
  `com.example.flutter_template`.

## A.10 Cross-layer event architecture (current)

The `api/` layer is **fully UI- and app-independent** — it never imports a
widget, a bloc, or the router. Cross-layer communication happens over two
pure-Dart broadcast buses, with presentation-layer listeners attached once in
`App.initState()`:

1. **Error surfacing**: `ApiWrapper` reports every non-silent `ApiException`
   to `ApiErrorBus` → `ApiErrorListener` (in `helpers/`) shows a
   `CommonSnackbar`. `ApiWrapper` does NOT call the snackbar directly.
2. **Global session expiry**: `DioClient`'s error interceptor fires
   `AuthEventBus.reportSessionExpired()` when a request **that carried an
   Authorization header** comes back 401 (a 401 on an unauthenticated
   request, e.g. a wrong-password login, is a normal error and does NOT
   trigger this). `SessionExpiryHandler` (in `helpers/`) listens, adds
   `AuthSessionExpired` to `AuthBloc`, shows a "Session Expired" snackbar,
   and debounces bursts of parallel 401s. `AuthBloc` clears the session and
   the router redirect navigates. **No screen ever handles 401 itself.**

Other current facts about this layer:

- **`DioClient` reads the token via `sl.isRegistered<UserSessionService>()`**
  (a narrow check, not a blanket try/catch), so real bugs inside the session
  service surface instead of being swallowed. It reads a plain `String` —
  `UserSessionService` holds no reactive state.
- **Typed requests**: `ApiWrapper` has `getTyped/postTyped/putTyped/
  deleteTyped<T>(parser: ...)` which parse straight into a model —
  repositories use these instead of hand-casting `as Map<String, dynamic>`
  (see `auth_repository.dart` for the reference shape).
- **`ApiWrapper` and every repository are constructor-injected** and
  registered in `di/service_locator.dart`, so tests can hand them fakes.
- **Cancellation**: every `ApiWrapper` method accepts an optional Dio
  `CancelToken`. Blocs that start requests which should die with the screen
  create one and cancel it in `close()` — see `LoginBloc`.
- **Logging**: `DioClient` logs paths/status codes only (never headers or
  bodies), and only inside `if (kDebugMode)`. `AppBlocObserver` is likewise
  debug-only, so no state can leak into release device logs.
- **Global keys**: `app/app_keys.dart` holds the only two context-free hooks
  into the widget tree — `appNavigatorKey` (given to `GoRouter`) and
  `appScaffoldMessengerKey` (used by `CommonSnackbar`, which is called from
  listeners that have no `BuildContext`). Do not add more globals there.

## A.11 Behaviour that changed in the GetX → BLoC conversion

Worth knowing if you remember how the old template behaved:

- **Snackbars are bottom-anchored and floating** (Material `SnackBar`),
  not top-anchored (`SnackPosition.TOP`). `CommonSnackbar`'s API is unchanged.
- **`AppImagePicker` now needs a `BuildContext`**
  (`AppImagePicker.pickSingle(context)`), because `Get.bottomSheet` is gone.
  Guard with `context.mounted` after the await.
- **The no-internet screen is now declarative.** `ConnectivityService` no
  longer pushes/pops routes behind the router's back; it just reports
  `Stream<bool>`, and the redirect decides.
- **The dashboard is now guarded.** Under GetX you could sit on the dashboard
  without a session; now an unauthenticated state redirects to `/login`,
  which is why the dev bypass has to emit a fake authenticated state.
- **`AppPages.initial` / the commented-out "skip to dashboard" line is gone.**
  To skip straight past login during UI work, use `AppFlags.devBypassLogin`
  (already on) rather than editing the route table.
- **`StateWrapper` takes two type arguments now**
  (`StateWrapper<ProfileBloc, ProfileState>`), because it is a `BlocBuilder`
  under the hood rather than reading a controller instance.

---

# PART B — STRICT RULES FOR ALL FUTURE WORK

## B.0 MANDATORY PRE-CODE CHECKLIST — STRICT

**Before writing a single line of new code** — a widget, a screen, a bloc, a
helper function, a color, anything — work through this checklist in order.
"I'm sure the answer is no" is not a reason to skip a step; actually look.

1. **Structure** — does an equivalent file/folder shape already exist for
   this kind of thing? A new screen copies the shape of
   `screens/auth/login_screen/` exactly (B.1, B.2). A new bloc goes in
   `blocs/` only if it's app-lifetime (B.1.3), otherwise in the screen's own
   `bloc/` folder. A new network call gets a repository under
   `api/repositories/` (B.1.4). **Follow the existing shape exactly — do not
   invent a variant, even a "cleaner" one.**
2. **Common widget** — does something in `lib/helpers/common_widgets/`
   already do what you're about to build? Check the table in B.3, then
   physically look in that folder, before writing any button, text field,
   loader, error/empty state, snackbar, image, drawer, or section header. If
   yes: use it. Do not write a new one, do not copy its code into your
   screen, do not write a near-duplicate under a different name.
3. **Helper function** — does `lib/helpers/` already do this? Check
   `validators.dart`, `date_utils.dart`, `url_launcher_helper.dart`,
   `app_image_picker.dart` before writing inline validation, date
   formatting, URL launching, or image-picking logic anywhere else.
4. **Color / style** — is this color, decoration, or shadow already defined?
   Check `AppColors` / `AppStyles` before hardcoding a hex value or a
   one-off `BoxDecoration` in a screen.
5. **Only if 2–4 are genuinely "no"** for every check, create the new thing —
   in the correct location per B.1, named per B.11. If it's UI that will be
   used in 2+ places, it goes in `common_widgets/` immediately, not later
   (B.4).

This applies to every file you touch, no matter how small.

## B.1 Non-negotiable project structure

**Every new file must go inside one of these folders, in the correct
sub-folder for its type. Never place a file directly in `lib/`. Never
invent a new top-level folder.**

```
lib/
├── main.dart                        # App bootstrap ONLY. No business logic, no widgets.
│
├── app/
│   ├── app.dart                     # Root widget. Global BlocProviders + MaterialApp.router.
│   ├── app_bloc_observer.dart       # Debug-only bloc logging.
│   ├── app_flags.dart               # Build-time dev shortcuts. See A.8.
│   └── app_keys.dart                # THE ONLY context-free handles into the tree.
│
├── app_colors/
│   ├── app_colors.dart              # THE ONLY place color constants may be defined.
│   └── app_styles.dart              # THE ONLY place shared BoxDecoration/shadow helpers live.
│
├── app_images/
│   └── app_images.dart              # THE ONLY place asset image path strings may be defined.
│
├── api/
│   ├── config.dart                  # Config.baseUrl (single backend) + ALL endpoint path constants.
│   ├── dio_client.dart              # Singleton Dio + interceptors. Touch only for cross-cutting behavior.
│   ├── api_wrapper.dart             # get/post/put/delete/uploadFile + typed variants. ALL calls go through this.
│   ├── api_exceptions.dart          # Typed exceptions + error mapping.
│   ├── api_error_bus.dart           # Pure-Dart bus. api/ NEVER imports a widget or a bloc.
│   ├── auth_event_bus.dart          # Pure-Dart bus for 401-with-token.
│   ├── connectivity_service.dart    # Pure Stream<bool> source. No navigation.
│   └── repositories/
│       └── <feature>_repository.dart   # ONE file per feature area. No other class may call ApiWrapper.
│
├── blocs/                           # APP-LIFETIME blocs ONLY (auth, connectivity).
│   └── <name>/
│       ├── <name>_bloc.dart
│       ├── <name>_event.dart        # `part of '<name>_bloc.dart';`
│       └── <name>_state.dart        # `part of '<name>_bloc.dart';`
│
├── di/
│   └── service_locator.dart         # `sl` + setupServiceLocator(). Services, infra, repos, GLOBAL blocs.
│
├── routes/
│   ├── app_routes.dart              # Path constants, name constants, publicRoutes set. NOTHING else.
│   ├── app_router.dart              # GoRouter: route table + the ONE redirect guard.
│   └── bloc_refresh_listenable.dart
│
├── helpers/
│   ├── base_bloc_state.dart         # ScreenStatus + BaseBlocState. Every data-driven screen state extends this.
│   ├── state_wrapper.dart           # Renders loading/error/empty/idle for a BaseBlocState.
│   ├── validators.dart              # ALL form validation goes through AppValidators.
│   ├── date_utils.dart              # ALL date formatting goes through AppDateUtils. Never format inline.
│   ├── app_image_picker.dart        # Camera/Gallery picker (needs a BuildContext).
│   ├── url_launcher_helper.dart     # ALL url_launcher calls go through this.
│   ├── api_error_listener.dart      # Attached once in App.initState().
│   ├── session_expiry_handler.dart  # Attached once in App.initState().
│   └── common_widgets/              # See B.3. THE shared widget library.
│
├── models/
│   └── <feature>/
│       └── <name>_request.dart / <name>_response.dart / <name>_model.dart
│
├── services/
│   └── <name>_service.dart          # App-lifetime singletons registered in service_locator.dart ONLY.
│
└── screens/
    └── <feature_name>/
        ├── <feature_name>_screen.dart
        ├── bloc/
        │   ├── <feature_name>_bloc.dart
        │   ├── <feature_name>_event.dart
        │   └── <feature_name>_state.dart
        └── widgets/                 # Screen-local, non-reusable widgets ONLY (see B.4).
            └── <widget_name>.dart
```

**Rules for this structure:**

1. Every screen lives under `lib/screens/<feature_name>/` with its bloc in a
   `bloc/` sub-folder split into three files. This is not optional. See
   `screens/auth/login_screen/` and `screens/dashboard/` for the exact shape.
2. Nested features (like `auth/login_screen/`) are allowed for logical
   grouping, but the `<feature>/bloc/<feature>_bloc.dart` shape inside each
   leaf folder is fixed.
3. **`lib/blocs/` is for app-lifetime blocs only.** Right now that is exactly
   `AuthBloc` and `ConnectivityBloc`. A bloc that belongs to one screen goes
   in that screen's folder — never here.
4. One repository per feature area under `api/repositories/`. A bloc **never**
   imports `ApiWrapper` or `DioClient` directly — it goes through a repository.
5. Route names/paths are constants in `app_routes.dart` — never hardcode a
   path string (`'/login'`) at a call site. Always use `Routes.login` or
   `RouteNames.login`.

## B.2 The mandatory steps for adding a new feature

Follow this order **every time**, with no steps skipped:

1. **Model** — `lib/models/<feature>/*.dart`. Plain Dart classes with
   `fromJson`/`toJson`. No Flutter imports. Extend `Equatable` if the model
   will be carried inside a bloc state.
2. **Endpoint constant** — add it to `lib/api/config.dart`, grouped under a
   comment header for that feature area.
3. **Repository** — `lib/api/repositories/<feature>_repository.dart`, following
   `auth_repository.dart` exactly: constructor-injected `ApiWrapper`, one
   method per endpoint, request model in → typed response model out.
4. **Register the repository** in `di/service_locator.dart` as a
   `registerLazySingleton`.
5. **Bloc** — `lib/screens/<feature>/bloc/`, three files, `part`/`part of`.
   Events and states extend `Equatable`. Dependencies are
   **constructor-injected**, never pulled from `sl` inside the bloc.
6. **State** — extends `BaseBlocState` for data-driven screens (so
   `StateWrapper` works). Include `status` and `errorMessage` in `props`.
7. **Screen** — `lib/screens/<feature>/<feature>_screen.dart`. Wrap
   data-driven bodies in `StateWrapper<Bloc, State>`. Build the UI **only**
   from the widgets in `common_widgets/` (B.3) plus plain layout widgets —
   never hand-roll a button, text field, loader, error view, or empty state.
8. **Route** — add the constants to `app_routes.dart` and a `GoRoute` to
   `app_router.dart`, wrapping the screen in the `BlocProvider` that creates
   its bloc. If the screen must be reachable while signed out, also add its
   path to `Routes.publicRoutes`.
9. **Test** — a `blocTest` per meaningful transition, following
   `test/login_bloc_test.dart`.

Skipping the repository layer and calling `ApiWrapper` from a bloc directly is
**not allowed**, even for "a quick one-off call". Skipping
`BaseBlocState`/`StateWrapper` for a data-driven screen is **not allowed**.

## B.3 Common widgets — STRICT reuse policy

`lib/helpers/common_widgets/` is the **single source of truth** for shared
UI. Before writing any UI element, check this table. **If a widget already
does what you need, use it. Do not copy its code into a new file. Do not
write a near-duplicate with a slightly different name.**

| Widget | File | Use for |
|---|---|---|
| `AppPrimaryButton` | `app_primary_button.dart` | Every full-width primary action button, everywhere. Never a raw `ElevatedButton`. |
| `AppTextField` | `app_text_field.dart` | Every text input. Never a raw `TextFormField`. |
| `AppPhoneField` | `app_phone_field.dart` | Every phone number input. |
| `AppOtpField` | `app_otp_field.dart` | Every OTP input, if/when you build an OTP flow. |
| `AppLoader` | `app_loader.dart` | Every loading indicator (`.button()`, `.small()`, `.fullScreen()`). Never a raw `CircularProgressIndicator`. |
| `AppErrorView` | `app_error_view.dart` | Every full-body error state. |
| `AppEmptyState` | `app_empty_state.dart` | Every "no data" state. |
| `AppTabPlaceholder` | `app_tab_placeholder.dart` | Any not-yet-built screen/tab placeholder. |
| `AppNetworkImage` | `app_network_image.dart` | Every image loaded from a URL. Never a raw `Image.network`/bare `CachedNetworkImage`. |
| `AppImageViewer` | `app_image_viewer.dart` | Full-screen swipeable image viewing. |
| `AppSectionHeader` | `app_section_header.dart` | Section headings inside cards/screen bodies. |
| `AppFormSectionLabel` | `app_form_section_label.dart` | Section headings inside forms. |
| `AppDrawer` | `app_drawer.dart` | The app's navigation drawer. Edit its menu items in place — do not create a second drawer. |
| `CommonSnackbar` | `common_snackbar.dart` | Every snackbar (`.success()`, `.error()`, `.info()`). Never call `ScaffoldMessenger.of(context).showSnackBar` directly. |

**Rules:**

- **Before adding a new common widget**, check it does not already exist
  under a different name. Search `common_widgets/` first.
- **A new common widget belongs in `common_widgets/` only if it will be used
  in 2+ places.** A widget used in exactly one screen belongs in that
  screen's own `widgets/` sub-folder instead (see B.4).
- **Never inline a styled color/border/shadow** that duplicates what
  `AppColors` / `AppStyles` already provide. If you need a new shared
  decoration, add it to `app_styles.dart`, not inline in a screen.
- **Never hardcode a color hex value** in a screen or widget. Add it to
  `AppColors` first, then reference `AppColors.yourNewToken`.

## B.4 Screen-local widgets vs. common widgets

- `lib/screens/<feature>/widgets/<widget_name>.dart` — for widgets specific
  to one feature/screen (e.g. a card layout unique to one list). These are
  NOT added to `common_widgets/`.
- `lib/helpers/common_widgets/` — for widgets reused across 2+ features.

If a screen-local widget turns out to be needed by a second feature, **move
it** into `common_widgets/` and rename it with the `App` prefix
(`AppXxx`) to match the existing naming convention — don't duplicate it.

## B.5 State management rules — STRICT

- **BLoC only, and `Bloc` only.** Every state holder extends
  `Bloc<Event, State>`. Do **not** introduce `Cubit`, `ChangeNotifier`,
  Provider, Riverpod, GetX, or a `setState`-driven screen. A screen that is
  genuinely stateless UI (splash, no-internet) simply has no bloc — that is
  not a licence to use `setState` for logic.
- **A `StatefulWidget` is allowed only for widget-lifecycle plumbing** —
  `TextEditingController`s, `GlobalKey<FormState>`, `AnimationController`,
  `ScrollController`, `PageController`. Never for business state. See
  `LoginScreen` for the reference shape.
- **Every Event and State extends `Equatable`** and lists every field in
  `props`. Miss a field and the bloc silently stops emitting.
- Event/state files use `part` / `part of` alongside the bloc file. Do not
  give them their own imports.
- **Events are named in the past tense** (`LoginSubmitted`,
  `DashboardTabChanged`) — they describe something that happened, not a
  command.
- **State classes are immutable with a `copyWith`.** Never mutate a state
  object in place.
- **Bloc dependencies are constructor-injected**, always. A bloc must never
  call `sl<T>()` internally — that makes it untestable. The `BlocProvider` in
  `app_router.dart` is where `sl` is read.
- **Screen blocs are created by their route's `BlocProvider`** in
  `app_router.dart`, so they are disposed with the screen. **App-lifetime
  blocs are registered in `service_locator.dart`** and provided with
  `BlocProvider.value` in `app.dart` — `.value` matters, or the provider will
  close a bloc the locator still owns.
- **Prefer `BlocSelector` / `buildWhen`** over a bare `BlocBuilder` when a
  widget only cares about one field. `DashboardScreen` and `LoginScreen`
  show the pattern.
- **Side effects go in a `BlocListener`, never in a `builder`.** Snackbars,
  dialogs and navigation all belong in `listener`.

## B.6 Navigation rules — STRICT

- **`AppRouter._redirect` is the only place that gates navigation.** A screen
  never calls `context.go(Routes.login)` to sign someone out — it fires a
  bloc event and lets the redirect follow.
- Navigate with `context.go(...)` / `context.goNamed(...)` /
  `context.push(...)` from a widget. Never construct a `MaterialPageRoute`
  for a route that belongs in the router.
- **Any new route reachable while signed out must be added to
  `Routes.publicRoutes`.**
- If you add a global bloc whose state the redirect depends on, add its
  `.stream` to the `BlocRefreshListenable` list in `AppRouter`, or the guard
  will go stale.
- Every route registers a `pageBuilder` using `AppRouter._fadePage` so
  transitions stay consistent.

## B.7 Networking & session rules — STRICT

- **Every network call goes**: Screen → Bloc → Repository → `ApiWrapper` →
  `DioClient`. No layer may be skipped.
- **The `api/` layer must never import a widget, a bloc, or the router.** It
  communicates upward only via `ApiErrorBus` / `AuthEventBus` (see A.10);
  presentation listeners in `helpers/` translate those events.
- **Never handle 401/session-expiry in an individual screen or bloc** —
  `SessionExpiryHandler` + `AuthBloc` already do it globally.
- **Prefer the typed `ApiWrapper` helpers** (`postTyped`, `getTyped`, …)
  with a `parser:` over raw `post`/`get` + hand-written `as Map` casts.
- **Pass a `CancelToken`** (cancelled in the bloc's `close()`) for any request
  that should not outlive its screen.
- **Auth token, current user and login state live in `UserSessionService`,
  and only `AuthBloc` may mutate it.** Never read/write `SharedPreferences`
  or `flutter_secure_storage` directly from a bloc or screen, and never call
  `saveSession`/`clearSession` outside `AuthBloc`.
- **Do not register a new singleton ad hoc.** Everything app-lifetime is
  registered once in `setupServiceLocator()`, following the pattern of
  `UserSessionService` / `ConnectivityService`.
- **Set `silent: true`** on a repository call whose screen shows its own error
  UI, so the global `ApiErrorListener` doesn't show a duplicate snackbar.

## B.8 Base URL — STRICT

Kept intentionally simple: **one backend, one URL, no environment switching.**
`lib/api/config.dart`'s `Config.baseUrl` is the only sanctioned place a base
URL may live. **Never hardcode a URL literal anywhere else in the app.**

- `DioClient` reads `Config.baseUrl` directly — nothing else needs to know
  the URL.
- If you later need multiple backends (dev/staging/prod), bring back an
  `Environment` enum + `--dart-define=ENV=...` resolution (this template used
  to have exactly that, in `lib/api/environment.dart`, before it was
  simplified away) rather than inventing a different mechanism.
- **Never** gate business logic on `kReleaseMode`/`kDebugMode` to decide
  which backend to hit — that conflates "environment" with "build mode".

## B.9 Native splash screen — STRICT

The native launch splash (shown before the Flutter engine paints its first
frame) is generated by the `flutter_native_splash` package from the
`flutter_native_splash:` block in `pubspec.yaml` — **never hand-edit the
generated native files directly.**

- To change the splash background color or add a logo image: edit the
  `flutter_native_splash:` block in `pubspec.yaml`, then regenerate:
  ```
  dart run flutter_native_splash:create
  ```
- Keep the `color`/`color_dark` hex values in that block in sync with
  `AppColors.primaryColor`/`primaryColorDark` if you re-theme the app.
- `main.dart` calls `FlutterNativeSplash.preserve(...)` before the DI/session
  init and `FlutterNativeSplash.remove()` right before `runApp`. **Do not
  remove this pairing** — it's what closes the white-flash gap between native
  launch and Flutter's first frame. Any new async bootstrap work must run
  between `preserve` and `remove`.
- Do not manually edit `android/app/src/main/res/drawable*/launch_background.xml`,
  `android/app/src/main/res/values*/styles.xml`, or
  `ios/Runner/Base.lproj/LaunchScreen.storyboard` — they're regenerated and
  your edits will be silently overwritten next time someone runs the
  generator.

## B.10 Testing rules

- Every bloc gets a `test/<name>_bloc_test.dart` using **`bloc_test`** +
  **`mocktail`** (no codegen, no `build_runner`).
- Assert on **transitions**, not internals: `build` / `seed` / `act` /
  `expect` / `verify`.
- Mock the repository, not `Dio`. `ApiErrorHandler`'s own mapping is already
  pinned by `test/api_error_handler_test.dart`.
- A bloc that reaches for `sl<T>()` internally cannot be tested — that's the
  practical reason for the constructor-injection rule in B.5.
- If a dev flag (A.8) changes which code path runs, the affected test group
  must **skip with an explicit reason** rather than assert the wrong thing —
  see `test/login_bloc_test.dart`.

## B.11 Naming conventions (strict)

- Files: `snake_case.dart`.
- Classes: `PascalCase`, prefixed `App` for shared widgets (`AppPrimaryButton`),
  no prefix for screens/blocs (`LoginScreen`, `LoginBloc`).
- Every screen file: `<feature>_screen.dart` → class `<Feature>Screen`.
- Every bloc file: `<feature>_bloc.dart` → class `<Feature>Bloc`, with
  `<feature>_event.dart` / `<feature>_state.dart` beside it.
- Every repository file: `<feature>_repository.dart` → class `<Feature>Repository`.
- Events: `<Feature><PastTenseVerb>` (`LoginSubmitted`, `AuthLoggedIn`).
- States: `<Feature>State`, with a `<Feature>Status` enum when it needs one.
- Route constants: `camelCase` in `Routes`/`RouteNames` (e.g. `Routes.dashboard`),
  matching a kebab-case path string (`'/dashboard'`).

## B.12 Do / Don't summary

**DO:**

- Reuse a `common_widgets/` widget whenever one fits.
- Put new endpoint constants in `config.dart`, grouped by feature.
- Extend `BaseBlocState` for every data-driven screen state.
- Wrap data-driven screen bodies in `StateWrapper<Bloc, State>`.
- Add new colors to `AppColors`, new shared decorations to `AppStyles`.
- Follow the exact `screens/<feature>/bloc/` folder shape for every new screen.
- Constructor-inject every bloc dependency.
- Register app-lifetime things in `service_locator.dart`; create screen blocs
  in the route's `BlocProvider`.
- Keep the single backend URL in `Config.baseUrl` — never hardcode a URL
  literal anywhere else.
- Regenerate the native splash via `dart run flutter_native_splash:create`
  after editing the `flutter_native_splash:` pubspec block.
- Check Part A (A.8 especially) before assuming current auth behaviour is a bug.
- Run the B.0 checklist before creating any new file, no exceptions.
- Consolidate a duplicate the moment you spot one (B.13) — don't add a third
  copy next to two that already exist.

**DON'T:**

- Don't use `Cubit`, `setState` for logic, or any non-BLoC state management.
- Don't create a second button/text-field/loader/error/empty widget that
  duplicates an existing `common_widgets/` widget.
- Don't call `ApiWrapper`, `DioClient`, `ScaffoldMessenger`,
  `SharedPreferences`, or `flutter_secure_storage` directly from a bloc or
  screen — always go through the designated layer (`Repository`,
  `CommonSnackbar`, `UserSessionService` via `AuthBloc`).
- Don't call `sl<T>()` inside a bloc.
- Don't navigate to enforce auth — fire a bloc event and let the redirect run.
- Don't add a route reachable while signed out without adding it to
  `Routes.publicRoutes`.
- Don't hardcode colors, route path strings, or endpoint path strings.
- Don't place a screen file outside `lib/screens/<feature>/`.
- Don't put a screen-specific bloc in `lib/blocs/`.
- Don't hardcode a base URL outside `Config._baseUrls`, and don't branch on
  `kReleaseMode`/`kDebugMode` to pick one.
- Don't hand-edit generated native splash files (Android `styles.xml`/
  `launch_background.xml`, iOS `LaunchScreen.storyboard`) — edit the
  pubspec block and regenerate instead.
- Don't import widgets, blocs or the router inside `lib/api/` — report through
  `ApiErrorBus`/`AuthEventBus` and let the `helpers/` listeners react.
- Don't catch 401s per-screen — session expiry is handled globally.
- Don't log request/response bodies or headers in `DioClient`, and don't
  log outside `if (kDebugMode)`.
- Don't add `build_runner`/`freezed`/`json_serializable` — this template is
  deliberately codegen-free.
- Don't silently flip or remove the dev flag in A.8 — ask first.
- Don't skip the B.0 checklist because a task "feels small."

If you are unsure where something belongs, find the closest existing
example in this codebase and copy its shape exactly. Consistency with the
existing pattern always wins over a "cleaner" one-off alternative.

## B.13 Duplicate code & UI — STRICT

There is **zero tolerance for duplication** in this codebase, of either UI or
logic. This section is the enforcement mechanism behind B.0 steps 2–3 and B.3.

- **Duplicate UI is a bug, not a style choice.** If two screens need the same
  visual element — even if today it's only used once but you can already see
  a second use coming — it belongs in `common_widgets/` (B.3, B.4), not
  copy-pasted with minor tweaks into each screen.
- **Duplicate logic is a bug.** If the same validation, parsing, formatting,
  transformation, or business rule would otherwise be written in two blocs,
  two repositories, or two screens, extract it once — into `helpers/`
  (validators, date utils) or a shared model method — and call it from both
  places. Never copy a function body to avoid an import.
- **Never clone an existing screen/bloc/repository file as a "starting
  point" for a new feature and leave it half-renamed.** A copied file must be
  fully adapted — new class names, new events/states, no leftover comments
  or logic describing the feature it was copied from. A hybrid of old and
  new is worse than either.
- **If you discover an existing duplicate while working** (two widgets, two
  helpers, or two blocs doing the same job under different names), do not
  silently add a third alongside them. Either consolidate into one and
  update every call site as part of your change, or — if that refactor is
  bigger than your current task — leave it alone and flag it to the user
  rather than making the duplication worse.
- **Before finishing any change**, search the codebase for the widget/helper
  name you just wrote (`grep -r "WidgetName"` or your IDE's find-usages).
  If something with the same shape already existed under another name, undo
  your new file and use the existing one instead.
- This rule has no exception for "it's just one screen" or "it's just a
  quick fix" — a template's entire value is that nothing in it is
  duplicated, so every future clone starts from one consistent pattern.

---

**Maintenance note:** whenever a future change alters anything described in
Part A (new dependency, new route, theme change, a new temporary hack, a
feature actually gets built), re-scan the project and update Part A to
match. Part A is only useful if it stays true.
