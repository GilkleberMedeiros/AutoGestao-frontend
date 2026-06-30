# Tasks: User Profile Screen

**Input**: Design documents from `/specs/004-user-profile/`

**Prerequisites**: plan.md ✅ | spec.md ✅ | research.md ✅ | data-model.md ✅ | quickstart.md ✅

**Tests**: Screen-level tests are out of scope per constitution. No test tasks generated.

**Organization**: Tasks grouped by user story for independent implementation and testing.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies on incomplete tasks)
- **[Story]**: Which user story this task belongs to (`[US1]`, `[US2]`, `[US3]`)
- Exact file paths are included in all task descriptions

## Path Conventions

- All source files are in `lib/` at the repository root
- Assets are in `assets/` at the repository root
- Spec files are in `specs/004-user-profile/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Register the profile picture placeholder so it can be used in the screen widget.

- [ ] T001 Register `assets/pictures/default-profile-picture.png` under the `flutter.assets` key in `pubspec.yaml`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Wire the new screen into the app router so the route `/profile` exists before any widget is implemented.

⚠️ **CRITICAL**: No user story work can begin until this phase is complete.

- [ ] T002 Add `import 'screens/user_profile_screen.dart';` and the `'/profile': (context) => UserProfileScreen()` route entry in `lib/main.dart`

**Checkpoint**: Run `flutter pub get` and confirm the app compiles. The route now exists (screen widget stub is enough at this stage).

---

## Phase 3: User Story 1 — View User Profile Information (Priority: P1) 🎯 MVP

**Goal**: Display the authenticated user's name, email, phone, and a circular avatar using the default placeholder image. Fetch data via `UserService.me()`.

**Independent Test**: Navigate to `/profile`; verify the user name, email, phone, and a 150×150px circular avatar all render correctly. Confirm the default placeholder image is shown when no custom photo is set.

### Implementation for User Story 1

- [ ] T003 [US1] Create `lib/screens/user_profile_screen.dart` with a `StatefulWidget` named `UserProfileScreen`; include a `UserService` constructor parameter mirroring the pattern in `lib/screens/auth/register_screen.dart`
- [ ] T004 [US1] Implement `initState` to call `UserService.me()` and hold Loading / Loaded(`UserDto`) / Error state in `lib/screens/user_profile_screen.dart`
- [ ] T005 [US1] Build the `Scaffold` with `backgroundColor: AppColors.darkerOcean` and a `SafeArea` + `SingleChildScrollView` layout in `lib/screens/user_profile_screen.dart`
- [ ] T006 [US1] Add the top bar `Container` (height 80h, color `AppColors.darkOcean`) with a hamburger icon on the left and a profile badge on the right, matching the design in `telas/User Profile.svg` in `lib/screens/user_profile_screen.dart`
- [ ] T007 [US1] Build the circular avatar widget: `ClipRRect` with `borderRadius: BorderRadius.circular(75.r)` wrapping `Image.asset('assets/pictures/default-profile-picture.png', width: 150.w, height: 150.h, fit: BoxFit.cover)` in `lib/screens/user_profile_screen.dart`
- [ ] T008 [US1] Add a `_ProfileInfoField` private widget (label + value) and use it to display Nome, E-mail, and Telefone from `UserDto` in `lib/screens/user_profile_screen.dart`

**Checkpoint**: User Story 1 is independently functional — navigate to `/profile` and verify name, email, phone, and avatar all render.

---

## Phase 4: User Story 2 — Validation Status and Verification Actions (Priority: P2)

**Goal**: Display an email validation status badge ("Sim" / "Não") and a phone validation status badge, each accompanied by a teal "Validar" button when the field is not yet validated.

**Independent Test**: Load the profile screen with a `UserDto` where `isEmailValid = false` and `isPhoneValid = false`; confirm two "Validar" buttons (styled `#56CCF2`) are visible. Reload with both `true`; confirm buttons are absent.

### Implementation for User Story 2

