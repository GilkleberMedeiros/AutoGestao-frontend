<!--
SYNC IMPACT REPORT
==================
Version change: 1.0.0 → 1.1.0
Bump type: MINOR — new principle added, two new informational sections added.

Modified principles: none (all 4 original principles preserved unchanged)
Added principles: V. Smart Componentization
Added sections: Tech Stack, Architecture
Removed sections: none

Templates reviewed:
  ✅ .specify/templates/plan-template.md
     — Constitution Check gate present; no structural change needed. Agents should
       note the Tech Stack & Architecture sections when filling "Technical Context".
  ✅ .specify/templates/spec-template.md
     — No change required. Componentization is an implementation concern; specs
       remain technology-agnostic.
  ✅ .specify/templates/tasks-template.md
     — Principle V has no impact on task structure. Existing polish/refactor phase
       already covers component extraction work.

Deferred TODOs: none.
-->

# AutoGestão Constitution

## Core Principles

### I. Clean Code

All code MUST be kept clean, readable, and maintainable at all times.

- Functions, methods, and classes MUST have a single, well-defined responsibility.
- Dead code, unused imports, and redundant logic MUST be removed before a change is merged.
- Variable and function names MUST be descriptive and self-documenting; abbreviations
  are permitted only when universally understood in context.
- Refactoring MUST be treated as a first-class concern, not deferred indefinitely.

**Rationale**: Clean code reduces cognitive load, lowers bug frequency, and makes
onboarding new contributors significantly faster.

### II. Test-Driven Development (NON-NEGOTIABLE)

All production logic MUST be driven by requirements — functional or non-functional —
and validated through tests written against those requirements.

- Tests MUST be written before implementation (Red → Green → Refactor).
- A failing test MUST exist before any line of production code is written to satisfy it.
- Test coverage MUST target requirements, not just lines of code.
- Mocks and stubs MUST be used to isolate the unit under test from external dependencies.
- Tests MUST remain independent, deterministic, and fast.

**Rationale**: TDD enforces requirement clarity upfront, produces naturally testable
designs, and creates a living regression suite that protects against regressions.

### III. Responsiveness

Every UI component MUST behave correctly and look polished across all target screen
sizes and orientations defined for the project scope.

- Layouts MUST use adaptive/responsive constructs (e.g., `flutter_screenutil`,
  `LayoutBuilder`, `MediaQuery`, flexible widgets) rather than hard-coded pixel dimensions
  where screen variance is expected.
- Breakpoints and target device categories MUST be documented per feature spec.
- UI acceptance scenarios MUST include at least one small-screen and one large-screen
  validation case where the feature renders user-facing content.

**Rationale**: AutoGestão targets end-users on a range of devices. A feature that works
only on one screen size is an incomplete feature.

### IV. Documentation Over Comments

All public functions, methods, and classes MUST carry accurate, up-to-date doc comments
(`///` in Dart). Inline comments MUST be used sparingly and purposefully.

- Doc comments MUST describe *what* and *why*, never *how* (the code explains *how*).
- Documentation MUST be updated in the same commit as the code change it describes.
- Obvious, redundant, or noise comments (e.g., `// increment i`) MUST NOT be added.
- Comment blocks that explain complex algorithms or non-obvious decisions are permitted
  and encouraged; all other inline comments require justification.

**Rationale**: Up-to-date doc comments are the single source of truth for API consumers
and future maintainers. Stale or excessive comments actively mislead; keeping only
meaningful documentation ensures the signal-to-noise ratio stays high.

### V. Smart Componentization

UI components (widgets) MUST be extracted when reuse, clarity, or encapsulation
justifies it — not by default and not excessively.

- Screens MUST NOT be implemented as a single monolithic widget when distinct,
  reusable sub-components can be identified.
- A new widget MUST be created only when at least one of the following holds:
  - It is reused in two or more places.
  - Extracting it meaningfully reduces the cognitive complexity of the parent.
  - It encapsulates a clearly bounded piece of UI behaviour or state.
- Widgets MUST remain focused; high-complexity widgets with many responsibilities
  MUST be split before being considered complete.
- Premature componentization (creating widgets speculatively) MUST be avoided.

**Rationale**: The right level of componentization keeps the widget tree navigable and
maintainable without the overhead of managing excessive abstractions. Both extremes —
monolithic screens and over-fragmented widget trees — increase maintenance burden.

## Tech Stack

- **Language & Framework**: Dart + Flutter (mobile, portrait-only).
- **Target platforms**: Android and iOS smartphones (primary), tablets (secondary).
- **Orientation**: Portrait mode only — landscape responsiveness is out of scope.
- **Key libraries** (non-exhaustive):
  - `dio` — HTTP client and API communication layer.
  - `flutter_screenutil` — Responsive sizing units that scale with screen dimensions.
  - `all_validations_br` + `form_validator` — Form input validation.
  - `flutter_secure_storage` — Secure token persistence.
  - `dio_cookie_manager` + `cookie_jar` — Cookie-based session handling.
- Additional libraries may be introduced as needed; each addition MUST be documented
  in the relevant feature plan.

## Architecture

The application follows a straightforward, layered frontend architecture:

```
API Client (api_client.dart)
  └── Base HTTP configuration, authentication interceptor, token refresh logic.

Service Classes (lib/services/)
  └── Use the API client to interact with specific backend domains
      (e.g., AuthService, ClientService, ProjectService).

Screens / UI (lib/screens/)
  └── Consume service classes to expose functionality through the graphical interface.
      Screens MUST NOT call the API client directly; they MUST go through a service.
```

**Rules derived from this architecture:**

- Screens MUST NOT contain business logic; that belongs in service classes.
- Service classes MUST NOT contain UI logic or depend on Flutter widgets.
- The API client is a singleton-like shared instance; it MUST NOT be instantiated
  ad-hoc inside screens or services.
- **Test scope (current)**: Unit tests target service classes and other small,
  isolated components. Screen-level and integration tests are out of scope unless
  explicitly requested.

## Governance

- This constitution supersedes all informal practices and verbal agreements.
- Any amendment MUST increment the version following semantic versioning:
  - **MAJOR**: Removal or backward-incompatible redefinition of a principle.
  - **MINOR**: Addition of a new principle or materially expanded guidance.
  - **PATCH**: Clarifications, wording fixes, or non-semantic refinements.
- Amendments MUST be proposed as a pull request updating this file; the rationale
  for the change MUST be documented in the PR description.
- All pull requests MUST be reviewed for compliance with the principles above before
  merging. Violations MUST be explicitly justified and recorded in the Complexity
  Tracking section of the relevant `plan.md`.
- Compliance is reviewed informally at the start of each feature planning cycle.

**Version**: 1.1.0 | **Ratified**: 2026-06-19 | **Last Amended**: 2026-06-20
