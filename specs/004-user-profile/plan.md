# Implementation Plan: User Profile Screen

**Branch**: `004-user-profile` | **Date**: 2026-06-25 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/004-user-profile/spec.md`

## Summary

Implement the User Profile screen using a responsive layout that matches the design reference. Retrieve user details via `UserService.me()`, show validation switches ("Sim" or "Não") with verification trigger buttons, register the default profile picture in assets, and handle circular avatar scaling. Hook the screen into the app routing.

## Technical Context

**Language/Version**: Dart (Flutter)

**Primary Dependencies**: Flutter, `flutter_screenutil`, `google_fonts`

**Storage**: Session-based, backend retrieval via `UserService`

**Testing**: flutter test (Unit tests for isolated logic if any)

**Target Platform**: Android and iOS smartphones

**Project Type**: mobile-app

**Performance Goals**: Fast UI rendering, smooth layout transitions

**Constraints**: Portrait orientation only

**Scale/Scope**: Single screen, reusing `UserService` and assets

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Clean Code**: Extract complex parts of the profile screen into separate widgets if they become too large.
- **Test-Driven Development**: Screen-level rendering tests are out of scope, but UI bindings should be straightforward.
- **Responsiveness**: Use `flutter_screenutil` units (`.w`, `.h`, `.sp`, `.r`) for sizes to fit the design Size(402, 874).
- **Documentation Over Comments**: Add docstrings (`///`) to the newly created screen widget class.
- **Smart Componentization**: Build clean fields for info values and validation checks to avoid a single monolithic screen body.

## Project Structure

### Documentation (this feature)

```text
specs/004-user-profile/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
└── checklists/
    └── requirements.md  # Quality checklist
```

### Source Code (repository root)

```text
lib/
├── screens/
│   └── user_profile_screen.dart   # New screen
```

**Structure Decision**: The profile screen will be placed directly in `lib/screens/user_profile_screen.dart` alongside `dashboard_screen.dart`.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |
