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
