# Feature Specification: Login Screen

**Feature Branch**: `003-login-screen`

**Created**: 2026-06-20

**Status**: Draft

**Input**: User description: "Eu preciso que você implemente a tela de login da aplicação. Essa tela conta inputs para email e senha. Valide-os da mesma forma como fez na tela de registro."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - User Authentication (Priority: P1)

An existing user wants to log into their AutoGestão account using their email and password so they can access their dashboard and manage their projects.

**Why this priority**: Without login, returning users cannot access the application's core functionality.

**Independent Test**: Can be tested by entering a valid registered email and password, submitting the form, and confirming that the application authenticates the user and navigates to the authenticated state (e.g., Home or Dashboard).

**Acceptance Scenarios**:

1. **Given** the user is on the login screen, **When** they fill in valid email and password credentials and submit the form, **Then** they are authenticated and redirected to the application's main dashboard.
2. **Given** the user is filling out the form, **When** they input an invalid email format or a password shorter than 8 characters, **Then** clear error messages are displayed under the respective fields preventing submission.
3. **Given** the form is filled, **When** they submit with incorrect credentials, **Then** an appropriate error message is displayed indicating the login failure.

---

### Edge Cases

- What happens if the user loses network connection during the login request?
- How does the system handle multiple failed login attempts?
- What happens if the backend service is temporarily unavailable?

## Requirements *(mandatory)*

### Functional Requirements

**Login Form UI**
- **FR-001**: The app MUST display a login form containing fields for Email and Password.
- **FR-002**: The UI MUST utilize existing UI components (e.g., from `lib/widgets/inputs.dart`) and the defined color palette (`AppColors` or `colorScheme`).

**Form Validation**
- **FR-003**: The system MUST validate that the Email follows a standard valid email format.
- **FR-004**: The system MUST validate that the Password contains at least 8 characters.

**Service Integration**
- **FR-005**: Upon successful form validation, the screen MUST call the authentication service to log the user in.
- **FR-006**: The app MUST display a loading state while the login request is processing.
- **FR-007**: The app MUST display clear error feedback if the authentication fails or throws an exception.

### Key Entities

- **UserCredentials**: Transient data structure holding the user's login input (email, password).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Validation rules (Email, Password) correctly identify invalid formats before attempting authentication.
- **SC-002**: The screen successfully integrates with the authentication service, properly handling successful logins and errors.
- **SC-003**: The UI uses the project's standard components and colors seamlessly.

## Assumptions

- Navigation: After a successful login, the user is navigated to the main dashboard.
- Validation logic will mirror the implementation used in the Registration screen.
- Responsive design focuses on smartphones and tablets in portrait mode.
