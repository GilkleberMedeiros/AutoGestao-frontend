# Data Model: User Registration Screen

## Entities

### UserRegistrationFormState (Transient UI State)

This is a logical entity representing the state held by the UI form before submission.

**Fields:**
- `name` (String): Must be >= 3 characters.
- `email` (String): Must be a valid email address.
- `phone` (String, optional/required per form): Must be a valid Brazilian phone format (via `all_validations_br`).
- `password` (String): Must be >= 8 characters.
- `confirmPassword` (String): Must perfectly match `password`.

**State Transitions:**
- **Initial**: All fields empty.
- **Validating**: User attempts submission or blurs field; constraints are checked.
- **Submitting**: Form is valid, `AuthService.register` is called. UI shows loading state.
- **Success**: `AuthService` completes without error. User is navigated away.
- **Error**: `AuthService` throws exception. Error message displayed on screen.

## Relationships

- Relies on `AuthService` (singleton/injected) to perform the final business logic and network call.
