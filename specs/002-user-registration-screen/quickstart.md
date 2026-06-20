# Quickstart Validation Guide: User Registration Screen

This guide outlines how to manually validate the User Registration Screen implementation.

## Prerequisites

1. Ensure all dependencies are fetched (`flutter pub get`).
2. Have an emulator or physical device running (Android/iOS).
3. Start the application (`flutter run`).

## Validation Scenarios

### Scenario 1: Form Validation Rules
1. Navigate to the Registration Screen.
2. Tap "Register" without filling anything.
   - **Expected Outcome**: All required fields show validation error messages.
3. Enter `ab` in the Name field.
   - **Expected Outcome**: Validation error stating the name must be at least 3 characters.
4. Enter an invalid email (e.g., `test@`).
   - **Expected Outcome**: Validation error stating the email is invalid.
5. Enter a password with 5 characters and a non-matching confirm password.
   - **Expected Outcome**: Password field shows length error; Confirm Password field shows "does not match" error.
6. Enter an invalid phone number.
   - **Expected Outcome**: Phone validation error.

### Scenario 2: Successful Registration
1. Fill all fields with valid data.
2. Tap "Register".
   - **Expected Outcome**: A loading indicator appears. If successful, you are navigated to the Login or Home screen.

### Scenario 3: Service Error Handling
1. Modify the backend or use an already registered email to force a 400 response.
2. Fill the form and tap "Register".
   - **Expected Outcome**: An error message (e.g., SnackBar or dialog) is displayed on the screen with the backend's error message.
