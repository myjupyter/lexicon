# Google Cloud setup

How to get the OAuth client IDs for Google sign-in and put them into the project.

The project owner does this once. People who install a ready build do nothing. Building and signing are described in [build_your_own.md](build_your_own.md).

## How it works

Google needs to know which app is asking the user to sign in. You register the app once in a Google Cloud project and get **OAuth client IDs**, which are built into the app. A user just taps **Sign in with Google**.

```
you:  Google Cloud project -> client IDs -> built into the app
user: installs the app     -> signs in with their own Google account
```

| Term               | Meaning                                                                                          |
| ------------------ | ------------------------------------------------------------------------------------------------ |
| Google Cloud project | The container for your app's settings, clients and quotas.                                     |
| Consent screen     | The Google page where the user allows the app to see their account.                              |
| OAuth client       | A registration of the app for one platform.                                                      |
| Client ID          | The public name of that registration.                                                            |
| Application ID     | The name of the app on the device (`APP_ID`). Android calls it package name, Apple bundle ID.    |
| SHA-1              | A fingerprint of the key that signs an Android build.                                            |

You can set up one platform only. For iOS you need the project, the consent screen and the iOS client; leave the other keys empty and add them later. Sign-in does not work on a platform whose keys are empty.

## What you will end up with

| Client  | Used by       | What you copy                 |
| ------- | ------------- | ----------------------------- |
| Web     | Android       | Client ID                     |
| Android | Android       | nothing                       |
| iOS     | iOS and macOS | Client ID and iOS URL scheme  |

## 1. Create a project

