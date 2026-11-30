# AgriAI Authentication Audit

## Findings before implementation

- The Flutter project has no login, registration, or password-reset screens. Startup and onboarding navigate directly to the dashboard.
- The FastAPI router exposes no authentication endpoints. The SQLAlchemy schema contains diagnosis records only; there is no user model, password hashing, token signing, or role authorization.
- The app has no authentication service, token persistence, session restoration, or logout flow. `SharedPreferences` currently stores non-sensitive preferences, and the profile provider starts with a sample farmer profile.
- Locale state is wired through `AppProvider` to `MaterialApp`, and the selected locale is persisted. However, the existing screens use literal English text, so those strings cannot change with the locale. The language selector itself is also hardcoded.
- Three ARB files and generated Flutter localization classes already exist. The supported framework can be retained and extended for authentication.
- No configured email-delivery or password-reset provider was found. A reset flow must not claim that email was sent unless a provider is configured.
- The repository has no `backend/tests` directory. Existing tests are under the repository-level `tests` directory; Flutter has a single startup smoke test.

## Implementation implications

Authentication requires adding a user table and endpoints, secure password hashing and signed expiring tokens, secure client-side token storage, localized auth screens, and an explicit authenticated startup/logout flow. Demo seeding must remain opt-in and must use environment-provided credentials without resetting an existing account.

## Verification passes

### Pass 1: implementation audit

- Login, registration, and password-reset request screens use generated localization getters rather than literal `Text` strings.
- English, Gujarati, and Hindi ARB files have matching keys; locale changes update the current widget tree and selected locale is persisted.
- The client uses the real `/api/auth` endpoints. Tokens are held in memory and stored in secure storage only when “Remember me” is enabled.
- The backend uses a unique database email constraint, Argon2 hashes, farmer-only registration, expiring signed tokens, protected profile endpoints, and logout revocation.
- Demo seeding is opt-in via environment variables; no demo password is embedded in Flutter or committed setup examples.
- Existing diagnosis routes are unchanged and remain public. Password reset is explicitly unavailable until email delivery is configured.

### Pass 2: independent QA audit

- Flutter tests cover English/Gujarati/Hindi switching, language persistence, validation, password visibility, registration defaults and mismatch, duplicate-submit protection, startup routing, token restore, and expired-token cleanup.
- Backend tests cover registration and uniqueness, role assignment, password hashing/policy, successful/invalid login, protected profile access, expiry, logout revocation, profile completion, reset-not-configured behavior, and migration from the earlier inline-profile schema.
- Backend diagnosis, integration, and database regression tests were run alongside the authentication suite.
- No live Android device, production deployment, email service, or external database was available; these were not represented as tested.
