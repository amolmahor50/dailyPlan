# LendLedger

A modern, mobile-first (Android & iOS) Flutter fintech application for tracking **lending, borrowing, group expense splits, interest calculations, repayments, due dates, and local financial reports**.

> **Current Phase Notice:** This is a **frontend-only** phase running on **local in-memory mock data**. No backend server, database, or cloud authentication is included. All balances and reports are computed locally from demo records and clearly labeled as Demo Mode.

---

## Key Features

1. **Dashboard**: Net balance position, Total Lent, Total Borrowed, Principal & Interest Receivable/Payable, Split Receivable, 6-month `fl_chart` activity bar chart, overdue/upcoming alerts, and recent transactions.
2. **People Management**: 12 seeded demo contacts, search, relationship filters, add/edit/delete contacts, per-person net balance and complete financial history.
3. **Lending & Borrowing**: Create, edit, and delete lending/borrowing records with customizable interest terms (None, Simple, Compound; Daily, Monthly, Yearly), live estimated interest preview, status badges, and repayment history.
4. **Split Management**: Equal, Custom Amount, and Percentage splits with retained share support, multi-participant selection, real-time allocation validation, and individual participant settlement tracking.
5. **Interest Calculator**: Interactive Simple & Compound calculator with Daily, Monthly, Yearly, and Custom duration modes plus quick demo presets.
6. **Repayments**: Record partial, full settlement, principal-only, or interest-only payments against lendings, borrowings, or split participants, with automatic status updates and digital payment receipts.
7. **Transaction Ledger**: Unified searchable ledger with filters and deep-links to underlying records.
8. **Due Management & Calendar**: Interactive month calendar highlighting overdue and upcoming due dates.
9. **Reports & Local Export**: 7 report views (Overall, Person-Wise, Lending, Borrowing, Split, Interest, Repayment) with local **PDF** and **Excel (.xlsx)** export.
10. **Settings & Profile**: Currency selector (`USD`, `INR`, `EUR`, `GBP`, `CAD`, `AUD`), date format selector, Light/Dark/System theme, demo profile editor, and one-tap Reset Demo Data.

---

## Tech Stack

- **Flutter & Dart** (Android & iOS)
- **State Management**: `flutter_riverpod`
- **Navigation**: `go_router`
- **Immutable Models**: `freezed` + `json_serializable`
- **Precision Math**: `decimal` (for exact currency & interest calculations)
- **Charts**: `fl_chart`
- **Formatting**: `intl`
- **Local Exports**: `pdf`, `excel`, `path_provider`, `share_plus`

---

## Project Structure

```text
lib/
├── core/
│   ├── router/          # GoRouter routes & mobile bottom-nav shell
│   ├── theme/           # AppColors & Light/Dark Material 3 themes
│   └── utils/           # DecimalUtils & AppFormatters
├── features/
│   ├── auth/            # Demo Login screen
│   ├── borrowing/       # Borrowing list, create/edit, details
│   ├── calculator/      # Interest Calculator
│   ├── dashboard/       # Dashboard & fl_chart analytics
│   ├── due_calendar/    # Due Calendar & upcoming/overdue list
│   ├── lending/         # Lending list, create/edit, details
│   ├── people/          # People list, details, add/edit
│   ├── repayments/      # Repayments, add payment, receipt
│   ├── reports/         # Reports dashboard, details, PDF/Excel export
│   ├── settings/        # More hub, Settings, Profile
│   ├── splits/          # Split list, builder, details, participant details
│   └── transactions/    # Searchable Transaction Ledger & details
├── mock_data/           # Consistent seeded demo data (12 people, loans, splits, repayments)
├── models/              # Freezed data models + DecimalJsonConverter
├── providers/           # Riverpod providers & derived financial state
├── repositories/        # Abstract repository interfaces & mock implementations
└── shared_widgets/      # Reusable fintech UI components & AppShell
```

---

## Setup & Run Instructions

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Generate Freezed / JSON code (if models are modified):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

3. **Run static analysis & tests:**
   ```bash
   flutter analyze
   flutter test
   ```

4. **Run on Android or iOS:**
   ```bash
   flutter run
   ```

---

## Release Builds & Performance Checks

Release builds use tree shaking by default. Keep debug symbols separate so crashes can be read later without shipping them in the app:

- **Android App Bundle (AAB) for Play Store** (R8 minify and resource shrinking are already enabled in `android/app/build.gradle.kts`):
  ```bash
  flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
  ```
- **Android APK for direct install:**
  ```bash
  flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
  ```
- **iOS:**
  ```bash
  flutter build ipa --release --obfuscate --split-debug-info=build/symbols
  ```

Performance checks to run before a release:

1. Test in release mode (`flutter run --release`) on a real low-end Android device.
2. Open Flutter DevTools and check the FPS and frame chart while scrolling each list.
3. Record startup time and CPU/RAM use from DevTools.
4. Check bundle size with `flutter build appbundle --analyze-size` or `flutter build apk --analyze-size`.
5. Keep images and fonts small: only add assets the app uses, and use SVG for icons.

---

## Future Backend Integration

See [docs/API_INTEGRATION_GUIDE.md](docs/API_INTEGRATION_GUIDE.md) for step-by-step instructions on replacing the mock repositories with real REST/GraphQL APIs without rewriting any UI screens.
