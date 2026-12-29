# Design

## Context

No backend, no authentication code yet. `docs/arch_guide.md` applies: domain declares interfaces, `data/services/` implements them, repositories are the source of truth, `config/` wires them. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:** blocs and use cases never see the provider SDK or tokens; a second provider or a desktop flow is a new implementation of one interface.

**Non-Goals:** access tokens, scopes, authorized HTTP clients.

## Decisions

### Layers

```
AccountBloc --> AuthRepository --> AuthGateway <-- GoogleAuth
(ui/auth)       (data/repositories) (domain/models) (data/services/auth)
```

```dart
abstract interface class AuthGateway {
  bool get isSupported;
  Future<AuthAccount> signIn();
  Future<void> signOut();
}
```

`AuthAccount` holds id, email, an optional name and an optional photo URL. Errors are a sealed `AuthException`: `SignInCancelled`, `SignInFailed`. No use case: the bloc uses the repository directly.

`google_sign_in` 7 has no network error code, so there is no separate offline error.

### The repository remembers the account

`AuthRepository` stores `AuthAccount` in `SharedPreferencesAsync` and reads it on launch. The provider is not called on launch.

Alternative: the SDK's lightweight authentication on launch. Rejected for now: it may show UI and depends on the platform. Drive will need it to obtain tokens; the gateway grows then.

### Sign-in window and photo

The window uses the existing adaptive modal and the `AccountBloc` of the settings screen. It shows the Flutter logo until the app has its own.

The photo is loaded from its URL and not stored on the device, so an empty avatar is shown offline. A disk cache would need another dependency.

### Package

`google_sign_in` ^7 covers Android, iOS and macOS. Alternative `flutter_appauth`: a browser flow with no native account picker.

### Authorization comes later

Drive access will add `hasAccess` / `requestAccess` with a domain enum, not scope strings, and a token interface private to `data/`.

### Configuration

One committed file, `config/app.env`, holds everything a builder must replace:

```
APP_ID=io.github.myjupyter.lexicon
APPLE_TEAM_ID=
GOOGLE_WEB_CLIENT_ID=
GOOGLE_IOS_CLIENT_ID=
GOOGLE_IOS_REVERSED_CLIENT_ID=
GOOGLE_MACOS_CLIENT_ID=
GOOGLE_MACOS_REVERSED_CLIENT_ID=
```

- Gradle reads it as properties: it sets `applicationId` and generates the `default_web_client_id` string resource. `namespace` and the Kotlin package stay fixed, since they are not the app's identity.
- Xcode includes it from the `.xcconfig` files. Bundle identifiers and the team come from these variables, so the project files must not override them. `Info.plist` refers to them for `GIDClientID` and the URL scheme.
- Dart needs no IDs, so `flutter run` works without extra flags.

The file is plain `KEY=VALUE` lines with no comments or quotes, so both tools can read it. OAuth client IDs are not secrets.

Alternative: `--dart-define-from-file` with IDs passed to `initialize`. It needs a flag on every build and does not reach the native files by itself. Use it only if the Android resource is not picked up (task 2.3).

Alternative: client IDs entered at runtime. Rejected: Android clients are bound to the application ID and signing key, and Apple URL schemes are fixed at build time.

### Unsupported platforms

`config/` supplies a gateway with `isSupported == false`, so UI code has no platform checks.

## Risks / Trade-offs

- [macOS needs keychain sharing, which may require a signing team] → verify first (task 2.3); if it cannot work, stop and revisit the scope.
- [A fork keeps the committed client IDs and uses this project's quota] → Android rejects a different signing key; `docs/build_your_own.md` tells builders to replace the file, which is required but not enforceable on Apple platforms.
- [Android reports a wrong signing SHA-1 or client ID as cancellation] → log the provider error in debug builds and list this in the setup document.
- [A revoked grant still shows as signed in] → acceptable while nothing uses the account; handle with Drive.
- [The new application ID orphans data of installed test builds] → accepted, the app is unpublished.

## Migration Plan

Uninstall old builds after installing the new one. Rollback is reverting the commits.
