import 'package:go_router/go_router.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

abstract final class AppRoutes {
  static const welcome = '/welcome';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.welcome,
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => WelcomeScreen(
        onContinue: () {},
        onTerms: () {},
        onPrivacy: () {},
      ),
    ),
  ],
);
