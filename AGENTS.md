# Agent guide

Read this and [docs/CONTEXT.md](docs/CONTEXT.md) before opening source files. Endpoint status is in [docs/API.md](docs/API.md).

## Commands
```bash
flutter pub get
flutter analyze        # must report no errors
flutter test
dart format lib test
```

## Rules
- State: Riverpod 2 (`Notifier`, `FutureProvider.autoDispose`). No code generation.
- HTTP: new calls go through `ApiClient` (`core/network/api_client.dart`). It unwraps the envelope and throws `ApiException`. Older features use datasource + repository; keep their style when editing them.
- Errors shown to people: `errorText(error)`. One-off actions: `runAction(...)`; destructive ones: `confirmDialog(...)`.
- Loading / error / data: `AsyncView`.
- Strings: `context.l10n.translate('key')`; add the key to **both** `assets/lang/en.json` and `ar.json`.
- Colours and type: `Theme.of(context)` or `context.dalleniColors`. No hard-coded hex in widgets.
- RTL: use directional alignment and padding.
- Never log tokens, passwords or auth bodies.
- The backend source is the contract (`Dalleni.Domin/Helpers/APIROUTES.cs`); its `api_documentation.md` is outdated.

## Where to change things
| Task | Start at |
|---|---|
| App start, login state | `core/app/app_entry_controller.dart` |
| Token refresh, session expiry | `core/network/interceptors/auth_interceptor.dart` |
| Base URL | `core/constants/app_constants.dart` |
| Theme | `core/theme/dalleni_theme.dart` |
| Bottom tabs | `features/main/presentation/screens/main_layout_screen.dart` |
| Push | `features/notifications/services/fcm_service.dart` |

## Keep docs current
When you add a feature, route or convention, update `docs/CONTEXT.md` and `docs/API.md` in the same change.
