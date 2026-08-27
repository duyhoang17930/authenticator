# Codebase Summary

_Last updated: 2026-08-27_

## Current state assessment

This repository is a Flutter authenticator and password-vault app with three main product areas:

- Onboarding and app lock setup
- Authenticator account management
- Password vault management and settings

The current slice completes the Settings tab. The app now supports encrypted backup and restore, PIN changes from App security, in-app support and legal screens, Apple Watch companion-prep preferences, and visible iOS app icon switching alongside the existing clipboard security preferences.

## Repository snapshot

Source compaction was generated from `repomix-output.xml` over:

- `lib/**/*`
- `test/**/*`
- `pubspec.yaml`

Repomix reported:

- 60 files packed
- 53,334 tokens
- 268,263 characters

## High-level structure

- `lib/core/`
  - Shared constants, theme, widgets, and security services
- `lib/data/`
  - Draft and persisted data models for authenticators and passwords
- `lib/features/`
  - Feature modules for onboarding, app lock, home shell, authenticator, passwords, and settings
- `test/`
  - Widget coverage for onboarding and home-shell flows plus backup restore service coverage

## Product flow overview

1. `AuthenticatorApp` loads the saved theme mode and boots the app.
2. `AppBootstrap` decides whether to show onboarding or the main shell.
3. `HomeShell` hosts the Accounts, Passwords, and Settings tabs.
4. Authenticator and password actions persist locally and use clipboard security timeouts when copying sensitive values.
5. Settings can export or restore the vault with a passphrase-protected backup blob and refresh the live home data afterward.

## Security model notes

- PIN and biometric state are handled during onboarding and security settings.
- Sensitive copy actions use `ClipboardSecurityService` instead of calling the clipboard directly from UI code.
- OTP and password clipboard behavior are configured independently in `SettingsLocalStore`.
- Copy actions only clear the clipboard when the current clipboard content still matches the copied value.
- Backups include the stored PIN verifier and biometric preference, but the exported payload is encrypted before it leaves the app.

## Documentation gaps and recommendations

- Add API docs only if a public contract or schema becomes stable enough to warrant it.
- Keep the architecture and standards docs aligned with the current local-first storage approach.
- Expand the backup UX later if the product moves from copyable text toward file-based import and export.

## Metrics

- Documentation baseline established for the current slice
- Core docs created or refreshed: 4
- Source compaction coverage: 60 application files across `lib/` and `test/`

## Related docs

- `docs/project-overview-pdr.md`
- `docs/code-standards.md`
- `docs/system-architecture.md`
