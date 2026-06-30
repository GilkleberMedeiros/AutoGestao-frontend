# Phase 0: Research

## Decision
Use a dedicated, full-screen route (`/verify-email`) to display the email validation blocking UI. The screen will be implemented as a Flutter widget in `lib/screens/` and will reuse the existing `AppButton` component for both primary and secondary actions. Iconography will use `FontAwesomeIcons` from the already installed `font_awesome_flutter` dependency.

## Rationale
- A dedicated route makes the blocking behavior explicit and easier to manage from navigation logic.
- Reusing `AppButton` ensures visual consistency with the rest of the app and avoids introducing new button styles.
- Using the current app theme (`color_scheme.dart`) and `flutter_screenutil` maintains responsiveness and matches existing styling conventions.
- The UX is consistent with the requirement to block dashboard access until email verification is complete.

## Alternatives considered
- **Modal dialog or bottom sheet**: Rejected because the feature must block access to the app more permanently than a dismissible overlay.
- **Adding a verification step inside the dashboard**: Rejected because it would not satisfy the requirement for a dedicated blocking page and would complicate route-level access control.
- **Creating a new custom button widget**: Rejected because `AppButton` already covers the required primary/secondary action patterns and keeps component reuse high.

## Design references
- Design assets found in `/telas/Email Validation Block Page.jpg`
- Design assets found in `/telas/Email Validation Block Page.svg`

## Notes
- No external contract definition is needed; this is an internal UI/flow feature within the existing mobile app.
