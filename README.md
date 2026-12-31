# ShineOn Car Wash

A fresh Flutter application for discovering car-wash services and booking an
appointment by service, date, time, and vehicle. This is a front-end MVP with
in-memory booking state; it does not yet connect to a backend, payments, or
live availability.

## Architecture

The app uses a feature-first structure. Screens own presentation and local
interaction state; the navigation shell coordinates top-level tabs and keeps
newly-created bookings available during the current app session.

```text
lib/
  main.dart
  app/
    shineon_app.dart
  core/
    theme/
      app_theme.dart
  features/
    navigation/presentation/
      main_shell.dart
    home/presentation/
      home_screen.dart
    services/
      data/service_catalog.dart
      domain/car_wash_service.dart
      presentation/services_screen.dart
      presentation/widgets/service_card.dart
    booking/
      domain/wash_booking.dart
      presentation/booking_screen.dart
      presentation/booking_confirmation_screen.dart
    bookings/presentation/
      bookings_screen.dart
    profile/presentation/
      profile_screen.dart
test/
  widget_test.dart
```

### Dependencies

- Flutter SDK and Material 3 for app and UI.
- `flutter_test` and `flutter_lints` for tests and static analysis.
- No third-party runtime packages are needed for this starter. Add routing,
  state-management, localization, and API packages once production needs are
  defined, rather than introducing unused dependencies.

## MVP screens and essential features

1. **Home** — ShineOn introduction, booking action, and featured services.
2. **Services** — service descriptions, durations, and prices; selecting a
   service opens booking with it preselected.
3. **Appointment booking** — choose a wash, select a day in the next week,
   choose a time, select a vehicle type, review the total, and confirm.
4. **Confirmation** — appointment summary and confirmation reference.
5. **Bookings** — empty state and session-local appointment list.
6. **Profile** — starter entry points for vehicles, preferred location, and
   customer support.

## Development plan

1. **Product decisions** — confirm service catalog/prices, business hours,
   appointment durations and buffers, locations, cancellation rules, currency,
   and required customer/vehicle fields.
2. **Foundation** — finalize branding and design tokens, responsive layouts,
   navigation conventions, environment configuration, and app flavors.
3. **Booking domain** — define service, vehicle, availability, appointment, and
   booking status models; validate slots and prevent double booking.
4. **Backend integration** — add authenticated APIs/repositories for catalog,
   locations, availability, booking creation, and booking history; replace
   demo data and in-memory state.
5. **Customer and vehicle management** — add sign-in, profile/contact details,
   saved vehicles, and account recovery.
6. **Payments and communications** — integrate a selected payment provider,
   receipts, booking confirmations/reminders, and cancellation/rescheduling.
7. **Quality and release** — add unit/widget/integration tests, accessibility
   and localization checks, analytics/observability, CI, store metadata, and a
   staged rollout.

## Run and validate

```powershell
flutter pub get
flutter run
flutter test
flutter analyze
```