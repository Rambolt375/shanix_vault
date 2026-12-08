# Shanix Vault

Shanix Vault is a Flutter personal-finance app for recording income and expenses, checking a running balance, and reviewing spending trends. It is designed to store its data locally on the device; it does not require an account or a network connection.

> **Project status:** The dashboard, transaction recording, and spending analytics are implemented. The Wishlist tab is currently a placeholder and does not yet provide working wishlist functionality.

## Features

- **Transaction dashboard:** View the current balance and transaction history.
- **Income and expense records:** Add a title, type, category, and amount. Expenses reduce the balance; income increases it.
- **Delete transactions:** Swipe a transaction to remove it. Its amount is reversed from the balance.
- **Spending analytics:** Review this month's expense total, average monthly spending, spending by category, and monthly expense history.
- **Reset local data:** Clear transaction records and reset the balance from Settings. Resetting is irreversible.
- **Indonesian rupiah display:** Amounts are shown with the `Rp` prefix and periods as thousands separators.

## Screens

The app's bottom navigation contains:

1. **Dashboard** — balance, transaction history, and the control for adding a transaction.
2. **Analytics** — monthly spending summaries and category/month breakdowns. Pull down or tap refresh to reload.
3. **Wishlist** — visible in the navigation, but not yet functional.

## Data and privacy

Transaction records are stored in a local SQLite database named `vault_db.db`. The running balance is stored separately using `shared_preferences`. No remote service, account, or cloud synchronization is configured in this project.

Uninstalling the app or clearing its application data may remove locally stored records. There is currently no export, backup, or restore feature. The Settings reset action deletes all transactions and sets the saved balance to zero.

## Requirements

- Flutter SDK with a Dart SDK satisfying the constraint in [`pubspec.yaml`](pubspec.yaml) (Dart `^3.13.7`).
- A supported mobile development toolchain:
  - Android Studio/Android SDK for Android.
  - Xcode on macOS for iOS.

The repository includes Flutter-generated platform folders for other targets, but desktop and web support have not been verified. In particular, the app's SQLite storage uses `sqflite`; check that the database plugin is supported and configured for a target before attempting to run the app there.

## Run locally

```bash
git clone https://github.com/YOUR_USERNAME/shanix_vault.git
cd shanix_vault
flutter pub get
flutter run
```

Replace `YOUR_USERNAME` with the GitHub account or organization that hosts the repository.

To select a connected device or emulator:

```bash
flutter devices
flutter run -d <device-id>
```

Android and iOS builds require their respective platform toolchains. On macOS, launch an iOS Simulator or connect an iOS device before running `flutter run`.

## Build

Build a debug Android APK:

```bash
flutter build apk --debug
```

For local release-mode checks:

```bash
flutter build apk --release
```

The Android Gradle configuration currently uses the debug signing configuration for release builds and retains the template application ID `com.example.shanix_vault`. Before publishing or distributing an Android release, set a unique application ID and configure a production signing key. Never commit signing keys or credentials to the repository.

## Tests and analysis

Run static analysis and widget tests with:

```bash
flutter analyze
flutter test
```

The current widget test is still Flutter's starter counter smoke test and does not cover Shanix Vault functionality.

## Project structure

```text
lib/
  main.dart                    App entry point and bottom navigation
  models/
    transaction.dart           Transaction data model
  pages/
    home.dart                  Dashboard and transaction entry/history
    analytic.dart              Spending summaries
    wishlist.dart              Work-in-progress Wishlist tab
    setting.dart               Local database reset
  services/
    database_service.dart      SQLite operations and saved balance
assets/
  icon/                        App icon assets
test/
  widget_test.dart              Starter Flutter widget test
```

## Dependencies

- [`sqflite`](https://pub.dev/packages/sqflite) and [`path`](https://pub.dev/packages/path) — local SQLite storage and database path handling.
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — persisted running balance.
- [`intl`](https://pub.dev/packages/intl) — transaction date formatting.
- Flutter Material and Cupertino icon packages.

## Before publishing

- Replace the Android template application ID and configure release signing.
- Implement and test Wishlist functionality.
- Replace the starter widget test with tests for the app's actual workflows.
- Add a `LICENSE` file if you intend to grant others permission to use, modify, or distribute this project. No license is currently specified.
