# Tasks

## 1. Build configuration and application ID

- [x] 1.1 Add `config/app.env` and read it in Gradle and in the iOS and macOS `.xcconfig` files; verify a test value of `APP_ID` changes the built app's ID on all three platforms
- [x] 1.2 Set the ID to `io.github.myjupyter.lexicon`, including the Android `namespace`, `MainActivity` package and Apple test targets; verify no `com.example` remains under `android/`, `ios/`, `macos/` and the app launches on each platform
- [x] 1.3 Run `flutter analyze` and `flutter test`, then commit

## 2. Google Cloud and platform setup

- [x] 2.1 (Manual, project owner) Create the Google Cloud project, a consent screen in Testing with test users, and Web, Android (debug SHA-1), iOS and macOS OAuth clients; put the client IDs and team ID in `config/app.env` and verify no value needed is empty
- [x] 2.2 Add `google_sign_in`, the `Info.plist` entries, the macOS keychain entitlement and the generated Android web client ID resource; verify the app builds on all three platforms
- [x] 2.3 Verify with a temporary call that sign-in succeeds on macOS, iOS and Android; remove the call; if Android does not pick up the web client ID, pass it with `--dart-define-from-file` and update design.md; stop and report if macOS cannot work
- [x] 2.4 Write `docs/build_your_own.md` for forks (own Google Cloud project, consent screen, clients, SHA-1, test users, `config/app.env`, common errors) and link it from `README.md`; verify every key of `config/app.env` is explained
- [x] 2.5 Run `flutter analyze` and `flutter test`, then commit

## 3. Authentication layer

- [x] 3.1 Add `AuthAccount`, `AuthException` and `AuthGateway` in `lib/domain/models/`; verify `flutter analyze` is clean
- [x] 3.2 Add `GoogleAuth` and the unsupported gateway in `lib/data/services/auth/`; verify unit tests cover error mapping
- [x] 3.3 Add `AuthRepository` and a fake gateway in `testing/`; verify tests cover sign-in, cancel, failure, sign-out and reading the stored account
- [x] 3.4 Run `flutter analyze` and `flutter test`, then commit

## 4. Account section

- [x] 4.1 Add `AccountBloc` in `lib/ui/auth/view_models/`; verify bloc tests cover each scenario of the spec
- [x] 4.2 Add the Material 3 account section to Settings and wire `config/` and `lexicon_app.dart`; verify widget tests for signed out, signed in and unsupported
- [x] 4.3 Run `flutter analyze` and `flutter test`, then commit

## 5. Integration check

- [ ] 5.1 On Android, iOS and macOS verify sign in, restart offline, sign out, cancel, and that words and the API key survive sign-out

## 6. Account photo and sign-in window

- [x] 6.1 Keep the photo URL in `AuthAccount` and show the photo or an empty avatar in the account section; verify tests cover storing it and showing the avatar
- [x] 6.2 Replace the "Sign in with Google" row with "Sign in", which opens a window with the logo, "Lexicon" and the sign-in methods; verify widget tests cover success, cancel, failure and reopening
- [x] 6.3 Run `flutter analyze` and `flutter test`, then commit
- [x] 6.4 Label the Google button "Continue with Google" and add the Google logo; verify widget tests, `flutter analyze` and `flutter test` pass, then commit
