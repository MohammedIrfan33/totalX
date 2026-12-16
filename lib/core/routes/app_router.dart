import 'package:go_router/go_router.dart';
import 'package:totalx/views/screens/mobile_login_screen.dart';
import 'package:totalx/views/screens/verify_code_screen.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

abstract final class AppRoutes {
  static const welcome = '/welcome';
  static const mobileLogin = '/mobile-login';
  static const verifyCode = '/verify-code';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.welcome,
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => WelcomeScreen(
        onContinue: () => context.push(AppRoutes.mobileLogin),
        onTerms: () {},
        onPrivacy: () {},
      ),
    ),
    GoRoute(
      path: AppRoutes.mobileLogin,
      builder: (context, state) {
        var selectedCountryCode = '+91';
        return MobileLoginScreen(
          countryCode: selectedCountryCode,
          onCountryChanged: (code) => selectedCountryCode = code,
          onSendCode: (fullNumber) => context.push(
            AppRoutes.verifyCode,
            extra: {
              'countryCode': selectedCountryCode,
              'phoneNumber': fullNumber.replaceFirst(selectedCountryCode, ''),
            },
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.verifyCode,
      builder: (context, state) {
        final args = state.extra as Map<String, String>?;
        return VerifyCodeScreen(
          countryCode: args?['countryCode'] ?? '+91',
          phoneNumber: args?['phoneNumber'] ?? '',
          onVerify: (_) {},
          onResend: () {},
        );
      },
    ),
  ],
);
