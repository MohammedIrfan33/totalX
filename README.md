# totalX

A Flutter user management application built with **MVVM** architecture and **Provider** state management.

## Features
- **Mobile Authentication (MSG91):** Send and verify OTP using MSG91 APIs (with local fallback when `MSG91_AUTH_KEY` is not set).
- **Add User:** Add users with Name, Phone Number, Age, and Profile Image (`image_picker`).
- **Search User:** Real-time search by Name or Phone Number.
- **Age Category Sorting:** Filter by `All`, `Age: Older (> 60)`, and `Age: Younger (<= 60)`.
- **Lazy Loading:** Paginated user fetching (`AppConstants.pageSize = 10`) triggered on scroll.
- **Centralized Error Handling:** Typed `AppException` hierarchy and `ErrorHandler` mapper.

## Running the App

```bash
flutter pub get
flutter run --dart-define=MSG91_AUTH_KEY=your_key --dart-define=MSG91_TEMPLATE_ID=your_template_id
```

If `--dart-define` values are omitted, the app runs in local demo mode for OTP verification.
