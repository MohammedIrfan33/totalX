abstract final class AppStrings {
  static const String appName = 'totalX';

  // Auth messages
  static const String invalidPhone = 'Enter a valid mobile number';
  static const String missingAuthKey =
      'MSG91 Auth Key is not configured. Pass MSG91_AUTH_KEY via --dart-define.';
  static const String missingWidgetId =
      'MSG91 Widget ID is not configured. Pass MSG91_WIDGET_ID via --dart-define.';
  static const String missingReqId =
      'OTP session expired. Please request a new verification code.';
  static const String otpSentSuccess = 'Verification code sent successfully.';
  static const String otpResentSuccess = 'Verification code resent successfully.';
  static const String otpVerificationFailed = 'Invalid or expired verification code.';
  static const String retry = 'Retry';

  // Error messages
  static const String networkError =
      'No internet connection. Please check your network and try again.';
  static const String timeoutError =
      'Request timed out. Please try again.';
  static const String storageError =
      'Unable to access local storage.';
  static const String genericError =
      'Something went wrong. Please try again.';

  // Home screen strings
  static const String defaultLocation = 'Kozhikode, Kerala';
  static const String usersListTitle = 'Users Lists';
  static const String searchByNameHint = 'Search by name or phone';
  static const String noUsersFound = 'No users found';
  static const String noUsersSubtitle = 'Tap + to add a new user.';
  static const String noFilteredUsersSubtitle =
      'Try clearing your search or sort filter.';
  static const String clearFilters = 'Clear filters';
  static const String filterTitle = 'Sort';
  static const String filterAll = 'All';
  static const String filterElder = 'Age: Elder';
  static const String filterYounger = 'Age: Younger';

  // Location strings
  static const String openSettings = 'Settings';
  static const String locationServicesDisabled =
      'Location services are disabled. Please enable GPS.';
  static const String locationPermissionDenied =
      'Location permission denied. Tap Retry to allow.';
  static const String locationPermissionDeniedForever =
      'Location permission permanently denied. Enable it in Settings.';
  static const String locationFetchFailed =
      'Unable to fetch current location.';

  // Add user dialog strings
  static const String addNewUserTitle = 'Add A New User';
  static const String nameLabel = 'Name';
  static const String ageLabel = 'Age';
  static const String phoneLabel = 'Phone Number';
  static const String cancelLabel = 'Cancel';
  static const String saveLabel = 'Save';
  static const String enterNameError = 'Enter a name';
  static const String enterValidAgeError = 'Enter a valid age';
  static const String choosePhotoSource = 'Choose photo source';
  static const String cameraLabel = 'Camera';
  static const String galleryLabel = 'Gallery';
  static const String imagePickFailed =
      'Unable to pick image. Please check camera or gallery permissions.';

  // Logout strings
  static const String logoutTitle = 'Log out';
  static const String logoutConfirmMessage =
      'Are you sure you want to log out?';
}
