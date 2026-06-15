# Daily Expense Track

A basic Flutter Android app for saving and viewing daily expenses offline.

## Features

- Login screen with email and password
- Create account screen with name, email, password, and confirm password
- Basic validation for required fields, email format, and password length
- Local account and expense storage using SharedPreferences
- Keeps the current user logged in after closing the app
- Logout button
- Dashboard with welcome message, today's total, and overall total
- Add expense form with title, amount, category, date, and notes/context
- Expense list with cards
- Expense details screen
- Delete expenses
- Each user only sees their own expenses
- Works offline with no Firebase and no backend

## How to Run

```bash
flutter pub get
flutter run
```

## How to Build APK

```bash
flutter build apk --release
```

The release APK will be created at:

```text
build/app/outputs/flutter-apk/app-release.apk
```
