# Authenticator Build Plan

This plan has been split into smaller phase files so the work can be executed in manageable passes.

## Phase files

1. [Phase 01 — Foundation](plan/phase-01-foundation.md) — Project setup, design system, architecture, routing, localization, and shared UI rules.
2. [Phase 02 — Onboarding](plan/phase-02-onboarding.md) — Welcome flow, PIN setup, Face ID setup, and onboarding transitions.
3. [Phase 03 — Security](plan/phase-03-security.md) — Database/encryption architecture, app lock, privacy protections, and security settings.
4. [Phase 04 — Authenticator](plan/phase-04-authenticator.md) — Authenticator account flows, QR/manual enrollment, TOTP, list behavior, and search.
5. [Phase 05 — Password Vault](plan/phase-05-password-vault.md) — Encrypted password vault flows, templates, add form, generator, list, and details.
6. [Phase 06 — Settings](plan/phase-06-settings.md) — Settings screens, grouped cards, theme, icons, help, and external-link behavior.
7. [Phase 07 — Advanced](plan/phase-07-advanced.md) — Cloud sync, premium architecture, Pro screen, Apple Watch, and advanced export/sync UI.
8. [Phase 08 — QA & Release](plan/phase-08-qa-and-release.md) — Accessibility, permissions, tests, performance, build/release checks, and acceptance criteria.

## How to use

1. Start here for the global brief and final product rules.
2. Implement the phase files in order.
3. Keep the detailed per-phase requirements in the linked files as the source of truth for that phase.

---

build a complete production-quality Flutter application inspired by the provided reference screenshots of an Authenticator application.

The application must reproduce the supplied UI references extremely closely while implementing the actual functionality behind the interface.

This is NOT a static UI mockup.

The final result must be a fully runnable Flutter project with real:

* TOTP two-factor authentication
* QR-code account enrollment
* Manual authenticator account enrollment
* TOTP countdown timers
* OTP copying
* Secure account storage
* Password manager / vault
* Password generator
* PIN protection
* Face ID / biometric protection
* Local encrypted persistence
* Search
* Settings
* Theme control
* Optional secure iCloud synchronization architecture
* Premium subscription architecture
* Optional Apple Watch companion integration

IMPORTANT:

The reference application contains a Browser tab.

DO NOT IMPLEMENT THE BROWSER.

LANGUAGE IN APPLICATION IS ENGLISH (TRANSFER FROM VIETNAMESE).

DO NOT create:

* an embedded browser;
* a WebView;
* a browser feature;
* browser history;
* browser bookmarks;
* browser autofill UI;
* a Browser tab in the bottom navigation.

The final bottom navigation must contain ONLY:

1. Accounts
2. Passwords
3. Settings

The app should visually prioritize iOS because all supplied screenshots are from iPhone.

Android should still compile and work for functionality where possible, but visual pixel matching should target iOS first.

---

# 1. MAIN OBJECTIVE

Create a Flutter application named:

`Authenticator`

Suggested package name:

```text
com.example.authenticator
```

Minimum goals:

* Flutter stable channel
* Dart 3+
* iOS 17+ as the primary target
* Android supported where reasonable
* Null safety
* Clean architecture
* No unnecessary third-party dependencies
* No Firebase
* No third-party server required
* No account registration required
* Authenticator functionality must work completely offline
* Password data must remain encrypted locally
* TOTP secret keys must never be transmitted to an external server
* Application must compile without fake placeholder imports
* Major buttons must actually work
* Navigation must be complete
* Loading, empty, success, error, and permission states must exist
* Project must contain README documentation
* Project must contain automated tests for security-critical algorithms

Default visible language:

```text
Vietnamese
```

Secondary localization:

```text
English
```

All visible strings must be placed into localization files rather than hardcoded throughout widgets.

---

# 121. IMPLEMENTATION ORDER

Build the project in this exact order to reduce broken intermediate states.

### Phase 1 — Foundation

