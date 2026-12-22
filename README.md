<p align="center">
  <img src=".github/assets/banner.svg" alt="Authenticator: one-time codes and passwords, encrypted and kept on your phone" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Storage-on_device-10B981?style=flat-square" alt="Storage on device">
  <img src="https://img.shields.io/badge/Backup-encrypted-0F766E?style=flat-square" alt="Backup encrypted">
</p>

<p align="center">
  <a href="#preview">Screens</a> ·
  <a href="#features">Features</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#project-structure">Structure</a> ·
  <a href="docs/system-architecture.md">Architecture</a>
</p>

<p align="center">
  <img src="https://skillicons.dev/icons?i=flutter,dart" alt="Built with flutter, dart">
</p>

**Authenticator** is a local-first Flutter app for two-factor codes and saved passwords. Everything stays on the
device, behind a PIN or biometrics.

<a id="preview"></a>

## 🔐 From setup to daily use

These Flutter screens use demo accounts and disposable sample codes.

<table>
  <tr>
    <td align="center" width="20%"><a href=".github/assets/welcome.png"><img src=".github/assets/welcome.png" alt="Welcome" width="170"></a></td>
    <td align="center" width="20%"><a href=".github/assets/pin.png"><img src=".github/assets/pin.png" alt="PIN setup" width="170"></a></td>
    <td align="center" width="20%"><a href=".github/assets/accounts.png"><img src=".github/assets/accounts.png" alt="One-time codes" width="170"></a></td>
    <td align="center" width="20%"><a href=".github/assets/generator.png"><img src=".github/assets/generator.png" alt="Password generator" width="170"></a></td>
    <td align="center" width="20%"><a href=".github/assets/settings.png"><img src=".github/assets/settings.png" alt="Vault settings" width="170"></a></td>
  </tr>
  <tr>
    <td align="center"><sub><b>Welcome</b></sub></td>
    <td align="center"><sub><b>PIN setup</b></sub></td>
    <td align="center"><sub><b>One-time codes</b></sub></td>
    <td align="center"><sub><b>Password generator</b></sub></td>
    <td align="center"><sub><b>Vault settings</b></sub></td>
  </tr>
</table>

<a id="features"></a>

## ✨ Features

| | |
| --- | --- |
| 🔢 **One-time codes** | Add TOTP accounts by QR code or setup key |
| 🔑 **Passwords** | Save logins and generate strong passwords |
| 🔒 **App lock** | 6-digit PIN, optional biometrics and auto-lock |
| 💾 **Backup** | Export and restore an encrypted file protected by your passphrase |
| 📋 **Safe clipboard** | Copied codes clear after 30 seconds and passwords after 60, both adjustable |
| 📖 **2FA guides** | Step-by-step help for turning on 2FA on popular services |

## 🧭 Everyday flow

```mermaid
flowchart LR
  A["Unlock with PIN<br/>or biometrics"] --> B["Open your vault"]
  B --> C["Copy a one-time code"]
  B --> D["Find a saved password"]
  B --> E["Export an encrypted backup"]
```

<a id="getting-started"></a>

## 🚀 Getting started

```bash
flutter pub get
flutter run
```

```bash
flutter analyze
flutter test
```

<a id="project-structure"></a>

## 🏗️ Project structure

| Path | Contents |
| --- | --- |
| `lib/core/` | Theme, shared widgets and security services |
| `lib/data/` | Account and password models |
| `lib/services/` | TOTP, Base32, `otpauth://` parsing and password generation |
| `lib/features/` | Onboarding, app lock, accounts, passwords, help and settings |

## 📚 Documentation

[Overview](docs/project-overview-pdr.md) ·
[Architecture](docs/system-architecture.md) ·
[Codebase summary](docs/codebase-summary.md) ·
[Roadmap](docs/project-roadmap.md)
