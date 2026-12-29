# Project context

## What it is
Flutter client for Dalleni, a Q&A and public-services guidance platform. Backend: ASP.NET Core (github.com/KyRilloSmaher/Dalleni).

## Boot flow
`main.dart` creates `LocalStorageService` and overrides its provider → `app.dart` (`DalleniApp`) switches on `AppStartState`: loading, onboarding, auth, main.

## Main tabs
Official entities · Ask · Home feed (default) · Explore · Profile

## Networking
- Envelope: `{statusCode, succeeded, message, errorsBag, data}`. Pages: `{items, totalCount, pageNumber, pageSize, totalPages, hasNext, hasPrevious}`.
- Enums are integers. Vote type: 0 up, 1 down.
- `dioClientProvider` carries `AuthInterceptor`; the auth datasource uses its own Dio without it.
- A rejected refresh bumps `sessionExpiredProvider`, which returns the app to auth.

## Features

### account
- `presentation/screens/change_password_screen.dart`

### auth
- `data/datasources/auth_remote_data_source.dart`
- `presentation/providers/confirm_reset_code_provider.dart`
- `presentation/providers/forgot_password_provider.dart`
- `presentation/providers/login_provider.dart`
- `presentation/providers/otp_controller.dart`
- `presentation/providers/reset_password_provider.dart`
- `presentation/providers/sign_up_provider.dart`
- `presentation/screens/auth_flow_screen.dart`
- `presentation/screens/confirm_reset_code_screen.dart`
- `presentation/screens/forgot_password_screen.dart`
- `presentation/screens/login_screen.dart`
- `presentation/screens/reset_password_screen.dart`
- `presentation/screens/sign_up_screen.dart`
- `presentation/screens/verify_identity_screen.dart`

### explore
- `presentation/screens/explore_screen.dart`

### main
- `presentation/screens/main_layout_screen.dart`

### notifications
- `data/datasources/notifications_remote_data_source.dart`
- `presentation/providers/notification_controller.dart`
- `presentation/screens/notifications_screen.dart`
- `services/fcm_service.dart`

### official_entities
- `data/datasources/official_entities_remote_data_source.dart`
- `presentation/providers/official_entities_controller.dart`
- `presentation/providers/official_entity_details_controller.dart`
- `presentation/screens/official_entities_screen.dart`
- `presentation/screens/official_entity_details_screen.dart`

### onboarding
- `presentation/providers/onboarding_controller.dart`
- `presentation/screens/onboarding_screen.dart`

### profile
- `data/datasources/user_remote_data_source.dart`
- `presentation/providers/profile_controller.dart`
- `presentation/screens/edit_profile_screen.dart`
- `presentation/screens/profile_screen.dart`
- `presentation/screens/question_user_screen.dart`
- `presentation/screens/saved_questions_screen.dart`
- `presentation/screens/settings_screen.dart`

### questions
- `data/datasources/answers_remote_data_source.dart`
- `data/datasources/questions_remote_data_source.dart`
- `presentation/providers/ask_question_controller.dart`
- `presentation/providers/category_questions_controller.dart`
- `presentation/providers/home_feed_controller.dart`
- `presentation/providers/question_details_controller.dart`
- `presentation/providers/questions_providers.dart`
- `presentation/providers/saved_questions_controller.dart`
- `presentation/screens/ask_question_screen.dart`
- `presentation/screens/category_questions_screen.dart`
- `presentation/screens/home_feed_screen.dart`
- `presentation/screens/question_details_screen.dart`

### services
- `data/services_api.dart`
- `presentation/screens/service_details_screen.dart`

### users
- `data/users_api.dart`
- `presentation/screens/user_profile_screen.dart`

## Gotchas
- Some file names are misspelled (`answer_repostiory.dart`, `officail_*`, `verfiy_*`). Imports depend on them.
- `assets/images/dalleni_logo_*.png` are JPEG data with a `.png` extension.
- Analyzer still reports warnings and lint notes (mostly dead `??` and deprecations).

## UI notes
- Bottom bar (`core/widgets/custom_bottom_nav_bar.dart`): floating, visual order Home, Explore, Ask (raised), Entities, Profile. It overlaps content (`extendBody`), so tab screens need bottom padding or a `SafeArea`.
- `features/support/`: help, privacy summary, statistics. Rewards: `features/rewards/` displays `GET /rewards/me`; all rules live in the backend.
- PIN inputs size their boxes with `pinFieldWidth`.

## Feedback and motion
- Rejected writes (non-GET) open an animated dialog automatically (`ErrorFeedbackInterceptor` → `showAppError`). Don't add your own snack bar; paths that show their own error are listed in the interceptor.
- Animations: `core/widgets/animations.dart` (`FadeSlideIn`, page transition). They respect the system "disable animations" setting.
- Card style: `context.blueCard()`.
- `requiredDocuments` is free text; show it with `RequiredDocumentsList`. Reviews live in `features/services/presentation/widgets_reviews.dart`.
