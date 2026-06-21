# Tasks: Login Screen

**Input**: Design documents from `/specs/003-login-screen/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Tests**: Screen-level tests are out of scope per constitution.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [X] T001 Verify project structure and ensure `all_validations_br` and `form_validator` are ready in pubspec.yaml

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

*(No foundational tasks required as `AuthService` and components already exist)*

---

## Phase 3: User Story 1 - User Authentication (Priority: P1) 🎯 MVP

**Goal**: An existing user wants to log into their AutoGestão account using their email and password so they can access their dashboard and manage their projects.

**Independent Test**: Can be tested by entering a valid registered email and password, submitting the form, and confirming that the application authenticates the user and navigates to the authenticated state.

### Implementation for User Story 1

- [X] T002 [US1] Create the basic UI for `LoginScreen` using components from `lib/widgets/inputs.dart` in `lib/screens/auth/login_screen.dart`
- [X] T003 [US1] Implement state management and validation logic (`all_validations_br`, `form_validator`) for email and password fields in `lib/screens/auth/login_screen.dart`
- [X] T004 [US1] Integrate `AuthService.login` to handle form submission, managing Loading, Success, and Error states in `lib/screens/auth/login_screen.dart`

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase N: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T005 Code cleanup and ensuring UI matches the provided SVG/JPEG design references
- [ ] T006 Run quickstart.md validation

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: N/A
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start immediately as foundational elements exist.

### Within Each User Story

- Core implementation before integration
- Story complete before moving to next priority

### Parallel Opportunities

- None identified for this single-file feature.

---

## Parallel Example: User Story 1

*(Not applicable as implementation is localized to one main screen widget)*

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 3: User Story 1
3. **STOP and VALIDATE**: Test User Story 1 independently
4. Complete Polish phase

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
