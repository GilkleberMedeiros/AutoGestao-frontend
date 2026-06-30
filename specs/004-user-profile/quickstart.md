# Quickstart Validation Guide

1. Start the application locally: `flutter run`
2. Authenticate or navigate directly to the route `/profile`.
3. Verify that the User Profile Screen loads.
4. Verify that:
   - The user's name, email, and phone are displayed correctly.
   - If no profile photo exists, the default picture `assets/pictures/default-profile-picture.png` is shown as a circular avatar of 150x150 pixels.
   - Validation switches ("Sim" or "Não") and "Validar" buttons are visible.
   - The layout uses the dark theme (`#04112D` background) and correctly aligns elements.
5. Press the "Editar" or "Excluir" buttons to verify they trigger interactive stubs (e.g. snackbars).
