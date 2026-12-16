# totalX

A Flutter user management and mobile authentication application built with **Strict MVVM Architecture**, **Provider** state management, **GoRouter** navigation, **SQLite** local persistence, and **MSG91 OTP Widget SDK**.

---

## Features

- **Mobile Authentication (MSG91 OTP SDK):** Country code picker (`+91` default) and 6-digit OTP verification using `sendotp_flutter_sdk` (`OTPWidget`), with `SharedPreferences` session persistence and automatic `GoRouter` redirection on app restart.
- **Add User:** Modal dialog (`AddUserDialog`) with Name, Age, Phone Number validation, and Camera/Gallery photo selection (`image_picker`).
- **Local Persistence (SQLite):** Users are stored locally in SQLite (`sqflite`) using centralized, parameterized queries (`DbQueries`) and `DatabaseHelper`.
- **Search User:** Real-time debounced search (`300ms`) by **Name** or **Phone Number** directly via SQLite `LIKE` queries.
- **Age Category Sorting:** Bottom sheet (`SortSheet`) filtering by `All`, `Age: Elder (60+)`, and `Age: Younger (< 60)`.
- **Lazy Loading:** Paginated fetching (`10` users per batch) triggered automatically via `ScrollController` in `HomeScreen`.
- **Current Location Header:** Displays the user's current `City, State` via `geolocator` + `geocoding`, with permission/GPS error handling and quick Settings/Retry actions.
- **Empty, Error & Logout States:** Inline `StateMessageView` with Retry/Clear Filters, pull-to-refresh, and Logout confirmation dialog that clears both SQLite data and `SharedPreferences` auth session.
- **Responsive UI & Branding:** Scaled with `flutter_screenutil`, custom `Montserrat` typography, launcher icons (`flutter_launcher_icons`), and native splash screen (`flutter_native_splash`).

---

## Architecture (MVVM + Provider)

The project follows a strict **MVVM (Model–View–ViewModel)** pattern:

1. **Views (`lib/views/`)** — Pure UI widgets and screens. They contain zero business logic or direct DB/API calls; they observe state via `context.watch<T>()` and trigger actions via `context.read<T>()`.
2. **ViewModels (`lib/view_models/`)** — `AuthViewModel` and `UserViewModel` extend `ChangeNotifier`, manage UI state (`isLoading`, `errorMessage`, lists, filters, location), and catch errors via `ErrorHandler.getMessage(e)`.
3. **Repositories (`lib/data/repositories/`)** — `UserRepository` coordinates validation and paginated data access between ViewModels and the local SQLite database.
4. **Local Data & Services (`lib/data/local/`, `lib/core/services/`)** — `DatabaseHelper` + `DbQueries` handle SQLite operations; `Msg91AuthService`, `LocationService`, and `ImagePickerService` handle external SDKs/device APIs and throw typed `AppException` subclasses.
5. **Routing (`lib/core/routes/app_router.dart`)** — `GoRouter` listens to `AuthViewModel` to manage auth/home redirects and screen navigation.

---

## Folder Structure

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── api_constants.dart
│   │   ├── app_colors.dart
│   │   ├── app_constants.dart
│   │   └── app_strings.dart
│   ├── errors/
│   │   ├── app_exception.dart
│   │   └── error_handler.dart
│   ├── routes/
│   │   └── app_router.dart
│   ├── services/
│   │   ├── image_picker_service.dart
│   │   ├── location_service.dart
│   │   └── msg91_auth_service.dart
│   └── utils/
│       └── validators.dart
├── data/
│   ├── local/
│   │   ├── database_helper.dart
│   │   └── db_queries.dart
│   ├── models/
│   │   └── user_model.dart
│   └── repositories/
│       └── user_repository.dart
├── view_models/
│   ├── auth_view_model.dart
│   └── user_view_model.dart
└── views/
    ├── screens/
    │   ├── home_screen.dart
    │   ├── mobile_login_screen.dart
    │   ├── verify_code_screen.dart
    │   └── welcome_screen.dart
    └── widgets/
        ├── add_user_dialog.dart
        ├── app_button.dart
        ├── auth_layout.dart
        ├── icon_tile.dart
        ├── labeled_text_field.dart
        ├── loading_indicator.dart
        ├── location_header.dart
        ├── otp_field.dart
        ├── phone_field.dart
        ├── sort_sheet.dart
        ├── state_message_view.dart
        ├── step_badge.dart
        ├── user_card.dart
        └── user_search_bar.dart
```

---

## How to Run

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Configure MSG91 credentials
Create a `.env.json` file in the project root (ignored by Git):
```json
{
  "MSG91_WIDGET_ID": "your_msg91_widget_id",
  "MSG91_AUTH_KEY": "your_msg91_widget_auth_token"
}
```

### 3. Run the app
```bash
flutter run --dart-define-from-file=.env.json
```
Or pass keys inline:
```bash
flutter run \
  --dart-define=MSG91_WIDGET_ID=your_msg91_widget_id \
  --dart-define=MSG91_AUTH_KEY=your_msg91_widget_auth_token
```

---

## Testing & Verification

Run static analysis and all 58 unit/widget tests:
```bash
flutter analyze
flutter test
```

---

## Build Release APK

```bash
flutter build apk --release --dart-define-from-file=.env.json
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`
