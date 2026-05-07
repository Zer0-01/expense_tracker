# Expense Tracker

Expense Tracker is a Flutter app for recording personal expenses with a fast two-step entry flow and a local-first data model. Expenses are stored on-device with SQLite through Drift, grouped into a clean black-and-white interface, and surfaced through searchable, filterable history views.

## Overview

The current app supports:

- viewing a paginated list of saved expenses
- searching expenses by title or note
- filtering expenses by category
- filtering expenses by month, with the latest available month selected by default
- adding a new expense through a custom amount keypad
- completing expense details with title, category, date, and optional note
- saving expenses locally with seeded default categories

## Screens

### Expense List

- shows total spend for the currently loaded list
- groups transactions by day using labels like `Today` and `Yesterday`
- supports category and month filters
- supports infinite-scroll style pagination
- handles loading, empty, filtered-empty, and failure states

### Add Expense

- uses a custom numeric keypad instead of a standard text field
- formats the entered amount as currency in real time
- navigates to the detail form after the amount is entered

### Add Detail Expense

- captures title, category, date, and note
- allows uncategorized expenses
- saves through the domain/data layers into the local database

## Tech Stack

- Flutter
- Dart
- `bloc` and `flutter_bloc` for state management
- `auto_route` for navigation
- `get_it` for dependency injection
- `drift` with SQLite for local persistence
- `path_provider` for database file location
- `skeletonizer` for loading placeholders

## Architecture

The codebase follows a feature-based clean architecture layout under `lib/`.

```text
lib/
├── core/
│   ├── database/
│   ├── di/
│   ├── router/
│   ├── theme/
│   └── utils/
├── features/
│   ├── add_detail_expense/
│   ├── add_expense/
│   └── expense_list/
└── main.dart
```

Layer flow:

`Presentation -> UseCase -> Repository -> Local DataSource -> Drift / SQLite`

## Project Structure

### `lib/core`

- `database/`: Drift database, tables, queries, and migrations
- `di/`: `GetIt` registrations
- `router/`: `AutoRoute` configuration
- `theme/`: application theme tokens and `ThemeData`
- `utils/`: shared formatting helpers

### `lib/features/expense_list`

- `presentation/`: expense list UI and bloc
- `domain/`: entities, repository contract, and use cases
- `data/`: datasource and repository implementation

### `lib/features/add_expense`

- `presentation/`: keypad-driven amount entry flow
- `domain/`: amount-related entities

### `lib/features/add_detail_expense`

- `presentation/`: detail form and save flow
- `domain/`: entities, use cases, repository contract
- `data/`: datasource and repository implementation

## Local Database

The app stores data in a local SQLite database named `expense_tracker.sqlite`.

Current database behavior:

- uses Drift for schema, queries, and migrations
- seeds default categories automatically
- enables foreign keys
- stores each expense with:
  - title
  - amount in cents
  - optional category
  - occurred-on date
  - optional note

Default seeded categories:

- `Food`
- `Transport`
- `Bills`
- `Shopping`
- `Health`
- `Entertainment`
- `Other`

## Routing

The app currently exposes three routes:

- `ExpensesRoute`: home screen
- `AddExpenseRoute`: amount entry screen
- `AddDetailExpenseRoute`: final detail and save screen

## Theme

The UI uses a dark black-and-white theme defined in [app_theme.dart](/Users/user/Desktop/Anas/Development/expense_tracker/lib/core/theme/app_theme.dart:1).

Key characteristics:

- black scaffold background
- dark surface cards
- white primary text and actions
- rounded inputs, cards, and buttons

## Getting Started

### Prerequisites

- Flutter managed through `fvm`
- Flutter SDK `3.35.7` from [.fvmrc](/Users/user/Desktop/Anas/Development/expense_tracker/.fvmrc:1)
- Dart SDK compatible with `^3.7.2`

### Install Dependencies

Run from the repository root:

```bash
fvm flutter pub get
```

### Launch the App

```bash
fvm flutter run
```

### Static Analysis

```bash
fvm flutter analyze
```

### Run Tests

```bash
fvm flutter test
```

### Build Android APK

```bash
fvm flutter build apk
```

## Development Notes

### Dependency Injection

Dependencies are registered in [injection.dart](/Users/user/Desktop/Anas/Development/expense_tracker/lib/core/di/injection.dart:1) with `GetIt`.

Registered components include:

- `AppDatabase`
- expense list datasource, repository, and use cases
- add-expense datasource, repository, and use cases

### Code Generation

This project contains generated files such as:

- `*.g.dart`
- `*.gr.dart`

Do not edit generated files manually. Update the source definitions and regenerate them when needed.

Typical generators used by this project:

- Drift generator
- AutoRoute generator

## Testing

The current test suite in [widget_test.dart](/Users/user/Desktop/Anas/Development/expense_tracker/test/widget_test.dart:1) covers core flows such as:

- empty expense list rendering
- loading expenses from the database
- default category seeding
- opening the add-expense flow
- keypad amount entry behavior
- navigating to the detail expense screen

## Repository Workflow

This repository has a few important maintainer rules:

- use `fvm` commands from the repo root
- ask for approval before running `fvm flutter pub get`
- ask for approval before running `fvm dart run build_runner`
- do not run tests unless the maintainer explicitly requests or approves them
- do not edit generated files manually
- keep changes aligned with the existing feature-based architecture

See [AGENTS.md](/Users/user/Desktop/Anas/Development/expense_tracker/AGENTS.md:1) for the full repository-specific workflow.

## Assets

The project includes app branding assets for:

- splash screen images in `assets/images/splash/`
- launcher icon assets in `assets/images/launcher/`

Related configuration files:

- `flutter_native_splash.yaml`
- `flutter_launcher_icons.yaml`

## Current Status

This is a local-first expense tracking app with working create-and-list flows. The codebase already includes foundational architecture for scaling features while keeping UI, domain logic, and persistence responsibilities separated.
