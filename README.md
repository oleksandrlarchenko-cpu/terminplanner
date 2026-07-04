# Terminplanner

Flutter mobile app for managing appointments, clients, services, users, logs, and revenue stats.

## Demo login
- `admin@demo.com` / `admin123`
- `anna@demo.com` / `123456`
- `mila@demo.com` / `123456`

## What is implemented
- Login with local session persistence
- Calendar view with Google Calendar-style time slots and denser appointment cards
- Long press on the calendar grid to create a new appointment at the selected day/time
- End time selection uses a time-only picker for the same start date
- 24-hour time format everywhere in the calendar
- Horizontal user line with enable/disable toggles to show/hide each user's appointments
- Drag and drop appointments by time, not only by day
- Clients, services, and users CRUD
- Language switching: Ukrainian, German, English
- Manager-only user creation and statistics
- Change log and SMS reminder placeholder logic

## Run locally
1. Install Flutter SDK and ensure `flutter` is in `PATH`.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Firebase
The app currently uses local persistence so it can run immediately. To connect Firebase later, replace the storage layer in `lib/src/app_state.dart` with Firestore/Auth integration.
