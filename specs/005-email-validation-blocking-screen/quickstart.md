# Quickstart Validation Guide

1. Ensure the mobile app can reach the backend or that `UserService.me()` is mocked to return an unvalidated user.
2. Run the app with `flutter run`.
3. Sign in with a user account whose email is not validated.
4. Confirm that the app navigates to `/verify-email` instead of the dashboard.
5. Verify the verification screen displays:
   - A prominent title explaining the need for email validation.
   - The user's email address.
   - A primary button labeled "Reenviar e-mail de verificação".
   - A secondary action labeled "Sair" or "Voltar para o login".
6. Tap the resend button and verify that the UI provides feedback (success message or loader).
7. Tap the secondary logout action and verify the app returns to the login screen.
8. If the user is already validated, verify the app does not show the blocking page and instead goes to the dashboard.