1. Create Flutter project.
2. Configure Riverpod.
3. Configure GoRouter.
4. Build design tokens.
5. Configure localization.
6. Build reusable buttons/cards/navigation.
7. Create root application shell.

### Phase 2 — Onboarding

8. Build onboarding page 1.
9. Build onboarding page 2.
10. Build custom PIN keypad.
11. Build Face ID setup.
12. Persist onboarding state.

### Phase 3 — Security

13. Secure storage service.
14. Master encryption key.
15. Encryption service.
16. App PIN verifier.
17. Biometric service.
18. App lock.
19. Privacy overlay.

### Phase 4 — Authenticator

20. Base32 decoder.
21. TOTP algorithm.
22. RFC tests.
23. otpauth URI parser.
24. database repository.
25. QR scanner.
26. manual account form.
27. empty state.
28. populated account cards.
29. countdown.
30. copy behavior.
31. edit/delete.

### Phase 5 — Password Vault

32. encrypted password database.
33. password empty state.
34. provider catalog.
35. template selection.
36. add password form.
37. password generator.
38. password list.
39. details.
40. edit/delete.

### Phase 6 — Settings

41. settings UI.
42. theme.
43. app security.
44. help.
45. external links.
46. review request.
47. app icon architecture.

### Phase 7 — Advanced

48. CloudKit bridge.
49. premium purchase architecture.
50. Apple Watch bridge/target.

### Phase 8 — QA

51. unit tests.
52. widget tests.
53. analyzer.
54. simulator build.
55. visual screenshot comparison.
56. final UI refinements.
57. README.

---

# 123. IMPORTANT PRODUCT BEHAVIOR

This application is fundamentally a SECURITY APPLICATION.

Correctness is more important than decorative animation.

Prioritize in this order:

```text
1. Secret safety
2. TOTP correctness
3. Password encryption
4. Reliable app lock
5. Data integrity
6. UI fidelity
7. Animation polish
```

Do not sacrifice security for visual matching.

---

# 124. IMPORTANT EXCLUSIONS

DO NOT implement any of these:

```text
Built-in browser
Browser tab
WebView
Browser history
Private browser
Bookmarks
Internal website viewer
Autofill browser overlay
VPN
Password interception
Keyboard monitoring
Screen scraping
Remote analytics of vault contents
Remote storage of plaintext secrets
```

External links must use the operating system's browser.

---

# 125. FINAL OUTPUT EXPECTATION

Do not merely explain how the app could be built.

ACTUALLY BUILD IT.

Generate:

```text
complete Flutter source code
pubspec.yaml
assets
localizations
database layer
security services
TOTP implementation
QR scanner
password vault
settings
tests
iOS platform code where necessary
README
```

Whenever you encounter a missing design detail that is not visible in the supplied screenshots:

1. infer it from the existing visual system;
2. maintain visual consistency;
3. prefer iOS interaction conventions;
4. keep UX minimal;
5. avoid inventing unnecessary screens.

Whenever a platform-specific feature cannot be implemented entirely in Dart:

use a small, well-isolated platform channel.

Examples:

```text
CloudKit
alternate app icons
advanced WatchConnectivity
watchOS companion
```

Do not rewrite the whole app in Swift.

Flutter remains the primary application architecture.

---

# 126. FINAL CODING INSTRUCTION

Start by inspecting the supplied reference screenshots carefully.

Then create the complete project structure.

Do not ask me to manually create every file.

Do not respond with only pseudocode.

Do not stop after creating the UI.

Do not leave the core TOTP or encrypted vault implementation as TODOs.

Run the analyzer and tests after implementation.

Fix errors you introduce.

For visual assets that are not directly available, reproduce them using clean original SVGs, Flutter drawing primitives, gradients, or CustomPainter while preserving the same overall visual language.

The final result should feel like a polished iOS Authenticator product implemented with Flutter rather than a generic Flutter demo.

The reference screenshots are the primary visual source of truth.

The functional scope described in this prompt is the primary engineering source of truth.

And once again:

**DO NOT IMPLEMENT THE BROWSER TAB OR ANY INTERNAL BROWSER FEATURE.**
