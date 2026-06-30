# Phase 1: Data Model

## Entities

### UserDto (Persistent / From Service)
Represents the user account info fetched from `UserService.me()`.
- `id`: String
- `name`: String
- `email`: String
- `phone`: String? (can be empty/null)
- `isEmailValid`: bool (status indicator)
- `isPhoneValid`: bool (status indicator)
- `profilePhoto`: String? (can be empty/null, points to custom photo URL)

## State Transitions
The User Profile Screen will have the following localized state transitions:
- `Loading`: When retrieving user info via `UserService.me()`. Renders a circular progress indicator.
- `Loaded`: Renders the profile details and validation status switch/buttons.
- `Error`: Displays an error message when user info fails to load (e.g. timeout or unauthorized).
