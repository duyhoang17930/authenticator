# System Architecture

_Last updated: 2026-08-27_

## Architecture overview

The app uses a feature-first Flutter architecture with a small shared core:

- `lib/app.dart` initializes theme state and hands control to bootstrap logic
- `lib/bootstrap.dart` decides whether to show onboarding or the main shell
- `lib/features/home/presentation/home_shell.dart` hosts the primary tab navigation
- Feature modules own their own screens, widgets, and local persistence helpers

## Major layers

### Core layer

Shared utilities that are used across the app:

- App colors, spacing, and radius constants
- App theme definitions
- Security services such as clipboard handling, PIN verification, secure storage, and vault encryption
- Shared buttons and illustrations

### Data layer

Domain-style models used by the feature modules:

- Authenticator account drafts and persisted accounts
- Password entry drafts and persisted entries
- TOTP algorithm models

### Feature layer

Feature folders keep screens, widgets, local stores, and repositories together:

- Onboarding
- App lock
- Authenticator accounts
- Password vault
- Settings
- Home shell

## Runtime flow

### Startup

1. `AuthenticatorApp` loads the saved theme mode from `SettingsLocalStore`.
2. `AppBootstrap` determines whether onboarding is complete.
3. The app either shows onboarding or the `HomeShell`.

### Onboarding

1. The welcome and protection screens introduce the app.
2. `PinSetupScreen` collects and confirms a 6-digit PIN.
3. `FaceIdSetupScreen` records whether biometrics should be enabled.
4. The onboarding result is saved and the app proceeds to the main shell.

### Home shell

- `HomeShell` maintains the current tab index.
- It loads authenticator accounts and password entries independently.
- It persists changes through the feature repositories.
- It keeps a shared TOTP second ticker alive for authenticator cards.

## Security and storage flow

### Clipboard security

Clipboard-sensitive interactions use a shared service rather than direct clipboard writes in the screen code.

- OTP code copies use `ClipboardClearSlot.otp`
- Password and username copies use `ClipboardClearSlot.password`
- OTP and password clipboard timeouts come from `SettingsLocalStore`
- A timer clears the clipboard only if the copied value is still present at expiry

### Preference storage

`SettingsLocalStore` persists local preferences for:

- Theme mode
- Apple Watch flag
- Auto-lock timeout
- OTP clipboard timeout
- Password clipboard timeout
- Selected app icon

### Secure state

- PIN verification uses secure storage services
- Biometrics state is tracked through onboarding storage
- Sensitive account setup-key access is gated through a PIN verification dialog

## Key user journeys

### Copy OTP code

1. User opens an authenticator card menu or copy button.
2. The current OTP is generated and formatted.
3. The code is copied through `ClipboardSecurityService`.
4. The OTP clipboard timeout determines when the clipboard is cleared.

### Copy password or username

1. User opens a password entry or generator.
2. The value is copied through `ClipboardSecurityService`.
3. The password clipboard timeout determines when the clipboard is cleared.

### Update security preferences

1. User opens Settings.
2. The App security screen shows PIN, biometrics, auto-lock, OTP clipboard timeout, and password clipboard timeout.
3. The user selects a new timeout.
4. The setting is persisted and the screen refreshes from the latest snapshot.

## Test architecture

- `test/app_test.dart` verifies onboarding, PIN setup progression, and home-shell tab navigation
- Tests use mocked shared preferences so startup state is deterministic
- Widget helpers scroll controls into view before tapping to avoid layout flakiness

## Implementation notes

- State is intentionally local and explicit in feature screens
- Long-lived business logic stays in services and repositories
- Security-sensitive copy flows are centralized so clipboard policy changes happen in one place
