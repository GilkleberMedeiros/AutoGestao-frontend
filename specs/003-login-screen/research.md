# Phase 0: Research

All technical context is clear.

## Findings

**Validation and State Management**
- **Decision**: Use `all_validations_br` for email validation and `form_validator` structure, keeping state localized to the StatefulWidget of the `LoginScreen`.
- **Rationale**: This is standard across the app, specifically mirrored from `register_screen.dart`.
- **Alternatives considered**: Global state management for login form, but local state is simpler and sufficient.

**Service Integration**
- **Decision**: Directly consume `AuthService().login(email, password)` and handle UI feedback via snackbars or inline error texts.
- **Rationale**: Centralized authentication logic inside `AuthService`.
- **Alternatives considered**: Rewriting API calls, which violates DRY and architectural principles.
