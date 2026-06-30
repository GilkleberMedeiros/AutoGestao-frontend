# Phase 1: Data Model

## Entities

### UserDto (Fetched from service)
Represents the authenticated user as returned by `UserService.me()`.
- `email`: String
- `isEmailValid`: bool

### EmailValidationScreenState (Local UI state)
Represents the screen's interaction state.
- `isLoading`: bool — when the resend action is in progress.
- `notificationMessage`: String? — success feedback after resend or validation status updates.
- `errorMessage`: String? — error feedback when resend fails.
- `userEmail`: String — the email displayed on the verification screen.
- `isAlreadyValidated`: bool — used to redirect immediately if the user is already verified.

## State Transitions
- `Idle`: The screen is shown with instructions, the user's email, and action buttons.
- `ResendLoading`: The resend verification email action is in progress, disabling the button and showing a loading indicator.
- `ResendSuccess`: A success message is displayed after the verification email is resent.
- `ResendError`: An error message is displayed if the resend request fails.
- `Validated`: The screen redirects to the dashboard if the user is already validated or becomes validated.
- `Logout`: The user chooses the secondary action and is returned to the login flow.
