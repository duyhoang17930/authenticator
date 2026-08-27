# Code Standards

_Last updated: 2026-08-27_

## Repository structure

- `lib/core/` for shared constants, theming, reusable widgets, and security services
- `lib/data/` for shared data models
- `lib/features/<feature>/` for feature-specific data, screens, widgets, and local stores
- `test/` for widget and integration-style coverage

## Naming conventions

- Files use `kebab-case.dart`
- Classes use `PascalCase`
- Methods, fields, and variables use `camelCase`
- Private helpers begin with `_`
- Feature widgets should keep domain-specific names, such as `PasswordEntryDetailsScreen` or `SettingsLocalStore`

## UI and layout standards

- Prefer `SingleChildScrollView` plus `ConstrainedBox` for long form-style screens
- Keep a consistent max content width for tablet-friendly layouts
- Use shared spacing and color constants instead of hard-coded values
- Use snackbars for lightweight success and error feedback

## State and async standards

- Load persisted state in `initState` and guard `setState` with `mounted`
- Use `unawaited(...)` for fire-and-forget startup loads
- Prefer local `StatefulWidget` state for screen-level interactions
- Rebuild persisted snapshots after settings changes when the screen depends on them

## Security standards

- Route all clipboard writes through `ClipboardSecurityService`
- Use slot-based clipboard clearing so OTP and password timers do not interfere
- Clear clipboard contents only if the stored text still matches the copied value
- Keep secrets in secure storage or encrypted repositories, not in widget state longer than necessary
- Use distinct settings keys for OTP and password clipboard timeouts

## Error handling standards

- Catch expected local-storage and review failures where the UI can continue safely
- Show user-facing messages when an action cannot be completed
- Prefer graceful fallback states over hard failures in startup and settings flows

## Testing standards

- Initialize widget tests with `SharedPreferences.setMockInitialValues({})`
- Use `pumpAndSettle()` around navigation and animated transitions
- Make tap helpers scroll targets into view before tapping
- Stub app callbacks with simple async lambdas when the test only verifies navigation or layout
- Keep tests focused on user-visible flows rather than implementation internals

## Documentation standards

- Keep architecture and PDR docs in sync with implemented feature slices
- Document defaults, timeouts, and security behavior explicitly when they affect user data
- Update examples when flow names or screen labels change

## Current slice notes

- OTP clipboard timeout defaults to 30 seconds
- Password clipboard timeout defaults to 60 seconds
- Copy actions use the shared clipboard security service from authenticator cards, password details, and password generator flows
- Widget tests cover onboarding progression and home-shell tab switching without relying on persisted state
