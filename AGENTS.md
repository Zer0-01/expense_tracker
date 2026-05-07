# Repository Guidelines

## Project Structure & Module Organization

This repository is a Flutter application and should follow clean architecture as features are added. Core app code lives in `lib/`, with the entry point at `lib/main.dart`. Tests belong in `test/`. Platform runners are in `android/`, `ios/`, `macos/`, `linux/`, `windows/`, and `web/`.

Recommended `lib/` structure:

```text
lib/
├── main.dart
├── core/
│   ├── network/
│   ├── error/
│   └── utils/
├── features/
│   └── auth/
│       ├── data/
│       │   ├── models/
│       │   ├── repositories/
│       │   └── datasources/
│       ├── domain/
│       │   ├── entities/
│       │   ├── repositories/
│       │   └── usecases/
│       └── presentation/
│           ├── bloc/
│           ├── pages/
│           └── widgets/
```

Example:

```text
features/auth/
├── data/
│   ├── models/user_model.dart
│   ├── datasources/auth_remote_datasource.dart
│   └── repositories/auth_repository_impl.dart
├── domain/
│   ├── entities/user.dart
│   ├── repositories/auth_repository.dart
│   └── usecases/login_usecase.dart
└── presentation/
    ├── bloc/auth_bloc.dart
    └── pages/login_page.dart
```

Layer responsibilities:

- `presentation`: UI and state management.
- `domain`: business rules, entities, repository contracts, and use cases.
- `data`: API, database, models, and repository implementations.

Application flow:

`UI Page -> Bloc/Cubit -> UseCase -> Repository Interface -> Repository Implementation -> Remote/Local DataSource -> API/Database`

Project standards:

- State management uses `bloc`.
- Routing uses `AutoRoute`.
- App theming uses `AdaptiveTheme`.
- Dependency injection uses `GetIt`.
- The application theme is black and white, with black as the background and white as the primary color.
- Use the design tokens defined in `ThemeData` instead of hardcoding colors, spacing, or style values in widgets.

## Build, Test, and Development Commands

Use `fvm` so contributors run the pinned Flutter SDK.

- `fvm flutter pub get` installs Dart and Flutter dependencies.
- `fvm flutter run` launches the app on the selected device or emulator.
- `fvm flutter test` runs the automated test suite in `test/`.
- `fvm flutter analyze` runs static analysis using `flutter_lints`.
- `fvm flutter build apk` creates an Android build artifact.

Run commands from the repository root.

## Coding Style & Naming Conventions

Follow Dart and Flutter defaults: 2-space indentation, trailing commas where they improve formatting, and small, focused widgets. Use `UpperCamelCase` for classes and widgets, `lowerCamelCase` for methods and variables, and `snake_case.dart` for filenames. Keep UI code in `lib/` organized by feature as the app grows. Use `flutter_lints` from `analysis_options.yaml` as the baseline and format code with `dart format .` before submitting changes.

Use `bloc` consistently for feature state instead of mixing state management approaches. Define routes with `AutoRoute` rather than manual `Navigator` wiring, centralize light/dark theme behavior through `AdaptiveTheme`, register dependencies through `GetIt`, and build UI from the theme tokens exposed by `ThemeData`.

Every change must follow the existing project architecture. If a task requires architectural improvement, restructuring, or a new pattern, explain the proposed change first and ask for approval before implementing it.

## Testing Guidelines

Use `flutter_test` for widget and unit tests. Name test files with the `_test.dart` suffix and mirror the source area they cover when possible. Do not create, modify, or delete any test file unless the maintainer explicitly requests or approves it. If a change would normally require test coverage, call that out and wait for maintainer direction before adding or updating tests. Do not run `fvm flutter test` or any other test command unless the maintainer explicitly requests or approves it.

## Commit & Pull Request Guidelines

Local Git history is not available in this workspace, so no existing commit convention could be derived from prior commits. Use short, imperative commit messages such as `Add expense summary card` or `Fix total calculation`. Keep pull requests focused and include a clear description, testing notes, and screenshots for UI changes. Link the relevant issue when one exists.

## Configuration Notes

Do not commit machine-specific SDK paths. Keep Flutter version changes in `.fvmrc`, and use `fvm` instead of a globally installed Flutter SDK when developing in this repository.

## Generated Files

Treat generated files such as `*.g.dart` and `*.gr.dart` as generated artifacts, not hand-maintained source files.

- Do not edit generated files manually unless the maintainer explicitly approves it for a one-off emergency fix.
- Prefer updating the source inputs and regenerating the output using the appropriate generator command.
- Generated files should stay consistent with their source definitions at all times.
- Before running `fvm dart run build_runner`, ask for maintainer approval.
- If a generated file is out of date, regenerate it instead of patching the generated output directly.
- When reviewing changes, verify that generated-file diffs are explained by the corresponding source-file changes.

## Implementation Flow

Follow this execution process for all work in this repository:

- Ask for maintainer approval before running `fvm flutter pub get`.
- Ask for maintainer approval before running `fvm dart run build_runner`.
- Ask for maintainer approval before running `fvm flutter run build runner`.
- Do not run `fvm flutter test` or any other test command unless the maintainer explicitly requests or approves it.
- For simple tasks, apply the requested change directly.
- For complex tasks, create `PLANS.md` first and present it for review.
- After presenting `PLANS.md`, ask whether to `accept`, `reject`, or `revise` the plan.
- Do not proceed with a complex task until the plan is accepted.
- Do not make assumptions. If any requirement is unclear or incomplete, ask questions first.
- Do not proceed until all open questions are fully resolved.
- After implementation, generate `WALKTHROUGHS.md` describing the changes made.
- After sharing the walkthrough, ask whether the changes should be `accepted` or `rejected`.

## Quality Standards

All changes should prioritize correctness, readability, maintainability, scalability, and low bug risk. Avoid rushed implementations, hidden assumptions, duplicated logic, and preventable code smells. Prefer clear structure, focused classes, predictable state flow, and repository-consistent best practices over quick patches.

When relevant, handle non-happy-path states explicitly:

- error states
- loading states
- empty states
- default and initial states

If a case does not need one of these states, keep the implementation simple, but do not ignore them when they materially affect behavior or UX.
