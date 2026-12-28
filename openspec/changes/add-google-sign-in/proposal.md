# Proposal

## Why

Users will sync their data between their own devices through Google Drive. That needs a Google account connected to the app, and other sign-in providers must stay possible without changing blocs or use cases.

## What Changes

- Add an "Account" section to Settings: sign in through a window listing the sign-in methods (Google for now), see the signed-in account with its photo, sign out.
- Remember the signed-in account across launches, including offline.
- Signing in stays optional. Every existing feature works without an account.
- Introduce a provider-neutral authentication interface; Google is its first implementation.
- Keep the application ID, OAuth client IDs and Apple team ID in one build configuration file, so anyone can build the app with their own.
- Add `docs/build_your_own.md`: how to build a fork with your own Google Cloud project.
- **BREAKING**: change the application ID from `com.example.lexicon` to `io.github.myjupyter.lexicon` on Android, iOS and macOS. The new build installs as a separate app, so local words and the API key of the old build do not carry over.

## Capabilities

### New Capabilities

- `account-sign-in`: connecting, remembering and disconnecting the user's account.

### Modified Capabilities

None.

## Impact

- Code: `lib/domain/models/`, `lib/data/services/auth/`, `lib/data/repositories/`, `lib/ui/auth/`, the settings screen, `lib/config/`, `lib/ui/lexicon_app.dart`.
- New dependency: `google_sign_in`.
- Build configuration: new `config/app.env`.
- Platform files: Gradle, Info.plist, macOS entitlements, Xcode projects.
- External: a Google Cloud project with a consent screen and OAuth clients.

## Out of Scope

- Google Drive access, its permissions and data sync.
- Web, Windows and Linux sign-in.
- Publishing the consent screen, brand verification and store release.
- Sign in with Apple.
