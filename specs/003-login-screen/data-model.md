# Phase 1: Data Model

## Entities

### UserCredentials (Transient)
Used purely within the `LoginScreen` state before submission.
- `email`: String (validated via email format)
- `password`: String (validated, min 8 chars)

## State Transitions
- `Idle`: Waiting for user input.
- `Loading`: When `AuthService.login` is called. Form fields and buttons are disabled.
- `Success`: Re-routes to Dashboard/Home.
- `Error`: Displays validation errors or service-level errors (e.g., incorrect credentials).
