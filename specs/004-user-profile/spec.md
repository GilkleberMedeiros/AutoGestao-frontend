# Feature Specification: User Profile Screen

**Feature Branch**: `004-user-profile`

**Created**: 2026-06-25

**Status**: Draft

**Input**: User description: "Eu preciso que você implemente o design da tela de perfil de usuário. Na pasta ./telas pesquise por "User Profile" e você deve achar os documentos com o design da tela em .jpg e .svg. Implemente apenas os designs da tela e conecte a tela no roteamento. Para a imagem placeholder de perfil do usuário, use a imagem localizada em ./assets/pictures/default-profile-picture.png. Registre a imagem nos assets da aplicação antes de usa-lá. Escalone a imagem para o tamanho correto."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - View User Profile Information (Priority: P1)

As an authenticated user, I want to view my profile information (name, email, phone number, and profile picture) so that I can see the details registered in my account.

**Why this priority**: It is the core function of the profile screen, displaying user-specific information.

**Independent Test**: Can be tested by navigating to the profile screen and verifying that the user's name, email, phone number, and profile picture are correctly displayed.

**Acceptance Scenarios**:

1. **Given** the user is on the dashboard, **When** they navigate to the profile screen, **Then** they see their profile details (Name, Email, Phone) displayed on the screen.
2. **Given** the user has no custom profile picture, **When** they view the profile screen, **Then** the application displays the default placeholder picture (`default-profile-picture.png`) scaled to the correct size.

---

### User Story 2 - Validation Status and Verification Actions (Priority: P2)

As a user, I want to see if my email and phone number are validated and have the option to validate them if they are not, so that I can ensure my contact information is verified.

**Why this priority**: Increases security and user awareness regarding their validation status.

**Independent Test**: Verify that the validation status indicators (e.g. "Sim" or "Não") and the "Validar" buttons are rendered according to the design.

**Acceptance Scenarios**:

1. **Given** a user with a non-validated email or phone, **When** they view their profile, **Then** the validation status shows "Não" (or equivalent) and a "Validar" action button is visible next to it.
2. **Given** a user with a validated email or phone, **When** they view their profile, **Then** the validation status shows "Sim" (or equivalent) and no "Validar" button is shown (or it is disabled).

---

### User Story 3 - Account Actions (Priority: P2)

As a user on the profile screen, I want to be able to trigger edit or delete actions, so that I can manage my account details or delete my account if desired.

**Why this priority**: Crucial actions for account lifecycle management.

**Independent Test**: Verify that the "Editar" and "Excluir" buttons are displayed at the bottom of the screen and respond to user interaction.

**Acceptance Scenarios**:

1. **Given** the user is viewing their profile, **When** they click "Editar", **Then** a navigation or edit interaction is initiated.
2. **Given** the user is viewing their profile, **When** they click "Excluir", **Then** the delete account flow is initiated.

---

### Edge Cases

- What happens if the profile picture asset fails to load?
  - The application should fallback gracefully to a generic placeholder icon or initials.
- How does the screen behave on small screens/devices?
  - The layout must scroll vertically if the screen height is insufficient to display all fields and action buttons.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST render the User Profile screen at the route `/profile`.
- **FR-002**: The screen MUST follow the visual design specified in `User Profile.svg`, including background color (`#04112D`), font styling, colors, and layout hierarchy.
- **FR-003**: The screen MUST display a circular profile avatar with dimensions 150x150 pixels (fully rounded).
- **FR-004**: The system MUST register and use `./assets/pictures/default-profile-picture.png` as the default placeholder for the user profile picture.
- **FR-005**: The screen MUST display the following user data fields:
  - Name (Nome)
  - Email (E-mail)
  - Phone (Telefone)
- **FR-006**: The screen MUST display the validation status for both Email and Phone, accompanied by a "Validar" button when not validated.
- **FR-007**: The screen MUST provide an "Editar" button styled according to the design.
- **FR-008**: The screen MUST provide an "Excluir" button styled in red/error color according to the design.

### Key Entities *(include if feature involves data)*

- **User**: Represents the authenticated person. Attributes include:
  - Name
  - Email
  - Email Validated (Boolean)
  - Phone
  - Phone Validated (Boolean)
  - Profile Picture URL (Nullable String)

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The profile screen layout matches the design visual specifications exactly, with 100% responsiveness in portrait mode on various screen sizes.
- **SC-002**: The default profile image is correctly registered in `pubspec.yaml` and renders scaled to 150x150 logical pixels.
- **SC-003**: The route `/profile` successfully navigates the user to the profile screen.

## Assumptions

- User data (name, email, phone) is obtained from the current session orUserService.
- Since only the design/routing is requested in this phase, actions like "Editar", "Excluir", or "Validar" can be stubs/mocked actions for now.
