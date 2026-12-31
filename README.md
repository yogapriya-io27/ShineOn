# ShineOn Car Wash

A fresh Flutter application for discovering car-wash services and booking an
appointment by service, date, time, and vehicle. This is a front-end MVP with
in-memory booking state; it does not yet connect to a backend, payments, or
live availability.

## Architecture

The Dart package is `shineon_car_wash`; the Android application ID is
`com.shineon.carwash`. The app separates screens, reusable widgets, models,
service data, and shared utilities into top-level folders under `lib/`.

```text
lib/
  main.dart
  app/
    shineon_app.dart
  screens/
    main_shell.dart
    home_screen.dart
    services_screen.dart
    booking_screen.dart
    booking_confirmation_screen.dart
    bookings_screen.dart
    profile_screen.dart
  widgets/
    service_card.dart
  models/
    car_wash_service.dart
    wash_booking.dart
  services/
    service_catalog.dart
  utils/
    app_theme.dart
test/
  widget_test.dart
```

### Dependencies

- Flutter SDK and `material_ui` for Material widgets.
- `flutter_test` and `flutter_lints` for tests and static analysis.
- Android uses Flutter-managed compile/target SDK levels, Java/Kotlin 17, and
  the `com.shineon.carwash` application ID.

## Royal blue and silver design system

The shared tokens live in `lib/utils/app_theme.dart`; reusable presentation
primitives live in `lib/widgets/app_components.dart`.

- **Palette:** royal blue `#2457C5` for primary actions and selection; deep blue
  `#142B57` for prominent text and hero surfaces; silver `#C8D0DC` and light
  silver `#E8ECF2` for borders, icon tiles, and supporting surfaces; cool gray
  `#65748B` for secondary text; white cards on a soft `#F4F6FA` canvas.
- **Typography:** Roboto with a bold 28–36 px display/headline scale, 20 px
  section titles, 16 px card titles/body, and 12–14 px supporting labels.
- **Buttons:** shared 52 px high rounded primary buttons, silver-toned
  secondary buttons, and silver-outline actions. `AppButton` provides primary,
  secondary, and outline variants with optional icons and full-width layout.
- **Cards and icons:** white cards use an 18 px radius and subtle silver
  outline; icon tiles use silver fills and consistent royal-blue icons.
- **Spacing and shape:** `AppSpacing` defines a 4–40 px rhythm; `AppRadius`
  standardizes control, card, panel, and pill corners.
- **Responsive layout:** `AppPage` applies safe areas, consistent adaptive
  gutters, and a maximum content width. Wide screens get more breathing room;
  phones retain compact page margins. Booking forms and confirmation content
  use narrower maximum widths for legibility.
- **Reusable pieces:** `AppPage`, `AppCard`, `AppButton`, `AppSectionHeader`,
  and `AppIconTile` keep screen-level styling consistent.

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