1. Open the [Google Cloud console](https://console.cloud.google.com/).
2. Click the project selector at the top left (it shows the name of the current project), then **New project**. The [direct link](https://console.cloud.google.com/projectcreate) works too.
3. Name it, for example `Lexicon`, and click **Create**.
4. Switch to the new project in the project selector.

No APIs have to be enabled and no billing account is needed for sign-in.

## 2. Configure the consent screen

Open **Google Auth Platform** and click **Get started**. The wizard has four steps, and **External** appears only on the second:

1. **App Information**: app name `Lexicon` and your email as the user support email.
2. **Audience**: **External**.
3. **Contact Information**: your email.
4. **Finish**: accept the policy and click **Create**.

Then open **Audience** in the left menu. Under **Test users**, click **Add users** and add every Google account that will sign in. Leave the publishing status **Testing**.

## 3. Create the clients

Open **Clients** in the left menu and click **Create client** once for each client below. The application ID is the value of `APP_ID` in `config/app.env`.

### Web client

| Field            | Value           |
| ---------------- | --------------- |
| Application type | Web application |
| Name             | `Lexicon Web`   |

Leave the origins and redirect URIs empty. Copy the **Client ID**. The app does not need the client secret: never add it to the repository.

### Android client

| Field                         | Value                   |
| ----------------------------- | ----------------------- |
| Application type              | Android                 |
| Name                          | `Lexicon Android`       |
| Package name                  | the application ID      |
| SHA-1 certificate fingerprint | SHA-1 of your debug key |

Get the SHA-1 with the `keytool` that comes with Android Studio (on macOS):

```sh
"/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool" -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android
```

Every computer has its own debug key. To build on another computer, add another Android client with its SHA-1.

### iOS client

| Field            | Value                                 |
| ---------------- | ------------------------------------- |
| Application type | iOS                                   |
| Name             | `Lexicon Apple`                       |
| Bundle ID        | the application ID                    |
| Team ID          | the value of `APPLE_TEAM_ID`, if asked |

Leave **App Store ID** empty. Copy the **Client ID** and the **iOS URL scheme**. The same client serves macOS, because the bundle identifier is the same.

## 4. Put the IDs into the project

Edit `config/app.env`:

| Key                               | Value                      |
| --------------------------------- | -------------------------- |
| `GOOGLE_WEB_CLIENT_ID`            | Web client, Client ID      |
| `GOOGLE_IOS_CLIENT_ID`            | iOS client, Client ID      |
| `GOOGLE_IOS_REVERSED_CLIENT_ID`   | iOS client, iOS URL scheme |
| `GOOGLE_MACOS_CLIENT_ID`          | iOS client, Client ID      |
| `GOOGLE_MACOS_REVERSED_CLIENT_ID` | iOS client, iOS URL scheme |

A client ID looks like `123-abc.apps.googleusercontent.com`. Its URL scheme is the reverse: `com.googleusercontent.apps.123-abc`.

Write plain `KEY=VALUE` lines without quotes, spaces or comments. The file is tracked by git, so the values are published with your next commit. Client IDs are not secrets.

## 5. Check

1. Stop the app and run it again with `flutter run`: hot reload does not pick up these values.
2. Open **Settings**, tap **Sign in**, then **Continue with Google**.
3. Pick a test user account. The account section shows your email.

## Common errors

A debug build prints the provider error to the log in a line starting with `Google sign-in:`.

| Symptom                                                           | Cause                                                                                                   |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| Android: the window closes after you pick an account, no message  | The SHA-1 or package name of the Android client does not match, or the Web client ID is wrong.           |
| Android: sign-in fails at once                                    | `GOOGLE_WEB_CLIENT_ID` is empty.                                                                        |
| Google shows "access blocked"                                     | The account is not a test user.                                                                         |
| iOS or macOS: sign-in fails                                       | The client ID or URL scheme is empty or belongs to another client.                                       |

## Questions and answers

**Do users need their own Google Cloud project?**
No. Only the owner of a build does: you, or the author of a fork.

**Is the client ID secret?**
No. It is inside every build and can be extracted from it. Someone could put your iOS client ID into their own build and use your quota; Android prevents this, because the client is bound to your signing key.

**What must never be committed?**
The client secret, signing keys (`*.jks`, `*.keystore`, `key.properties`, `.p12`), Gemini API keys and access or refresh tokens.

**I already have a project, for example the one AI Studio created for a Gemini key. Can I use it?**
Yes. A separate project is tidier: settings and quotas do not mix, and deleting one does not affect the other. Moving later means creating new clients and replacing every ID.

**What is the App Store ID?**
The number an app gets in App Store Connect. Leave the field empty until the app is published.

**Do I have to know my users in advance?**
Only while the publishing status is **Testing**: at most 100 test users that you add yourself. To let anyone sign in, open **Audience** and click **Publish app**.

**What else does publishing need?**

- To show your app name and logo on the consent screen: brand verification, with a home page and a privacy policy.
- Google Play re-signs the app, so add an Android client with the SHA-1 of the Play signing key.
- The App Store may require an alternative such as Sign in with Apple when an app offers Google sign-in (guideline 4.8).

**Can I change the application ID later?**
Not after the app is in a store. Before that you can, but you need new clients, and devices treat the result as a different app without the old data.

**Can the client ID be changed in a ready build?**
No. It is set when the app is built.

**Does it cost money?**
Sign-in does not need a billing account.

## Later: Google Drive

Sync is not implemented yet. These notes are for when it is. The figures are from December 2026, so check the [Drive API limits](https://developers.google.com/workspace/drive/api/guides/limits) before relying on them.

- Each user stores data in their own Drive, using their own storage space.
- Request quotas belong to the project: 1,000,000 quota units per minute for all users together and 325,000 for one user. Sign-in does not use them.
- Without a billing account nothing is charged: requests over the limit are rejected and have to be retried later. Raising the limits needs a billing account.
- While the status is **Testing**, access to Drive expires after 7 days and the user has to sign in again.
- The hidden app folder (`drive.appdata`) is separate for every project, so data is not visible after switching to another project.

## Further reading

Basics:

- [Using OAuth 2.0 to access Google APIs](https://developers.google.com/identity/protocols/oauth2): the overview, including when tokens expire.
- [OAuth 2.0 policies](https://developers.google.com/identity/protocols/oauth2/policies): what is allowed and what is not.
- [OAuth 2.0 for mobile and desktop apps](https://developers.google.com/identity/protocols/oauth2/native-app)

The Flutter package:

- [google_sign_in](https://pub.dev/packages/google_sign_in)
- [Android setup](https://pub.dev/packages/google_sign_in_android)
- [iOS and macOS setup](https://pub.dev/packages/google_sign_in_ios)

For Drive sync later:

- [Choosing Drive API scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth)
- [Drive API limits](https://developers.google.com/workspace/drive/api/guides/limits)
- [Google Workspace API pricing](https://developers.google.com/workspace/guides/quota-pricing)
- [rclone: making your own client ID](https://rclone.org/drive/#making-your-own-client-id): how another open-source project explains this.
