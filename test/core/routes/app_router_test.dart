import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totalx/core/constants/app_constants.dart';
import 'package:totalx/core/services/location_service.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/data/repositories/user_repository.dart';
import 'package:totalx/main.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/views/screens/home_screen.dart';
import 'package:totalx/views/screens/mobile_login_screen.dart';
import 'package:totalx/views/screens/verify_code_screen.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

class _FakeUserRepository extends UserRepository {
  @override
  Future<List<AppUser>> fetchUsers({
    required int page,
    int limit = AppConstants.pageSize,
    String query = '',
    AgeFilter filter = AgeFilter.all,
  }) async {
    if (page > 0) return const [];
    return const [AppUser(id: '1', name: 'Martin Dokidis', age: 34)];
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'navigates Welcome -> MobileLogin -> VerifyCode -> Home using AuthViewModel',
      (tester) async {
    final mockService = Msg91AuthService(
      widgetId: 'test_widget',
      authKey: 'test_key',
      initializeWidget: (_, _) {},
      sendOtpCall: (_) async => {'type': 'success', 'message': 'req_123'},
      verifyOtpCall: (_) async => {'type': 'success'},
    );

    final mockLocation = LocationService(
      isLocationServiceEnabled: () async => true,
      checkPermission: () async => LocationPermission.whileInUse,
      getCurrentPosition: () async => Position(
        longitude: 75.7804,
        latitude: 11.2588,
        timestamp: DateTime(2026),
        accuracy: 10,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      ),
      placemarkLookup: (_, _) async => const [
        Placemark(locality: 'Kozhikode', administrativeArea: 'Kerala'),
      ],
    );

    await tester.pumpWidget(
      MyApp(
        authService: mockService,
        locationService: mockLocation,
        userRepository: _FakeUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);

    final continueButton = find.text('Continue With Mobile Number');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.byType(MobileLoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5550001234');
    final sendButton = find.text('Send code');
    await tester.ensureVisible(sendButton);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    expect(find.byType(VerifyCodeScreen), findsOneWidget);
    expect(find.text('+91 (•••) •••-1234.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    final verifyButton = find.text('Verify code');
    await tester.ensureVisible(verifyButton);
    await tester.tap(verifyButton);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets(
      'opens directly on HomeScreen when session is already logged in',
      (tester) async {
    SharedPreferences.setMockInitialValues({'auth_is_logged_in': true});

    final authViewModel = AuthViewModel(Msg91AuthService());
    await authViewModel.checkSession();

    final mockLocation = LocationService(
      isLocationServiceEnabled: () async => true,
      checkPermission: () async => LocationPermission.whileInUse,
      getCurrentPosition: () async => Position(
        longitude: 75.7804,
        latitude: 11.2588,
        timestamp: DateTime(2026),
        accuracy: 10,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      ),
      placemarkLookup: (_, _) async => const [
        Placemark(locality: 'Kozhikode', administrativeArea: 'Kerala'),
      ],
    );

    await tester.pumpWidget(
      MyApp(
        authViewModel: authViewModel,
        locationService: mockLocation,
        userRepository: _FakeUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
  });
}
