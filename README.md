# Seja Um Herói (Be The Hero)

Flutter app connecting people with ONG (non-governmental organization)
fundraising cases: browse cases, open the details, contact the ONG by email
or WhatsApp, and save favorites. Originally built in August 2020; revived and
modernized in December 2026 for the portfolio, keeping the original UI,
Portuguese copy, and Firebase backend.

## Two modes, one app

The app talks to one of two backends behind the same service interfaces
(`lib/services/`), so screens never call Firebase directly:

- **Firebase mode** — the original backend: Firebase Auth (email/password)
  plus Cloud Firestore. Login/register use real accounts.
- **Demo mode** — no account and no network: seeded fictional ONGs/cases
  (clearly fictional contact data, `*.example.org` emails), likes persisted
  locally in `shared_preferences`, and nothing written to Firestore. A
  "Modo demo — dados fictícios" banner is shown while in demo mode, and it
  can be exited from the sign-out button or Settings ("Sair do modo demo").

Enter demo mode from the **"Entrar em modo demo"** button on the login
screen, or force it at run/build time (handy for screenshots and portfolio
demos):

```sh
flutter run --dart-define=DEMO_MODE=true
```

If Firebase initialization fails (for example, missing iOS config), the app
does not crash: the login screen shows a clear message and demo mode remains
available.

## Stack

- Flutter 3.50 / Dart 3.14 (null safety)
- Firebase Auth + Cloud Firestore (`firebase_core`, `firebase_auth`,
  `cloud_firestore`)
- `shared_preferences` for font/theme preferences and demo likes
- `url_launcher` for email/WhatsApp contact actions
- `font_awesome_flutter`, `intl`, `email_validator`

## Architecture

```
lib/
  main.dart                 Firebase init (with demo fallback) + app shell
  models/                   Case, Ong (Firestore mapping)
  services/
    app_mode.dart           AppMode, AppUser, launch routing rules
    auth_service.dart       AuthService interface
    cases_repository.dart   CasesRepository interface
    firebase_services.dart  Firebase Auth + Firestore implementations
    demo_services.dart      Demo auth + seeded demo data
    app_services.dart       Holds both backends, picks per session
  pages/                    Splash, Login, Register, Home, ListLiked,
                            Details, Settings (original 2020 screens)
  resources/                Colors, font/theme preferences
  widgets/                  Case card, alerts, demo banner
test/                       Unit + widget tests (no live Firebase needed)
```

### Firestore schema (preserved from 2020)

| Collection           | Fields                                             |
| -------------------- | -------------------------------------------------- |
| `cases`              | `title`, `description`, `valor`, `ong` (doc id)    |
| `ongs`               | `name`, `email`, `whatsapp`, `city`, `state`       |
| `user`               | `name`, `email` (document id = Auth uid)           |
| `user_case_relation` | `user`, `case`, `liked`, `lastAccessed`            |

## Getting started

```sh
flutter pub get
flutter run            # Firebase mode (login/register) + demo button
flutter run --dart-define=DEMO_MODE=true   # straight into demo mode
```

### Firebase setup (real mode)

Android already ships the original `android/app/google-services.json`
(applicationId `com.example.SejaUmHeroi`, unchanged so it keeps matching).
Before relying on real mode, confirm in the
[Firebase console](https://console.firebase.google.com/):

1. The 2020 Firebase project still exists and you still have access to it.
2. **Authentication → Sign-in method**: Email/Password is enabled.
3. **Firestore Database**: the `cases` and `ongs` collections still exist
   with data, and the security rules allow signed-in users to read
   `cases`/`ongs` and read/write their own `user` and
   `user_case_relation` documents. Strict rules are fine: sign-up does not
   query Firestore before authenticating (duplicate emails are rejected by
   Firebase Auth itself), so `user` list access can stay denied.
4. **iOS**: download `GoogleService-Info.plist` for the iOS app from the
   console and add it to `ios/Runner/` in Xcode (it was never committed).
   Until then, iOS runs with demo mode available and Firebase login
   disabled with an explanatory message.

No new Firebase config values or secrets are committed by this revival; the
only config file in the repo is the original 2020 `google-services.json`.

## Tests and CI

```sh
flutter analyze
flutter test
```

Tests cover model/Firestore mapping, launch mode selection, the demo
repository (seed data, like/unlike local persistence), Firebase timestamp
parsing, sign-up error mapping, and a widget test that enters demo mode from the login screen.
GitHub Actions (`.github/workflows/flutter-ci.yml`) runs
`flutter analyze` + `flutter test` on every pull request.

## History

- **August 2020** — original Flutter app (pre-null-safety Dart, Firebase
  Auth/Firestore), three commits.
- **December 2026** — revival: current Flutter/Dart with null safety,
  current Firebase packages, modern Android build (Kotlin DSL, Gradle 9.5,
  AGP 9.3, Kotlin 2.4), iOS deployment target 15, service-layer refactor,
  demo mode alongside Firebase, tests, CI, and this README. UI, screens,
  Portuguese copy, colors, and Firestore collection/field names preserved.
