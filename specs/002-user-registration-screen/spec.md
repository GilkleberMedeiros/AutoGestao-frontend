# Feature Specification: User Registration Screen

**Feature Branch**: `002-user-registration-screen`

**Created**: 2026-06-19

**Status**: Draft

**Input**: User description: "Preciso que você implemente a tela de registro. o service AuthService já está implementado e pronto para servir essa tela. Use os componentes já definidos se necessário. Use as cores de colorScheme ou AppColors. Valide os inputs do usuário. O que você deve validar: - Nome de usuário tem ao menos três letras; - Email parece um email valido; - Senha e confirmar senha são iguais; - Senha tem ao menos 8 caracteres; - Telefone parece um telefone válido; Na pasta ./telas você encrontará p design da tela de registro no formato .svg."

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Account Creation (Priority: P1)

A new user wants to create an account on the AutoGestão app so they can access the platform's features (client management, projects, financial dashboard). They must provide their details and pass validation checks to register successfully.

**Why this priority**: Account creation is the prerequisite for all other application features.

**Independent Test**: Can be fully tested by filling out the registration form with valid data, submitting, and verifying that the user is successfully registered (via the AuthService) and redirected.

**Acceptance Scenarios**:

1. **Given** the user is on the registration screen, **When** they fill in all fields with valid data and tap the register button, **Then** their account is created and they are redirected to the next appropriate screen (e.g., login or home).
2. **Given** the user is filling out the form, **When** they input an invalid email, a name with fewer than 3 characters, a password shorter than 8 characters, or an invalid phone number, **Then** clear error messages are displayed under the respective fields and the form cannot be submitted.
3. **Given** the user has filled in a password, **When** they type a different password in the "Confirm Password" field, **Then** a validation error is shown indicating the passwords do not match.
4. **Given** the form is filled with valid data, **When** the user taps the register button and the service encounters an error (e.g., email already exists), **Then** an appropriate error message is displayed to the user.

---

### Edge Cases

- What happens if the user loses network connection during the registration request?
- How should the phone number be formatted visually (masking)?
- What happens if the API returns an unexpected error format?

---

## Requirements *(mandatory)*

### Functional Requirements

**Registration Form UI**
- **FR-001**: The app MUST display a registration form containing fields for Name, Email, Phone Number, Password, and Confirm Password.
- **FR-002**: The UI MUST adhere to the design provided in `telas/Registro.svg`.
- **FR-003**: The screen MUST utilize existing UI components (e.g., from `lib/widgets/inputs.dart`) and the defined color palette (`AppColors` or `colorScheme`).

**Form Validation**
- **FR-004**: The system MUST validate that the Name contains at least 3 characters.
- **FR-005**: The system MUST validate that the Email follows a standard valid email format.
- **FR-006**: The system MUST validate that the Phone Number is in a valid format.
- **FR-007**: The system MUST validate that the Password contains at least 8 characters.
- **FR-008**: The system MUST validate that the Password and Confirm Password fields match exactly.

**Service Integration**
- **FR-009**: Upon successful form validation, the screen MUST call the existing `AuthService.register` method.
- **FR-010**: The app MUST display a loading state while the registration request is processing.
- **FR-011**: The app MUST display clear error feedback if the `AuthService` throws an exception.

### Key Entities

- **UserRegistrationData**: Transient data structure holding the user's input before submission (name, email, phone, password).

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of the specified validation rules (Name, Email, Password, Confirm Password, Phone) correctly block submission of invalid data.
- **SC-002**: The screen successfully integrates with `AuthService` and handles both success (201 Created) and failure responses.
- **SC-003**: The UI visually matches the aesthetic direction of the provided SVG design, using the project's standard components and colors.
- **SC-004**: Users receive immediate, helpful feedback for validation errors without needing to submit the form to see them (or immediately upon submission attempt).

---

## Assumptions

- Navigation: After a successful registration, the user is navigated back to the login screen or directly into the app (exact flow is standard for the app).
- Validation libraries `all_validations_br` and `form_validator` are already available and should be used to implement the validation logic.
- Responsive design focuses on smartphones and tablets in portrait mode, adhering to the project's constitution.
- Phone number validation will focus on Brazilian phone formats given the app's context (`all_validations_br`).
