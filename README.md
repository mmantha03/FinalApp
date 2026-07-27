# Campus Budget

Campus Budget is a Flutter app for tracking monthly income and expenses. It
helps students see where their money is going and how much of their monthly
budget is left.

## Demo Video
https://youtu.be/aYJqqSfriOE

## Main Features

- Add income and expense transactions
- Edit or delete saved transactions
- Search and filter by type or category
- View monthly totals and budget progress
- Compare spending across categories
- Save transactions and the monthly budget on the device
- Handle loading, empty, validation, and storage error states

## Platform

Flutter for Android and iOS.

## Setup

1. Install Flutter and confirm the installation with `flutter doctor`.
2. Open the project folder in VS Code.
3. Run `flutter pub get`.

## Run

Connect a device or start an emulator, then run:

```bash
flutter run
```

For a browser preview, run:

```bash
flutter run -d chrome
```

## Packages

- `provider` for shared state
- `shared_preferences` for local storage
- `intl` for dates and currency formatting
