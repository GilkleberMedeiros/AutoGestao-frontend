# Feature Specification: Email Validation Blocking Screen

**Feature Branch**: `005-email-validation-blocking-screen`

**Created**: 2026-06-30

**Status**: Draft

**Input**: User description: "Implemente o design da tela bloqueante de validação de de email. Procure utilizar os componentes já definidos na aplicação."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Block access until email is validated (Priority: P1)

As an authenticated user whose email is not validated, I want to be redirected to a dedicated verification screen after login so that I cannot access the dashboard until my email is confirmed.

**Why this priority**: This is the core behavior of a blocking validation screen and prevents unauthorized access to protected areas.

**Independent Test**: Complete a successful login flow with a user whose email is invalid and verify that the application navigates to the verification screen instead of the dashboard.

**Acceptance Scenarios**:

1. **Given** the user logs in successfully and their email status is not validated, **When** authentication completes, **Then** the app navigates to `/verify-email` and displays the blocking verification UI.
2. **Given** the user is on the verification screen, **When** they attempt to interact with normal app navigation, **Then** the screen remains blocking and the dashboard is not shown until validation is complete.

---

### User Story 2 - Resend verification email (Priority: P2)

As a user on the verification screen, I want a clear button to resend the verification email so that I can complete validation if the first email was lost or delayed.

**Why this priority**: It improves the user's chance of completing verification without support intervention.

**Independent Test**: Verify that the screen renders a prominent "Reenviar e-mail de verificação" primary button and that it can be tapped.

**Acceptance Scenarios**:

1. **Given** the user is on the verification screen, **When** they tap the resend button, **Then** the app triggers the resend action and provides feedback (loading indicator or toast) to the user.

---

### User Story 3 - Provide clear next steps and logout option (Priority: P3)

As a user, I want to understand why I am blocked and have an option to log out if I cannot complete verification immediately.

**Why this priority**: It reduces confusion and gives users an escape path when verification is not possible at that moment.

**Independent Test**: Verify that the screen includes explanatory text, shows the user's email, and displays a secondary "Sair" or "Voltar para o login" action.

**Acceptance Scenarios**:

1. **Given** the user is on the verification screen, **When** they read the page, **Then** they see a message that the email must be validated and the email address used for login.
2. **Given** the user chooses to exit, **When** they tap the logout action, **Then** they are returned to the login screen or signed out flow.

---

### Edge Cases

- If the user has a validated email but lands on the verification screen due to a stale state, the app should detect the confirmed status and redirect to the dashboard.
- If the resend action fails, the screen should display a friendly error message and allow retrying.
- If the user closes and reopens the app while still unverified, the verification screen should remain the entry point until email validation is confirmed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST provide a dedicated route `/verify-email` for the email validation blocking screen.
- **FR-002**: The screen MUST be shown immediately after login when the authenticated user's email is not validated.
- **FR-003**: The screen MUST use existing application components where appropriate, such as `AppButton` for actions and the app's theme colors.
- **FR-004**: The screen MUST display a clear title, a descriptive message explaining that email validation is required, and the user's email address.
- **FR-005**: The screen MUST display a primary action button labeled "Reenviar e-mail de verificação" or similar.
- **FR-006**: The screen MUST provide a secondary action such as "Sair" or "Voltar para o login" to allow the user to leave the blocked flow.
- **FR-007**: The screen MUST block access to the dashboard and other protected screens until the email is validated.
- **FR-008**: The screen MUST adapt to portrait mobile layouts and remain scrollable on smaller devices.
- **FR-009**: The screen MUST render status feedback after the resend action, including success or error states.
- **FR-010**: The screen MUST preserve the app's existing typography, spacing and color conventions.

### Key Entities *(include if feature involves data)*

- **User**: Represents the authenticated person. Attributes relevant to this screen include:
  - Email
  - Email validation status (Boolean)
- **EmailValidationState**: Represents whether the user's email is validated and whether a resend operation is in progress.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The route `/verify-email` is available and navigates to the validation blocking screen.
- **SC-002**: Users with unvalidated email are redirected to the verification screen instead of the dashboard after login.
- **SC-003**: The screen renders both a primary resend button and a secondary exit/logout action.
- **SC-004**: The screen clearly displays the user's email address and the reason for blocking access.
- **SC-005**: The screen layout is usable on portrait mobile devices without horizontal overflow.
- **SC-006**: The screen reuses existing UI components from the application rather than introducing entirely new control styles.

## Assumptions

- Existing authentication and user profile services are already available and can provide the current user's email validation status.
- This feature focuses on UI design and routing; integration with the actual email validation backend may be implemented later.
- The verification screen will use the existing `AppButton` component and app theme defined in `color_scheme.dart`.
- If the user is already validated, the app will bypass this screen and proceed to the dashboard.
- No new design assets are required beyond the current app's color and typography system.
