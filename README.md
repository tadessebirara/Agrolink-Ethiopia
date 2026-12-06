<img width="1254" height="1254" alt="agrolink" src="https://github.com/user-attachments/assets/62576266-e22f-4409-b0e7-7b43178e484d" />




# AgroLink Ethiopia

AgroLink is a Flutter demonstration app for connecting Ethiopian farmers, buyers, suppliers, traders, field agents, and agricultural experts. It is designed to present the main user journeys from the project SRS without a backend service.

## Run the demo

Requirements: Flutter SDK compatible with the `pubspec.yaml` SDK constraint and a connected Android, iOS, desktop, or web target.

```powershell
flutter pub get
flutter run
```

The app opens on the onboarding screen. Continue to sign in or create a temporary demo profile. The demo sign-in accepts a seeded account email and a password of at least four characters; it does not verify a real password. New sign-up profiles exist in memory for the current app session.

## Demo accounts

Use any password with four or more characters for the seeded accounts.

| Role | Demo email |
| --- | --- |
| Farmer | `abebe.kebede@demo.agrolink.et` |
| Field agent | `samuel.bekele@moa.gov.et` |
| Supplier | `tadesse@ethioagriinputs.com` |
| Trader | `yonas@ethiopiagraintrade.com` |
| Expert | `abebe.mekonnen@eiar.gov.et` |
| Buyer | `meron@addisfoodprocessing.com` |

## Demo journeys

- **Farmer:** browse market listings, submit a purchase request, browse experts, ask questions, and request a consultation.
- **Buyer:** discover listings and track purchase requests.
- **Supplier and trader:** manage demo listings and review requests.
- **Expert:** review farmer questions, submit answers, and progress consultation requests.
- **Field agent:** view assigned farmers, register a farmer with consent, and create a listing on a farmer’s behalf with consent recorded.
- **All roles:** explore profile, notifications, settings, and local sample conversations.

Order and consultation status changes are constrained to the available demo transitions. Listings, messages, requests, profile edits, preferences, and consent records are held in memory. Restarting the app resets demo changes.

## Architecture

The UI uses Flutter Material 3 and Riverpod. Feature code is grouped by role and workflow. Repository interfaces separate UI state from the in-memory `Demo*Repository` implementations, so a backend can be added later without making network calls in this demo.

Localization files are maintained in `lib/core/localization` for English and Amharic. The demo supports switching between those locales; some feature copy remains English.

## Demo boundaries

- No API, database, payment processing, real authentication, or cloud persistence is connected.
- Chat, order, expert, consultation, and notification data are sample content.
- Calls, file uploads, and camera access are preview-only or unavailable; the app does not request device permissions for them.
- Image URLs may use an internet connection. Image widgets provide an in-app fallback when images cannot load.
- The Android demo release build uses the local debug signing key; it is not configured for store distribution.
- Do not enter real personal, financial, or health information in the demo.
