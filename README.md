# Southsea Cinema

A Flutter coursework app for the University of Portsmouth's Programming
Applications and Programming Languages module.

## Features

- Browse the Southsea Cinema film catalogue and choose ticket quantities.
- Review and edit the basket, then save a numbered demo booking.
- See past bookings below the basket, newest first.
- Save a customer profile and switch between light and dark mode.

The catalogue comes from `assets/data/movies.json`. Checkout simulates a booking
without taking a payment. SQLite stores bookings on the device and adds two
sample bookings the first time the database opens. New bookings include
individual films, quantities and prices. Older bookings retain their summaries
and totals. Profile and appearance preferences use `SharedPreferencesAsync`.

## Run on Android

Use Flutter, Android Studio and an Android emulator or physical Android device.
See the [Flutter Android setup guide][android] for the SDK and emulator setup.

From the project folder, with the emulator running or the device connected:

```powershell
flutter doctor --android-licenses
flutter doctor
flutter pub get
flutter devices
flutter run -d <android-device-id>
```

Replace `<android-device-id>` with the Android ID from `flutter devices`, such
as `emulator-5554`. Use Android for the app's SQLite booking flow.

## Run tests

The model, SQLite and widget tests run on the development computer.

```powershell
dart analyze
flutter test
flutter test --coverage
```

Open `coverage/lcov.info` with the Flutter Coverage extension in VS Code. The
report is generated locally and ignored by Git. Folder names under `test/`
mirror the corresponding app code, with shared test fixtures under
`test/support/`.

## Check persistence on Android

1. Book tickets, open **My Basket**, and note the booking number and total.
2. Open **My Settings**, save a profile and toggle **Light mode**.
3. Fully stop and reopen the app. Check the booking, profile and appearance.
4. To verify the database upgrade, first save a booking on the Worksheet 7
   version. Run the Worksheet 8 version on the same device with the same app
   ID and app storage. Verify the older summary and total, then make a booking
   with both films and check its itemised details.

## Development disclosure

Codex assisted with the Worksheet 7 and 8 implementation, tests and
documentation. The stage patches show the changes for review.

[android]: https://docs.flutter.dev/platform-integration/android/setup
