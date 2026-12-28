# Build your own copy

Google sign-in is tied to the application ID and the signing key, so a fork needs its own Google Cloud project. Without one, every feature except sign-in still works on Android and iOS. The macOS build also needs an Apple development team.

## 1. Choose an application ID

Pick a reverse domain name that you control, for example `io.github.yourname.lexicon`. It is the Android application ID and the Apple bundle identifier.

## 2. Create the Google Cloud project

1. Create a project in the [Google Cloud console](https://console.cloud.google.com/).
2. Open **Google Auth Platform** and set up the consent screen with the **External** audience.
3. Keep the publishing status **Testing** and add every Google account that will sign in as a test user.

No APIs have to be enabled: the app asks only for the basic profile and email.

## 3. Create the OAuth clients

Create these in **Google Auth Platform → Clients**.

| Client type     | Platform | What it needs                                |
| --------------- | -------- | -------------------------------------------- |
| Web application | Android  | only a name                                  |
| Android         | Android  | your application ID and the signing SHA-1    |
| iOS             | iOS      | your application ID as the bundle identifier |
| iOS             | macOS    | your application ID as the bundle identifier |

The Android client ID is not written anywhere in the app: Google matches it by application ID and SHA-1. The app uses the Web client ID instead.

To get the SHA-1 of the debug key:

```sh
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android
```

If there is no system Java, use the `keytool` that comes with Android Studio. On macOS it is `/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool`.

Release builds are currently signed with the debug key too. If you change that, create another Android client with the SHA-1 of your release key.

## 4. Find your Apple team ID

Sign in to Xcode with your Apple ID under **Settings → Accounts** and create a development certificate. The team ID is shown on the [membership page](https://developer.apple.com/account) of a paid account. It is also the `OU` field of the certificate:

```sh
security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject
```

## 5. Fill in `config/app.env`

Replace every value with yours. Keep the file as plain `KEY=VALUE` lines without comments, quotes or spaces, because Gradle and Xcode both read it.

| Key                               | Value                                                     |
| --------------------------------- | --------------------------------------------------------- |
| `APP_ID`                          | the application ID from step 1                            |
| `APPLE_TEAM_ID`                   | the team ID from step 4                                   |
| `GOOGLE_WEB_CLIENT_ID`            | client ID of the Web client                               |
| `GOOGLE_IOS_CLIENT_ID`            | client ID of the iOS client                               |
| `GOOGLE_IOS_REVERSED_CLIENT_ID`   | the same ID reversed: `com.googleusercontent.apps.<...>`  |
| `GOOGLE_MACOS_CLIENT_ID`          | client ID of the macOS client                             |
| `GOOGLE_MACOS_REVERSED_CLIENT_ID` | the same ID reversed: `com.googleusercontent.apps.<...>`  |

A client ID looks like `123-abc.apps.googleusercontent.com`, and its reversed form is `com.googleusercontent.apps.123-abc`. The console also shows it as the **iOS URL scheme**. OAuth client IDs are not secrets.

Then run the app as usual with `flutter run`.

## Common errors

A debug build prints the provider error to the log in a line starting with `Google sign-in:`.

| Symptom                                                          | Cause                                                                                             |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Android: the window closes after you pick an account, no message | The SHA-1 or application ID of the Android client does not match, or the Web client ID is wrong. Android reports this as a cancellation. |
| Android: sign-in fails at once                                   | `GOOGLE_WEB_CLIENT_ID` is empty.                                                                  |
| Google shows "access blocked"                                    | The account is not a test user of the consent screen.                                             |
| iOS or macOS: sign-in fails or the app closes                    | The client ID or reversed client ID is empty or belongs to another client.                        |
| macOS: "entitlements that require signing with a development certificate" | `APPLE_TEAM_ID` is empty or there is no development certificate.                         |
| macOS: `keychain error` on sign-in                               | The app is not signed by your team.                                                               |
