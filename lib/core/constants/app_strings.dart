/// Centralized UI strings and error messages for totalX.
class AppStrings {
  AppStrings._();

  static const String appName = 'totalX';

  // Login & OTP
  static const String loginTitle = 'Enter Phone Number';
  static const String loginSubtitle =
      'We will send you a one-time password to verify your mobile number.';
  static const String phoneHint = 'Enter 10-digit phone number';
  static const String sendOtp = 'Get OTP';
  static const String otpTitle = 'OTP Verification';
  static const String otpHint = 'Enter OTP';
  static const String verifyOtp = 'Verify';
  static const String resendOtp = 'Resend OTP';

  // Home & Users
  static const String usersListTitle = 'Users Lists';
  static const String searchHint = 'Search by name or phone';
  static const String sortTitle = 'Sort';
  static const String sortAll = 'All';
  static const String sortOlder = 'Age: Older';
  static const String sortYounger = 'Age: Younger';
  static const String noUsersFound = 'No users found';
  static const String retry = 'Retry';

  // Add User
  static const String addUserTitle = 'Add A New User';
  static const String nameLabel = 'Name';
  static const String phoneLabel = 'Phone Number';
  static const String ageLabel = 'Age';
  static const String saveUser = 'Save';
  static const String cancel = 'Cancel';
  static const String pickImage = 'Tap to select image';

  // Errors
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError =
      'No internet connection or request timed out.';
  static const String invalidPhoneError =
      'Please enter a valid 10-digit phone number.';
  static const String invalidOtpError = 'Please enter a valid OTP.';
  static const String invalidNameError = 'Please enter a valid name.';
  static const String invalidAgeError = 'Please enter a valid age (1-120).';
}
