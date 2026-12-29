# Backend endpoint coverage

Paths are relative to `/api`. Source of truth: backend `APIROUTES.cs`.

## Integrated
| Area | Endpoints |
|---|---|
| Auth | login, sign-up, logout, refresh-token, confirm-email, resend-confirmation-email, send/resend-reset-code, confirm-reset-password-code, reset-password, change-password, google-login (launch only) |
| Users | me, {id}, search, top-users, top-contributors, update-profile, update-profile-image, {id}/delete |
| Questions | list, {id}, create, update, delete, search, close, reopen, {id}/related, similars, user/questions, user/{id}/questions |
| Answers | create, by question, by user, update, delete, accept, unaccept, mark successful/unsuccessful, delete mark |
| Votes | question, answer, remove, my voted questions and answers |
| Saved | list, add, remove |
| Tags and categories | tags, tags/{id}/questions, categories, categories/{id}/questions |
| Official entities | list, {id}, search, verified |
| Services | list, {id}, search, official-entity/{id} |
| Ratings | by service, create, update, delete |
| Notifications and devices | my-notifications, unread-count, mark-as-read, register-device, deactivate-device |
| Rewards | me |

## Also integrated
Feed `?sort=`, notifications mark-all-read and tap-to-open (`answers/{id}`), accepted-answer previews, tags search, categories and services by category, user stats and rewards, my reviews (`ratings/user-ratings`, `ratings/{id}`, `ratings/service/{id}/user-rate`), account restore, entity and service management, member invitations, admin actions, `v1/lookups/entity-roles`.

## Not called, on purpose
- `questions/{id}/accept-answer`: duplicate of the answers route
- `auth/google-signin`: web redirect flow; the app uses google-login
- Other `v1/lookups/*`: the app's enums are fixed
- SignalR hub `/hubs/notifications`: real-time updates are not implemented

Routes declared in `APIROUTES.cs` without a controller action (member lists, tag editing, entity stats, rating restore) cannot be called.
