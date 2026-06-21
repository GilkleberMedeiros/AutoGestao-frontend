# Quickstart Validation Guide

1. Start the backend API locally or ensure staging API is reachable.
2. Run the application: `flutter run`
3. Navigate to the Login Screen.
4. Input an invalid email (e.g. `invalid_email`) and observe the validation error.
5. Input a password shorter than 8 characters and verify the validation error.
6. Input a valid email and incorrect password; verify the error message is displayed from `AuthService` (e.g. invalid credentials).
7. Input valid credentials and press the Login button; verify successful navigation to the home/dashboard screen.
