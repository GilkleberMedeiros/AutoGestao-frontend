# Implementation Plan: Email Validation Blocking Screen

**Branch**: `005-email-validation-blocking-screen` | **Date**: 2026-06-30 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/005-email-validation-blocking-screen/spec.md`

## Summary

Build a dedicated verification screen at route `/verify-email` that blocks access to the dashboard when the authenticated user's email is not validated. The screen will reuse the existing `AppButton` component, follow the `Email Validation Block Page` design assets in `/telas`, and use `FontAwesomeIcons` for iconography.

## Technical Context

**Language/Version**: Dart / Flutter

**Primary Dependencies**: Flutter, `flutter_screenutil`, `font_awesome_flutter`, `dio`, existing UI widget library in `lib/widgets`

**Storage**: N/A (transient UI state only)

**Testing**: `flutter test` for UI behavior and service integration

**Target Platform**: Android and iOS smartphones, portrait mode only

**Project Type**: mobile-app

**Performance Goals**: Maintain smooth 60fps rendering in the blocking UI and avoid unnecessary rebuilds during resend or notification state changes.

**Constraints**: Portrait-only design, use existing app components and theming, block dashboard access until email validation completes.

**Scale/Scope**: One new screen plus route handling for the existing login flow.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- Clean Code: Keep the screen widget readable and extract sub-widgets only if necessary.
- Test-Driven Development: Plan for isolated tests around navigation and resend actions.
- Responsiveness: Use `flutter_screenutil` units and a scrollable layout for small portrait screens.
- Documentation Over Comments: Add doc comments to any new public widget or helper class.
- Smart Componentization: Avoid a monolithic screen body; encapsulate repeated UI patterns if the layout becomes complex.

## Project Structure

### Documentation (this feature)

```text
specs/005-email-validation-blocking-screen/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── spec.md
```

### Source Code (repository root)

```text
lib/
├── screens/
│   └── email_validation_block_screen.dart
```

**Structure Decision**: Add a focused screen file under `lib/screens/` to keep the new flow aligned with the existing screen-based architecture.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |
