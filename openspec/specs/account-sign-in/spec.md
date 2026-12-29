# account-sign-in Specification

## Purpose

Lets the user optionally connect an account to the app, see which account is connected and disconnect it, without affecting the data stored on the device.

## Requirements

### Requirement: Account section
The system SHALL show an "Account" section on the settings screen on Android, iOS and macOS, and SHALL NOT show it on other platforms.

#### Scenario: Supported platform, signed out
- **WHEN** a signed-out user opens settings on Android, iOS or macOS
- **THEN** an empty avatar and a "Sign in" action are shown

#### Scenario: Unsupported platform
- **WHEN** the user opens settings on another platform
- **THEN** no account section is shown

### Requirement: Sign-in methods
The system SHALL open a window with the app name, a logo and the available sign-in methods when the user chooses to sign in. Google is the only method for now.

#### Scenario: Choosing to sign in
- **WHEN** a signed-out user taps "Sign in"
- **THEN** a window shows "Lexicon", a logo and a "Continue with Google" action with the Google logo

### Requirement: Sign in
The system SHALL let the user sign in with a Google account and SHALL then show that account's email, its name when the account has one, and its photo. It SHALL show an empty avatar when there is no photo or it cannot be loaded.

#### Scenario: Successful sign-in
- **WHEN** the user completes Google sign-in
- **THEN** the window closes and the account section shows the account and a "Sign out" action

#### Scenario: Cancelled
- **WHEN** the user closes the sign-in window
- **THEN** the user stays signed out and no error is shown

#### Scenario: Failure
- **WHEN** sign-in fails for a reason other than cancellation
- **THEN** the user stays signed out and is told that sign-in failed and to check the connection and try again

### Requirement: Signed-in state persists
The system SHALL remember the signed-in account across launches and SHALL NOT open any sign-in window on launch.

#### Scenario: Restart offline
- **WHEN** a signed-in user restarts the app without a connection
- **THEN** settings show the same account

#### Scenario: Never signed in
- **WHEN** a user who never signed in launches the app
- **THEN** no sign-in window appears

### Requirement: Sign out
The system SHALL let the user sign out. Signing out SHALL NOT delete or change words, settings or the API key on the device.

#### Scenario: Sign out
- **WHEN** the user signs out
- **THEN** the account section shows "Sign in" and all local data remains

### Requirement: Sign-in is optional
The system SHALL keep every feature other than the account section usable without signing in.

#### Scenario: Use without an account
- **WHEN** a signed-out user adds a word
- **THEN** it is processed and stored as before

### Requirement: Basic access only
The system SHALL request only the account's basic profile and email during sign-in.

#### Scenario: Consent screen
- **WHEN** the user signs in for the first time
- **THEN** no access to Drive or other Google data is requested
