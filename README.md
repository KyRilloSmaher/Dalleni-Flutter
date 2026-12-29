<p align="center"><img src="assets/icons/app_icon.png" width="140" alt="Dalleni icon"></p>

# Dalleni · دلّني

A community guidance platform for public services: ask questions, get answers, and find official entities, their services, fees and required documents. This is the Flutter client; the ASP.NET Core API lives in [KyRilloSmaher/Dalleni](https://github.com/KyRilloSmaher/Dalleni).

## Features

- **Accounts:** sign up, email verification, login, password reset and change, profile editing, account deletion.
- **Q&A:** feed with search and category filters, ask, edit, close and delete, answers, votes, accepted and successful marks, saved, related and similar questions.
- **Services:** official entities, service details, required documents, star ratings.
- **Explore:** search services, entities and people; top users and contributors.
- **Notifications:** in-app inbox with unread badge, push through Firebase Cloud Messaging.
- **Experience:** English and Arabic (RTL), light and dark themes.

## Stack

Flutter (≥ 3.38.1, Dart ≥ 3.10) · Riverpod 2 · Dio · SharedPreferences · Firebase Messaging

## Getting started

```bash
flutter pub get
flutter run
```

| `--dart-define` | Purpose | Default |
|---|---|---|
| `DALLENI_BASE_URL` | API root, including `/api` | `https://dalleni.tryasp.net/api` |
| `FCM_WEB_VAPID_KEY` | Web push public key | none |
| `DEVICE_PREVIEW` | `true` shows the device frame (not in release) | `false` |

For a local backend on the Android emulator use `http://10.0.2.2:5119/api`. Android blocks cleartext HTTP by default, so either serve HTTPS or allow cleartext in the debug manifest.

**Push notifications:** Android uses `android/app/google-services.json`. iOS also needs `ios/Runner/GoogleService-Info.plist` and the Push Notifications capability, which are not in the repo.

## Quality checks

```bash
flutter analyze
flutter test
```

## Project layout

```
lib/
  core/       networking, storage, theme, localization, shared widgets
  features/   one folder per feature (data / domain / presentation)
assets/       fonts, images, icons, lang/{en,ar}.json
docs/         CONTEXT.md (architecture), API.md (endpoint coverage)
```

## Known limitations

- Google sign-in opens the browser but cannot return to the app (no deep link yet).
- No real-time (SignalR) updates.
- Admin and entity-management endpoints have no UI.
- The application ID is still `com.example.dalleni`, and release builds are signed with debug keys. Change both before publishing.
- Web builds cannot upload profile images (`dart:io` file paths).

## Contributing

Humans and AI agents: read [AGENTS.md](AGENTS.md) first.
