# Tech Stack Document for `flutter-mobile-app-template`

## Frontend Technologies

- **Flutter & Dart**
  • Core framework and language for building cross-platform Android and iOS apps from a single codebase.
  • Offers a rich set of widgets and high performance rendering for smooth UIs.

- **UI Scaffolding**
  • **RootScaffold** handles global layout (e.g., app bars, drawers).
  • **PageScaffold** manages individual screen layout (safe areas, focus behavior).
  • Ensures a consistent look and feel across all screens.

- **Responsive Design**
  • **flutter_screenutil** automatically scales sizes, fonts, and padding to match different screen dimensions.
  • Delivers polished visuals on phones and tablets of all sizes.

- **Theming**
  • **Theme Tailor** provides type-safe theme definitions (colors, typography, spacing).
  • Changes in theme variables propagate across the app at compile time, reducing styling errors.

- **Navigation**
  • **GoRouter** enables declarative routing, nested routes, deep linking, and bottom-navigation via `StatefulShellRoute`.
  • Simplifies page transitions and back-stack management in a predictable way.

- **State Management & Hooks**
  • **Riverpod** for global state and dependency injection—promotes testable, modular code.
  • **Flutter Hooks** to extract reusable stateful logic into hooks (e.g., a custom `useQuery` hook for data fetching).

These technologies work together to create fast, user-friendly interfaces and make it easy for developers to maintain and extend the UI.

## Backend Technologies

- **Networking & Data Layer**
  • **Dio** as the HTTP client, with interceptors for logging, error handling, and token injection.
  • **Repository Pattern** separates API calls from UI logic, improving testability and flexibility.
  • Built-in mocking toggle (`kMockApi`) lets developers switch between real and fake data effortlessly.

- **Local Data Persistence**
  • **Flutter Secure Storage** for sensitive data (e.g., authentication tokens).
  • **Shared Preferences** for lightweight key-value storage (e.g., user settings).

- **Data Modeling & Serialization**
  • **Freezed** for immutable data classes with auto-generated equality and copy methods.
  • **json_serializable** for converting between Dart objects and JSON, minimizing manual parsing.

These components ensure secure handling of user data, reliable network communication, and a clear separation of concerns when managing data sources.

## Infrastructure and Deployment

- **Version Control & Git Hooks**
  • **Git** (e.g., hosted on GitHub or GitLab) tracks and manages code changes.
  • **Husky** and **Commitlint** enforce pre-commit linting and conventional commit messages, keeping the codebase clean.

- **Code Generation Workflow**
  • **build_runner** drives code generation for Freezed models, Riverpod providers, Slang translations, and asset references.
  • **flutter_gen** and companion builders eliminate boilerplate, letting developers focus on feature work.

- **Build & Release**
  • Flutter’s CLI (`flutter build apk`, `flutter build ipa`) produces release-ready binaries.
  • Integrates with App Store Connect and Google Play for streamlined publishing.

This setup promotes high code quality, consistent builds, and an easy path from development to production.

## Third-Party Integrations

- **Slang** for type-safe internationalization, generating validated translation classes at build time.
- **Theme Tailor** for compile-time theming support.
- **Dio Interceptors** for centralized logging, error handling, and automatic token management.
- **Mocking Strategy** (`kMockApi`) to switch between real and fake backend responses during development or testing.
- **Linting Packages** (`flutter_lints`, `custom_lint`, `riverpod_lint`) to enforce coding standards and best practices.

These integrations add powerful features without reinventing the wheel, boosting both developer speed and app reliability.

## Security and Performance Considerations

- **Secure Storage**
  • Sensitive tokens and credentials are stored in **Flutter Secure Storage** to prevent unauthorized access.

- **Authentication Flow**
  • **Dio** interceptors automatically attach bearer tokens to API requests, ensuring secure communication.

- **Static Analysis & Type Safety**
  • Extensive code generation and lints catch errors at compile time, reducing the risk of runtime crashes.

- **Efficient Data Fetching**
  • The custom `useQuery` hook caches responses and manages loading states, avoiding redundant network calls.

- **Responsive Rendering**
  • A well-structured widget tree and flutter_screenutil keep animations and interactions smooth across devices.

By combining these measures, the template delivers both robust security and a fast, smooth user experience.

## Conclusion and Overall Tech Stack Summary

This Flutter template uses a carefully chosen set of technologies to accelerate development and ensure a production-ready foundation:

- **UI & UX:** Flutter, Dart, GoRouter, Riverpod, Flutter Hooks, Theme Tailor, flutter_screenutil
- **Networking & Data:** Dio, Repository Pattern, Freezed, json_serializable, Flutter Secure Storage, Shared Preferences
- **Code Quality & Generation:** build_runner, flutter_gen, slang_build_runner, Freezed, Riverpod generators
- **Infrastructure:** Git + Husky + Commitlint, Flutter CLI for builds, ready for App Store & Play Store releases

By emphasizing a feature-first architecture, type safety, and a rich developer toolchain, this template stands out as a robust starting point for building scalable, maintainable, and high-quality mobile applications.