# Security Guidelines for flutter-mobile-app-template

This document provides security best practices and recommendations tailored for the `flutter-mobile-app-template`. It maps general security principles to the specific architecture, libraries, and workflows used in this Flutter scaffold.

## 1. Authentication & Access Control

- **Secure Token Storage**  
  • Store access and refresh tokens exclusively in `flutter_secure_storage` with platform-specific encryption (Keychain on iOS, Keystore on Android).  
  • Avoid `SharedPreferences` for sensitive tokens or credentials.
- **Session Expiration & Renewal**  
  • Enforce token expiration (`exp`) checks on every API call.  
  • Implement a silent refresh flow using refresh tokens and a dedicated `TokenRepository`.  
  • Immediately revoke tokens on logout and clear secure storage.
- **Multi-Factor / Biometric Authentication**  
  • Offer optional biometric unlock (Face ID, Touch ID, Android Biometrics) when retrieving tokens from secure storage.  
  • Integrate `local_auth` plugin and handle fallback when biometrics are unavailable.
- **Role-Based Access Control (RBAC)**  
  • If your backend supports roles/claims, parse and store them securely in memory at login.  
  • Enforce server-side authorization—never trust client-side checks alone.

## 2. Input Handling & Validation

- **Client-Side Sanitization & Validation**  
  • Validate all user inputs (forms, search fields, deep links) using Dart validation logic.  
  • Sanitize text to prevent scripting: e.g., remove HTML tags or use a regex whitelist for allowed characters.
- **Prevent Injection**  
  • Do not assemble SQL or NoSQL queries on the client; rely on the backend API to use parameterized queries.  
  • When using file paths (e.g., choosing local files), validate filenames to avoid directory traversal.
- **Safe Redirects & Deep Linking**  
  • For app links or dynamic links, maintain an allow-list of valid routes.  
  • Reject or default-route any unexpected deep link targets.

## 3. Data Protection & Privacy

- **Encryption at Rest**  
  • By default, `flutter_secure_storage` encrypts data. Do not disable encryption flags.  
  • For additional local databases (e.g., SQLite), consider using SQLCipher or an encrypted ORM layer.
- **Encryption in Transit**  
  • Enforce HTTPS for all API calls via Dio.  
  • Enable TLS 1.2+ only; disable `badCertificateCallback` unless explicitly handling certificate pinning.
- **Certificate Pinning**  
  • Use packages like `flutter_ssl_pinning_plugin` or custom Dio interceptor for pubcert pinning.  
  • Pin either public keys or certificate fingerprints, and fail securely if the server certificate does not match pinned values.
- **Privacy Compliance**  
  • Collect only the minimum PII needed.  
  • Encrypt or mask logs containing sensitive fields.  
  • Provide a user setting or flow for data deletion (e.g., GDPR right to be forgotten).

## 4. API & Network Security

- **Dio Configuration & Interceptors**  
  • Centralize all request/response handling in `api_service.dart`.  
  • Implement an interceptor to automatically inject `Authorization: Bearer <token>`.  
  • Log only non-sensitive metadata (URL, status code) in production; disable verbose logging in release builds.
- **Rate Limiting & Throttling**  
  • Respect server-side rate limits. If the backend returns 429, implement exponential backoff.  
  • Optionally, throttle frequent client-side operations (e.g., search-as-you-type).
- **CORS & Preflight**  
  • Although mobile apps are not subject to browser CORS, ensure backend CORS policies restrict origins appropriately for any web-based console or debug UI.

## 5. Secure Storage & Secrets Management

- **Avoid Hardcoded Secrets**  
  • Do not embed API keys, OAuth client secrets, or service tokens in code or assets.  
  • Use build‐time environment variables (e.g., `--dart-define`) or a secrets manager in CI to inject keys securely.
- **Keystore & Key Management**  
  • For signing configuration, store Android Keystore and iOS signing certificates in a protected CI/CD vault.  
  • Do not commit `key.properties`, `.keystore`, or `.p12` files to VCS.

## 6. Application Hardening & Runtime Protection

- **Disable Debug Mode in Production**  
  • Ensure `flutter run --release` or CI builds use `--obfuscate --split-debug-info` flags.  
  • Remove or guard any `assert` calls or debug banners behind `kReleaseMode` checks.
- **Code Obfuscation**  
  • Activate Dart obfuscation (`--obfuscate`) and symbol stripping in release builds to make reverse engineering harder.
- **Runtime Checks**  
  • Detect rooted or jailbroken devices at startup (optional).  
  • Alert or restrict access if the device integrity is compromised.

## 7. Logging & Error Handling

- **Fail Securely**  
  • Catch and handle all exceptions from async calls, widgets, and navigation.  
  • Fallback UI should display generic error messages, never stack traces or sensitive data.
- **Structured Logging**  
  • Use a centralized logger (e.g., `logger` package) with log levels controlled by build flavor.  
  • Redact or exclude PII and tokens from logs.

## 8. Dependency & Package Management

- **Vet Third-Party Plugins**  
  • Only use well-maintained, popular packages with frequent updates and no known critical vulnerabilities.  
  • Check pub.dev popularity, maintenance, and open issue patterns.
- **Lockfile & Version Pinning**  
  • Commit `pubspec.lock`.  
  • Regularly run `dart pub outdated` and update dependencies in a controlled manner.
- **SCA & Vulnerability Scanning**  
  • Integrate a dependency vulnerability scanner (e.g., Snyk, Dependabot) in your CI pipeline to catch CVEs.

## 9. CI/CD & Release Management

- **Secure Build Pipeline**  
  • Store secrets (keystore passwords, API keys) in your CI’s secret vault; never expose them in logs.  
  • Enforce branch protection rules; require PR reviews and passing security checks before merging.
- **Automated Testing**  
  • Include security-related tests where feasible (e.g., ensure no sensitive data in logs).  
  • Run static analysis (`flutter analyze`) and linting in CI.
- **Release Signing & Distribution**  
  • Automate APK/AAB signing with CI using injected keystore credentials.  
  • For iOS, use an Apple Developer portal integration (fastlane match) with encrypted profiles.

## 10. Monitoring & Incident Response

- **Crash Reporting & Analytics**  
  • Integrate a crash reporting tool (e.g., Sentry, Firebase Crashlytics) to capture unhandled exceptions without PII.  
  • Monitor trends in authentication failures or unusual network errors.
- **Security Incident Plan**  
  • Define a process for rotating credentials (API keys, tokens) in case of suspected compromise.  
  • Maintain an on-call list and channel for urgent security fixes.

---

By following these security guidelines, the `flutter-mobile-app-template` will be hardened against common mobile threats, ensuring a secure foundation for your cross-platform application. Always keep security in mind throughout the development lifecycle and update these practices as new risks and libraries evolve.