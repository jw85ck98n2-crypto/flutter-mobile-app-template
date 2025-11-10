# Project Requirements Document (PRD)

## 1. Project Overview

The `flutter-mobile-app-template` is a pre‐configured, production-ready Flutter project meant to speed up cross-platform mobile app development for Android and iOS. It provides a clean, feature-rich architecture out of the box—covering UI scaffolding, navigation, state management, API layers, internationalization, and persistent storage—so teams can focus on business logic rather than boilerplate setup.

This template solves the common challenge of reinventing foundational code across Flutter projects. By integrating best practices (like Riverpod for state, GoRouter for navigation, and code‐generation for type safety), it reduces setup time, enforces consistency, and establishes clear patterns. Success is measured by how quickly a team can stand up a new app with working screens, localization, secure storage, and API hooks without manual configuration.

## 2. In-Scope vs. Out-of-Scope

In-Scope (Version 1.0):

*   UI scaffolding with `RootScaffold` and `PageScaffold`, plus responsive layouts via `flutter_screenutil`.
*   Declarative navigation using `GoRouter`, supporting nested routes, deep links, and a bottom navigation shell.
*   Global state management and dependency injection through `Riverpod`, enriched with `Flutter Hooks` for reusable widget logic.
*   HTTP client built on `Dio` with interceptors, following a Repository Pattern for data abstraction and a toggleable mock API strategy.
*   Internationalization using `Slang` for type-safe, generated translations and a locale provider to switch languages at runtime.
*   Data persistence layer combining `Flutter Secure Storage` (for sensitive data) and `Shared Preferences` (for simple key-value pairs).
*   Developer tooling: code generation (`build_runner`, `freezed`, `json_serializable`, `riverpod_generator`, `slang_build_runner`, `flutter_gen`), linting rules (`flutter_lints`, `riverpod_lint`, `custom_lint`), and Git hooks (`husky`, `commitlint`).
*   A demo feature (`lib/features/demo`) showcasing UI components, data fetching (`useQuery` hook), and localization in action.

Out-of-Scope (Future Phases):

*   Authentication flows (login, registration, OAuth) beyond basic mocked endpoints.
*   Push notifications or background processing.
*   Payments, in-app purchases, or complex e-commerce features.
*   Analytics or crash‐reporting integrations.
*   Offline-first data synchronization or advanced caching.
*   CI/CD pipelines (e.g., GitHub Actions) – to be added later.
*   Platform-specific native modules (camera, Bluetooth, AR) – not included by default.

## 3. User Flow

When a typical end user opens the app for the first time, they land on the **Home** screen wrapped by a `RootScaffold`. The bottom navigation bar (managed by `MainRootScaffold`) displays tabs like Home, Demo, and Settings. The Home tab shows welcome content and localized strings based on the device language. Tapping the Demo tab navigates them into a feature area where data is fetched from an API service; they see a loading indicator implemented via a custom `useQuery` hook, followed by a list of items.

In Settings, users can switch the app language on-the-fly using a dropdown. The selection updates the `localeProvider`, regenerates translations from `Slang`, and persists the choice in `Shared Preferences`. On subsequent launches, `Flutter Secure Storage` and `Shared Preferences` restore any stored tokens or preferences, ensuring a seamless experience without reconfiguration.

## 4. Core Features

*   **UI Scaffolding**: Unified `RootScaffold` and `PageScaffold` components ensuring consistent layouts, safe areas, and focus management.

*   **Responsive Design**: Automatic scaling of padding, fonts, and widgets using `flutter_screenutil`.

*   **Navigation**: Centered around `GoRouter` with:

    *   Nested routes
    *   Deep linking support
    *   `StatefulShellRoute` for persistent bottom navigation
    *   Error page handling

*   **State Management**:

    *   Global providers via `Riverpod`
    *   Local hooks via `Flutter Hooks` for stateful logic

*   **Networking & Data Layer**:

    *   `Dio` client with logging, error handling, and token injection
    *   Repository pattern abstracting API calls
    *   Mock API toggle (`kMockApi`) for development/testing

*   **Internationalization (I18n)**:

    *   `Slang`-generated, type-safe translations
    *   `LocaleProvider` to manage and persist language choice

*   **Persistence**:

    *   `Flutter Secure Storage` for encrypted tokens
    *   `Shared Preferences` for simple key-value data

*   **Code Generation & Tooling**:

    *   `build_runner` integrations (`freezed`, `json_serializable`, `riverpod_generator`, `slang_build_runner`, `flutter_gen`)
    *   Linting rules (`flutter_lints`, `riverpod_lint`, `custom_lint`)
    *   Git hooks with `husky` and `commitlint` enforcing commit conventions

*   **Demo Module**:

    *   Example UI components
    *   Data fetch demo using `useQuery`
    *   Internationalization usage sample

## 5. Tech Stack & Tools

*   **Frontend**: Flutter (Dart)
*   **State & DI**: Riverpod, Flutter Hooks
*   **Routing**: GoRouter
*   **HTTP Client**: Dio
*   **Codegen**: build_runner, Freezed, json_serializable, riverpod_generator, slang_build_runner, flutter_gen
*   **Theming**: Theme Tailor (type-safe themes)
*   **I18n**: Slang
*   **Persistence**: Flutter Secure Storage, Shared Preferences
*   **Responsive UI**: Flutter ScreenUtil
*   **Linting**: flutter_lints, riverpod_lint, custom_lint
*   **Git Hooks**: Husky, commitlint
*   **Testing**: flutter_test

## 6. Non-Functional Requirements

*   **Performance**: Maintain 60 FPS on mid-tier devices; first screen load under 2 seconds.
*   **Security**: Encrypt sensitive data in secure storage; sanitize and validate all API inputs/outputs.
*   **Localization**: Default fallback to English; dynamic locale switching without app restart.
*   **Usability**: Accessible color contrast; keyboard and screen-reader friendliness.
*   **Scalability**: Modular feature-first architecture to add new modules without breaking existing flows.
*   **Maintainability**: Enforced linting; clear codegen patterns; strong type safety to catch errors at compile time.

## 7. Constraints & Assumptions

*   **Flutter Version**: Assumes Flutter SDK ≥3.0 with null safety.
*   **Dev Environment**: Requires `build_runner` for code generation; developers must install Dart and Flutter CLI.
*   **API Availability**: Mock API must be togglable; real endpoints assumed to follow REST conventions.
*   **Device Compatibility**: Targets Android and iOS; assumes modern mobile OS versions (Android 8+, iOS 12+).
*   **Team Expertise**: Developers comfortable with Dart, Flutter, codegen patterns, and Riverpod.

## 8. Known Issues & Potential Pitfalls

*   **Codegen Build Times**: Running `build_runner` may be slow as the project grows. Mitigation: use watch mode or selective build parameters.
*   **Deep Linking Complexity**: Complex nested routes in GoRouter can be tricky. Mitigation: maintain a centralized router file and thorough route tests.
*   **Mock vs. Live API Switch**: Overuse of a global mock flag may obscure per-endpoint behaviors. Mitigation: implement repository-level toggles or environment-based configs.
*   **State Overwrites**: Improper use of providers can lead to unintended state retention. Mitigation: clearly document provider lifecycles and scopes.
*   **Localization Gaps**: Missing translation keys can cause runtime errors. Mitigation: enforce `Slang` checks and include fallback strings.

This PRD serves as the definitive guide for the AI model to generate subsequent technical documents (Tech Stack details, Frontend Guidelines, Backend Structure, App Flow diagrams, File Structure outlines, IDE rules, etc.) without ambiguity.
