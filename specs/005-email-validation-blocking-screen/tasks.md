# Tasks: Email Validation Blocking Screen

**Input**: Design documents from `/specs/005-email-validation-blocking-screen/`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create the screen entry points and register the new route.

- [X] T001 Create `lib/screens/email_validation_block_screen.dart` and add a placeholder `EmailValidationBlockScreen` widget using `AppButton` and `FontAwesomeIcons`.
- [X] T002 Register the `/verify-email` route in `lib/main.dart` pointing to `EmailValidationBlockScreen`.
- [X] T003 [P] Confirm `font_awesome_flutter` is available in `pubspec.yaml` and import `FontAwesomeIcons` in the new screen file.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Implement the core blocking screen layout and state scaffolding.

- [X] T004 Implement the core `EmailValidationBlockScreen` UI in `lib/screens/email_validation_block_screen.dart` with title, description, user email display, and action sections.
- [X] T005 Implement the responsive screen structure using `SingleChildScrollView`, `ScreenUtil`, app theme colors from `lib/color_scheme.dart`, and the design in `/telas/Email Validation Block Page.svg`.
- [X] T006 Add iconography and design details in `lib/screens/email_validation_block_screen.dart` using `FontAwesomeIcons` for the verification and logout actions.

---

## Phase 3: User Story 1 - Block access until email is validated (Priority: P1)

**Goal**: Prevent dashboard access when the authenticated user has an unvalidated email.

**Independent Test**: After login with an unvalidated user, the app should navigate to `/verify-email` instead of `/`.

- [X] T007 [US1] Update `lib/screens/auth/login_screen.dart` to redirect to `/verify-email` when `UserService.me().isEmailValid` is false after successful login.
- [X] T008 [US1] Add a route guard in `lib/screens/email_validation_block_screen.dart` to immediately navigate to `/` if the current user is already validated.

---

## Phase 4: User Story 2 - Resend verification email (Priority: P2)

**Goal**: Let the user resend the verification email from the blocking screen.

**Independent Test**: The screen renders a single primary resend button and provides feedback after tapping it.

- [X] T009 [P] [US2] Add the primary button labeled "Reenviar e-mail de verificação" to `lib/screens/email_validation_block_screen.dart`.
- [X] T010 [US2] Implement the resend action handler in `lib/screens/email_validation_block_screen.dart` with local loading and status feedback.

---

## Phase 5: User Story 3 - Provide clear next steps and logout option (Priority: P3)

**Goal**: Show why validation is required and let the user exit back to login if needed.

**Independent Test**: The screen includes explanatory text, the user's email, and a working secondary logout action.

- [X] T011 [US3] Add a secondary action button labeled "Sair" or "Voltar para o login" in `lib/screens/email_validation_block_screen.dart`.
- [X] T012 [US3] Implement the secondary action to navigate back to `lib/screens/auth/login_screen.dart` and reset the verification flow.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Finalize design alignment, responsiveness, and documentation.

- [X] T013 [P] Polish the `EmailValidationBlockScreen` implementation in `lib/screens/email_validation_blocking_screen.dart` to match spacing, typography, and icons from `/telas/Email Validation Block Page.svg`.
- [ ] T014 [P] Validate the feature manually using `specs/005-email-validation-blocking-screen/quickstart.md` and fix any responsive or navigation issues.
