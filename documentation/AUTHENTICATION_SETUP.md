# Authentication Setup and Test Guide

## What is implemented

- Flutter login, registration, and password-reset request screens. Login and registration provide an English/Gujarati/Hindi language picker; the saved locale updates the current route immediately and persists between launches.
- FastAPI `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me`, `PUT /api/auth/profile`, `POST /api/auth/logout`, `POST /api/auth/forgot-password`, and `POST /api/auth/reset-password`.
- Argon2id password hashes, normalized unique email addresses and unique farmer mobile numbers, farmer-only public registration, short-lived signed access tokens, and database-backed token revocation at logout. Passwords and password hashes are never sent back to the client.
- Registration validates email syntax and WhatsApp-number format. Farmers can opt in to a Meta WhatsApp confirmation after account creation and manage that consent in their profile. A delivery failure does not undo a successful registration.
- Authentication tokens are stored with Flutter Secure Storage only when “Remember me” is selected. Otherwise, the token remains in memory for the current app session. Passwords are never stored locally.
- The login screen's settings icon opens backend connection setup before sign-in. The offline demo login has been removed; old offline demo profile data is cleared at startup.
- Authentication credentials and bearer tokens are sent only over HTTPS, except to localhost and the Android emulator host in debug builds. Android release builds disable cleartext traffic.
- Farmer profile data is stored separately from authentication credentials. The profile screen lets farmers update their registration details, including email, mobile number, name, and location, along with farm details.
- Integrated diagnosis requests made with a valid farmer token save an owner and farmer-details snapshot with the generated PDF. `GET /api/reports/mine` lists only that account's downloadable reports; older reports without an owner cannot be safely assigned to an account.
- Password reset uses an emailed, one-time 8-digit code with a short expiry, attempt limit, and resend cooldown. Responses do not reveal whether the email address is registered. Successful password resets invalidate existing access tokens.
- `POST /api/reports/{record_id}/whatsapp` sends an owned report PDF to the opted-in farmer's WhatsApp number. The endpoint checks ownership and uploads the PDF directly from the backend to Meta; report files are not exposed through a public static route.

The existing agricultural diagnosis API and its CNN, Grad-CAM, XGBoost, SHAP, and recommendation features are unchanged. Integrated analysis remains usable without signing in, but those unowned reports are not included in an account's personal report list.

## Database

On startup SQLAlchemy `create_all` creates `users`, `farmer_profiles`, and `revoked_auth_tokens` if they do not exist. Email and mobile-number uniqueness are enforced by database indexes in SQL and MongoDB. If existing farmer profiles contain duplicate mobile numbers, resolve those duplicates before starting the updated backend; startup fails rather than silently running without the unique index. Existing diagnosis rows are retained, and new ownership/detail columns are added; older reports remain unassigned. The seed script does not reset or overwrite an existing account.

## Configure Meta WhatsApp Cloud API

Set `META_WHATSAPP_ACCESS_TOKEN`, `META_WHATSAPP_PHONE_NUMBER_ID`, and the template names in `backend/.env` or the deployment secret manager. The access token needs the WhatsApp Business Messaging permission and the phone number ID must belong to the connected WhatsApp Business account. Keep the token private and never commit `.env`.

Create and get approval for two utility templates in WhatsApp Manager:

- `agriai_registration_success`: body text with one placeholder for the farmer name.
- `agriai_diagnostic_report`: a document/PDF header and body text with placeholders for farmer name and sample ID.

Create approved language variants for English (`en_US`), Gujarati (`gu`), and Hindi (`hi`) if those locales should receive localized template messages. Set the matching names with `META_WHATSAPP_REGISTRATION_TEMPLATE` and `META_WHATSAPP_REPORT_TEMPLATE`; set `META_WHATSAPP_API_VERSION` if your Meta app uses a different supported Graph API version. Business-initiated registration and report messages use approved templates. If WhatsApp is not configured, accounts still register, but the response indicates that no confirmation was sent; report delivery returns a configuration error.

Report PDFs are uploaded by the backend to Meta's media endpoint and then attached by media ID to the approved report template. The backend does not publish report files to a public static URL.

SMTP is still used for password-reset codes. Configure the SMTP values below for port 587 (STARTTLS) or 465 (SSL); `SMTP_SENDER` must be accepted by the provider. For Gmail, use an app password rather than an account password.

## Configure and run the backend (PowerShell)

From the repository root:

```powershell
Set-Location backend
$env:AUTH_SECRET_KEY = python -c "import secrets; print(secrets.token_urlsafe(48))"
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

Keep the generated signing key stable across backend restarts if users should retain their sessions. Store a long, random `AUTH_SECRET_KEY` in the deployment secret manager in production. Authentication login and token verification intentionally fail closed when it is missing or shorter than 32 characters. `AGRIAI_ACCESS_TOKEN_EXPIRE_MINUTES` may be set from 1 through 1440 (default 60).

## Run the Flutter app

From the repository root:

```powershell
Set-Location frontend
flutter pub get
flutter run
```

The default Android emulator API URL is `http://10.0.2.2:8000/api` for debug builds. The app allows HTTP credentials only to local development endpoints; use HTTPS for LAN, physical-device, and production servers. Android release builds block cleartext traffic.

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
