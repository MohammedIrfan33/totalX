import 'package:go_router/go_router.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/views/screens/home_screen.dart';
import 'package:totalx/views/screens/mobile_login_screen.dart';
import 'package:totalx/views/screens/verify_code_screen.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

abstract final class AppRoutes {
  static const welcome = '/welcome';
  static const mobileLogin = '/mobile-login';
  static const verifyCode = '/verify-code';
  static const home = '/home';
}

GoRouter createAppRouter(AuthViewModel authViewModel) {
  return GoRouter(
    initialLocation:
        authViewModel.isAuthenticated ? AppRoutes.home : AppRoutes.welcome,
    refreshListenable: authViewModel,
    redirect: (context, state) {
      final loggedIn = authViewModel.isAuthenticated;
      final location = state.matchedLocation;
      final isAuthRoute = location == AppRoutes.welcome ||
          location == AppRoutes.mobileLogin ||
          location == AppRoutes.verifyCode;

      if (loggedIn && isAuthRoute) {
        return AppRoutes.home;
      }
      if (!loggedIn && location == AppRoutes.home) {
        return AppRoutes.welcome;
      }
      return null;
    },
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
        builder: (context, state) => const MobileLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyCode,
        builder: (context, state) => const VerifyCodeScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
}