- [ ] T009 [US2] Add a `_ValidationBadge` private widget that renders "Sim" (yellow, `AppColors.baseEletric`) or "Não" (red, `colorScheme.error`) pill badge based on a `bool isValid` parameter in `lib/screens/user_profile_screen.dart`
- [ ] T010 [US2] Compose each info field row (label + value + `_ValidationBadge`) for E-mail and Telefone, and conditionally append a "Validar" `TextButton` styled with `color: const Color(0xFF56CCF2)` when the field is not valid in `lib/screens/user_profile_screen.dart`

**Checkpoint**: US1 and US2 are both independently functional. Validation badges and conditional "Validar" buttons render correctly.

---

## Phase 5: User Story 3 — Account Actions (Priority: P2)

**Goal**: Render an "Editar" button (blue `#476BB9`) and an "Excluir" button (red `#E04F4F` with X icon) at the bottom of the screen. Both trigger stub snackbars for now.

**Independent Test**: Scroll to the bottom of the profile screen; verify both buttons are visible and correctly colored. Tap each; confirm a `SnackBar` is shown.

### Implementation for User Story 3

- [ ] T011 [US3] Add the "Editar" `GestureDetector` button using `AppButton(style: 'secondary')` or an equivalent styled container matching the `#476BB9` background shown in the SVG design, with an `onPressed` that shows a `SnackBar('Editar em breve')` in `lib/screens/user_profile_screen.dart`
- [ ] T012 [US3] Add the "Excluir" button with an X icon (`Icons.close`) and `backgroundColor: colorScheme.error`, with an `onPressed` that shows a `SnackBar('Excluir em breve')` in `lib/screens/user_profile_screen.dart`

**Checkpoint**: All three user stories are independently functional. The full profile screen matches the design in `telas/User Profile.svg`.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Documentation, responsiveness verification, and final validation.

- [ ] T013 [P] Add `///` doc comments to `UserProfileScreen`, `_ProfileInfoField`, and `_ValidationBadge` classes/widgets in `lib/screens/user_profile_screen.dart`
- [ ] T014 Audit all pixel values — replace any hard-coded integers with `flutter_screenutil` units (`.w`, `.h`, `.sp`, `.r`) in `lib/screens/user_profile_screen.dart`
- [ ] T015 Run the validation scenarios from `specs/004-user-profile/quickstart.md` to confirm end-to-end correctness

---

## Dependencies & Execution Order

### Phase Dependencies

```
Phase 1 (Setup)
  └── Phase 2 (Foundational) ← BLOCKS all user stories
        ├── Phase 3: US1 (P1 — implement first)
        ├── Phase 4: US2 (P2 — can start after US1 Checkpoint)
        └── Phase 5: US3 (P2 — can start after US1 Checkpoint)
              └── Phase 6: Polish (after all stories)
```

### Within Each User Story

- State management before widgets (T004 before T005–T008)
- Layout skeleton before content widgets (T005 before T006, T007, T008)
- Individual widgets are parallelizable once the skeleton exists

### Parallel Opportunities

```bash
# After T005 (scaffold exists), these can run in parallel:
T006  # top bar
T007  # avatar
T008  # info fields

# After Phase 3 checkpoint, these can run in parallel:
T009 + T010  # validation badges (US2)
T011 + T012  # action buttons (US3)

# After all stories complete, these can run in parallel:
T013  # doc comments
T014  # screenutil audit
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. ✅ Complete Phase 1: Setup (T001)
2. ✅ Complete Phase 2: Foundational (T002)
3. Implement Phase 3: US1 (T003–T008)
4. **STOP & VALIDATE**: Navigate to `/profile` and confirm avatar + user data render
5. Proceed to US2 and US3 only after validation passes

### Incremental Delivery

1. Setup + Foundational → app compiles with route stub
2. US1 complete → MVP profile screen with real user data
3. US2 complete → validation status visible to user
4. US3 complete → full interactive screen matching design
5. Polish → production-ready

---

## Notes

- `[P]` tasks use different files or independent sections — safe to parallelize
- `[US?]` label traces each task to a user story for traceability
- Commit after each **Checkpoint** to enable independent rollback
- Do **not** call `ApiClient` directly from the screen — always go through `UserService`
- All button stub actions must use `ScaffoldMessenger.of(context).showSnackBar(...)` to keep the UI testable
