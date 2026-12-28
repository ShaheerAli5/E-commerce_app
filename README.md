# Hive E‑commerce Offline

A minimal mobile-only Flutter e-commerce app storing everything locally with Hive. Registered users can add/list products and buy items offline. Hive data is encrypted using a key stored securely.

Run:

1. Install Flutter SDK and ensure `flutter` is on your PATH.
2. From project root run:

```bash
flutter pub get
flutter run
```

Notes:
- This demo simulates payment — no real payment gateway is integrated.
- Passwords are hashed with SHA-256 + per-user salt.

## Features

- Register or sign in to the local demonstration app.
- Add and browse locally stored product listings.
- View product information and simulated purchase flow.
- Record order information with Hive; sold listings can be marked unavailable.

## Technology stack

Flutter · Dart · Hive · Provider · flutter_secure_storage · crypto

## Code overview

- [lib/pages/](lib/pages/) — account, product and storefront pages
- [lib/models/](lib/models/) — product, user and order data classes
- [lib/services/hive_service.dart](lib/services/hive_service.dart) — local persistence

## Project scope

This is an offline demonstration, not a production marketplace. The implementation is not a security audit; use an appropriate production authentication and payments service before handling real customer data. Review the SDK constraint in [pubspec.yaml](pubspec.yaml), and validate the target-device build separately.
