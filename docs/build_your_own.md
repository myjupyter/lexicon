# Build your own copy

Google sign-in is tied to the application ID and the signing key, so a fork needs its own Google Cloud project. Without one, every feature except sign-in still works on Android and iOS. The macOS build also needs an Apple development team.

## 1. Choose an application ID

The owner of this repository keeps the `APP_ID` already in `config/app.env` and continues with step 2. A fork chooses its own:

Pick a reverse domain name that you control, for example `io.github.yourname.lexicon`. It is the Android application ID and the Apple bundle identifier.

## 2. Set up Google Cloud

Follow [google_cloud_setup.md](google_cloud_setup.md) to create the project and the OAuth clients.

## 3. Find your Apple team ID

Skip this step if you build only for Android.

Sign in to Xcode with your Apple ID under **Settings → Accounts** and create a development certificate. The team ID is shown on the [membership page](https://developer.apple.com/account) of a paid account. It is also the `OU` field of the certificate:

```sh
security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject
```

## 4. Fill in `config/app.env`

Replace every value with yours. Keep the file as plain `KEY=VALUE` lines without comments, quotes or spaces, because Gradle and Xcode both read it. The file is tracked by git.

| Key             | Value                            |
| --------------- | -------------------------------- |
| `APP_ID`        | the application ID from step 1   |
| `APPLE_TEAM_ID` | the team ID from step 3          |
| `GOOGLE_*`      | see [google_cloud_setup.md](google_cloud_setup.md#4-put-the-ids-into-the-project) |

## 5. Create the macOS provisioning profile

Only for macOS. The command line does not create the profile itself:

1. Open `macos/Runner.xcworkspace` in Xcode.
2. Select the **Runner** target and open **Signing & Capabilities**.
3. Check **Automatically manage signing** and choose your team.
4. Build once with `Cmd+B`.

Xcode may write `DEVELOPMENT_TEAM` into `macos/Runner.xcodeproj/project.pbxproj`. Remove those lines before committing, otherwise they override `config/app.env`.

## 6. Run

Run `flutter run`. To check sign-in, see [google_cloud_setup.md](google_cloud_setup.md#5-check).

## Common errors

Sign-in errors are listed in [google_cloud_setup.md](google_cloud_setup.md#common-errors).

| Symptom                                                                   | Cause                                                    |
| ------------------------------------------------------------------------- | -------------------------------------------------------- |
| macOS: "entitlements that require signing with a development certificate" | `APPLE_TEAM_ID` is empty or there is no certificate.     |
| macOS: `No profiles for '...' were found`                                 | Do step 5.                                               |
| macOS: `keychain error` on sign-in                                        | The app is not signed by your team.                      |
