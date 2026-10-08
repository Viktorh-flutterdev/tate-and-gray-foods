# Tate&Gray Foods

A food ordering app built with Flutter and Firebase, with a built-in wallet, secure auth, and a Bloc-driven architecture.

## Features

**Authentication**
- Email/password sign-up and login, with an international phone number field (country picker)
- Verification screen: enter a 6-digit code, or click the Firebase email link (whichever comes first)
- Forgot password flow
- Opt-in fingerprint / Face ID / device PIN unlock on app launch
- Session expires automatically when the app is updated
- Routing driven by a single `AuthBloc` and `AuthWrapper`

**Wallet**
- Add Money flow with atomic Firestore transactions, so balances can't be overwritten by concurrent updates
- Live balance on Home and Account
- Transaction history

**App**
- Home with menu images (cached), promo banner, QR scanner
- Nearby restaurants, order history, account/profile (editable name)
- Offline-safe app start: a bad connection never hangs the splash screen

## Tech stack

Flutter · Dart · flutter_bloc · equatable · Firebase Auth · Cloud Firestore · local_auth · shared_preferences · package_info_plus · cached_network_image · intl_phone_field · pin_code_fields · mobile_scanner · google_fonts

## Getting started

1. Clone the repo and run `flutter pub get`.
2. Create a Firebase project, then enable **Email/Password** sign-in and create a **Cloud Firestore** database.
3. Generate your own Firebase config (the config files are intentionally not committed):
```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
```
4. Add these Firestore security rules:
```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
       match /transactions/{transactionId} {
         allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
         allow read: if request.auth != null && request.auth.uid == resource.data.userId;
         allow update, delete: if false;
       }
     }
   }
```
5. Run `flutter run`. The first time you open Transaction History, the debug console prints a link to create a required Firestore composite index (`userId` + `createdAt`). Open it and click **Create Index**.

## What's simulated

- **OTP codes** are generated and stored in Firestore, and printed to the debug console instead of being sent by SMS/email.
- **The wallet** moves no real money. Add Money simulates a payment, then updates the balance.

## Project structure

```
lib/
├── blocs/auth/     # AuthBloc, events, states, AuthService, BiometricService
├── models/         # AppUser, AppTransaction, Restaurant
├── screen/         # all screens
├── utilities/      # theme (colors, text styles)
└── widget/         # reusable widgets (AppLogo, CustomTextField, AuthWrapper, ...)
```

## Roadmap

- Restaurants and menu stored in Firestore, with photos
- Location-based Nearby screen
- Cart, checkout, and real order history
- Notifications
- Unit, Bloc, and widget tests
