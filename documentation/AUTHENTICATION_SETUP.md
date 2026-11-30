# Authentication Setup and Test Guide

## What is implemented

- Flutter login, registration, and password-reset request screens. Login and registration provide an English/Gujarati/Hindi language picker; the saved locale updates the current route immediately and persists between launches.
- FastAPI `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me`, `PUT /api/auth/profile`, `POST /api/auth/logout`, and `POST /api/auth/forgot-password`.
- Argon2id password hashes, normalized unique email addresses, farmer-only public registration, short-lived signed access tokens, and database-backed token revocation at logout. Passwords and password hashes are never sent back to the client.
- Authentication tokens are stored with Flutter Secure Storage only when “Remember me” is selected. Otherwise, the token remains in memory for the current app session. Passwords are never stored locally.
- Farmer profile data is stored separately from authentication credentials. Initial registration is short; farm details can be completed in the profile screen.
- Password reset deliberately returns `501 password_reset_not_configured` until an email provider and one-time reset-token flow are configured. It does not claim that an email was sent.

The existing agricultural diagnosis API and its CNN, Grad-CAM, XGBoost, SHAP, and recommendation features are unchanged. Existing diagnosis endpoints remain public as before; adding account-level authorization to those endpoints requires a separate data-ownership design.

## Database

On startup SQLAlchemy `create_all` creates `users`, `farmer_profiles`, and `revoked_auth_tokens` if they do not exist. Email uniqueness is enforced by the database. Existing diagnosis data is not changed. The seed script does not reset or overwrite an existing account.

## Configure and run the backend (PowerShell)

From the repository root:

```powershell
Set-Location backend
$env:AUTH_SECRET_KEY = python -c "import secrets; print(secrets.token_urlsafe(48))"
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

Keep the generated signing key stable across backend restarts if users should retain their sessions. Store a long, random `AUTH_SECRET_KEY` in the deployment secret manager in production. Authentication login and token verification intentionally fail closed when it is missing or shorter than 32 characters. `AGRIAI_ACCESS_TOKEN_EXPIRE_MINUTES` may be set from 1 through 1440 (default 60).

## Optional local demo account (PowerShell)

In a second terminal, set the same database configuration as the backend and run from `backend`:

```powershell
$env:AGRIAI_DEMO_EMAIL = "demo@agriai.app"
$securePassword = Read-Host "Demo password" -AsSecureString
$env:AGRIAI_DEMO_PASSWORD = [System.Net.NetworkCredential]::new("", $securePassword).Password
python seed_demo_user.py
Remove-Item Env:AGRIAI_DEMO_PASSWORD
```

The optional `AGRIAI_DEMO_NAME` and `AGRIAI_DEMO_MOBILE` variables set its profile. The seed creates a `farmer` account only if that email is absent; if present, it reports that status and leaves its password unchanged. These sample credentials are for local testing only. Do not configure them in production or embed them in the Flutter app. If the database is reset, seed again using a new operator-chosen password supplied via environment variables.

## Run the Flutter app

From the repository root:

```powershell
Set-Location frontend
flutter pub get
flutter run
```

The default Android emulator API URL is `http://10.0.2.2:8000/api`. For a physical phone, connect the phone and computer to the same trusted network, run the backend on port 8000, and set the API URL in app settings to `http://<computer-LAN-IP>:8000/api`. Avoid sending credentials over untrusted networks; production deployments should use HTTPS.

## Tests

From the repository root:

```powershell
pytest tests\test_auth.py -q
Set-Location frontend
flutter test test\auth_screens_test.dart
flutter test test\auth_service_test.dart
flutter test test\widget_test.dart
flutter analyze
```

The Flutter tests exercise local form validation, English/Gujarati/Hindi switching and persistence, registration defaults, password visibility and confirmation, duplicate-submit protection, secure-token session restoration, expired-session removal, and startup routing. Backend tests use an isolated in-memory SQLite database and cover registration, duplicate email, password hashing/policy, invalid credentials, token expiration, protected profile access, logout revocation, legacy-schema migration, profile completion, and the unconfigured reset response.
