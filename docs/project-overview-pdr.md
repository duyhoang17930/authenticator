# Project Overview and PDR

_Last updated: 2026-08-27_

## Project overview

Authenticator is a local-first Flutter app for managing one-time-password accounts and saved passwords. The current implementation emphasizes secure on-device storage, app locking, onboarding, encrypted backup restore, and a tab-based home shell for Accounts, Passwords, and Settings.

## Product goals

- Make two-factor authentication and password storage easy to access on mobile
- Protect sensitive data with onboarding PIN setup and app locking
- Reduce clipboard exposure for copied OTPs and passwords
- Keep the UI simple enough for first-time users to understand quickly

## Current slice scope

The approved slice covers:

- Encrypted vault backup and restore from Settings
- PIN creation and replacement from App security
- Support and legal surfaces inside Settings
- Home and settings test coverage for the completed flows

## Functional requirements

### Onboarding

- Show the welcome and protection intro screens before PIN setup
- Allow users to create a 6-digit PIN or skip PIN creation
- Allow users to opt into biometrics after PIN setup

### Security settings

- Allow users to create or change the app PIN from Settings
- Persist separate clipboard timeouts for OTP content and password content
- Default OTP clipboard timeout to 30 seconds
- Default password clipboard timeout to 60 seconds
- Allow the user to set each clipboard timeout to 0 for no automatic clearing
- Keep auto-lock timeout separate from clipboard timeout preferences

### Backup and restore

- Export authenticator accounts, password entries, selected settings, biometric preference, and PIN verifier into an encrypted backup blob
- Protect backups with a user-provided passphrase
- Restore a backup onto the current device without requiring external services

### Clipboard behavior

- Copy OTP codes through the shared clipboard security service
- Copy authenticator setup keys only after the access dialog allows it
- Copy usernames and passwords through the same shared security service
- Clear the clipboard only if the copied value is still present when the timeout expires

### Settings information

- Show in-app Terms of use and Privacy policy screens
- Let the user copy a support summary without exposing secrets
- Expose app icon selection on iOS when alternate icons are configured

### Home navigation

- Keep the Accounts, Passwords, and Settings tabs accessible from the floating bottom navigation
- Preserve the onboarding-to-home path after successful setup

## Non-functional requirements

- Sensitive values must not remain in the clipboard longer than necessary
- Local preference reads and writes must remain fast and resilient
- Backup export and restore should fail gracefully on bad input or wrong passphrases
- Widget tests should be deterministic and should not depend on device state
- UI updates should preserve the existing responsive layout and scroll behavior

## Acceptance criteria

- Encrypted backup export can be created from the Settings tab
- An exported backup can be restored with the correct passphrase
- App security allows the user to create or change a PIN
- OTP and password clipboard timeouts are visible in App security settings
- Copy actions in authenticator and password screens respect the selected timeout
- Onboarding can advance from welcome to PIN setup without flakes in widget tests
- Home shell tab switching is covered by widget tests and remains stable
- Shared preferences are mocked in tests so onboarding and settings state start cleanly

## Constraints and dependencies

- Flutter UI stack with Material widgets
- `shared_preferences` for local settings
- `flutter_secure_storage` for protected PIN and verification state
- `cryptography` for vault, backup, and OTP-related services
- `mobile_scanner`, `url_launcher`, and `in_app_review` for related user flows

## Version history

- 2026-08-27: completed the settings implementation slice with backup, PIN management, and support/legal flows

## Open questions

- Should encrypted backup eventually move from copyable text to file-based export and import?
- How should future companion-device support consume the Apple Watch readiness setting?
