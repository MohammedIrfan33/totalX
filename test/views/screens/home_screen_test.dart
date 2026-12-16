import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totalx/core/constants/app_constants.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/services/location_service.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/data/repositories/user_repository.dart';
import 'package:totalx/main.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/view_models/user_view_model.dart';
import 'package:totalx/views/screens/home_screen.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

class _FakeUserRepository extends UserRepository {
  _FakeUserRepository({List<AppUser>? seed, this.shouldFail = false})
      : _users = List<AppUser>.from(
          seed ??
              const [
                AppUser(
                  id: '1',
                  name: 'Martin Dokidis',
                  age: 34,
                  phone: '9876543210',
                ),
                AppUser(
                  id: '2',
                  name: 'Cristofer Lipshutz',
                  age: 65,
                  phone: '9988776655',
                ),
              ],
        );

  final List<AppUser> _users;
  bool shouldFail;

  @override
  Future<List<AppUser>> fetchUsers({
    required int page,
    int limit = AppConstants.pageSize,
    String query = '',
    AgeFilter filter = AgeFilter.all,
  }) async {
    if (shouldFail) {
      throw const StorageException('Database read error');
    }
    final q = query.trim().toLowerCase();
    final filtered = _users
        .where((u) =>
            (q.isEmpty ||
                u.name.toLowerCase().contains(q) ||
                u.phone.toLowerCase().contains(q)) &&
            filter.matches(u.age))
        .toList();
    final start = page * limit;
    if (start >= filtered.length) return const [];
    return filtered.sublist(start, (start + limit).clamp(0, filtered.length));
  }

  @override
  Future<void> addUser(AppUser user) async {
    _users.insert(0, user);
  }

  @override
  Future<void> clearUsers() async {
    _users.clear();
  }
}

void main() {
  testWidgets('HomeScreen loads location, users, searches, sorts, and adds user',
      (tester) async {
    final locationService = LocationService(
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
      ChangeNotifierProvider(
        create: (_) => UserViewModel(
          _FakeUserRepository(),
          locationService: locationService,
        ),
        child: ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Kozhikode, Kerala'), findsOneWidget);
    expect(find.text('Users Lists'), findsOneWidget);
    expect(find.text('Martin Dokidis'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Cristofer');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Cristofer Lipshutz'), findsOneWidget);
    expect(find.text('Martin Dokidis'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Martin Dokidis'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.filter_list));
    await tester.pumpAndSettle();

    expect(find.text('Age: Elder (60+)'), findsOneWidget);

    // Select Age: Elder (60+) and verify filtering works via Provider.
    await tester.tap(find.text('Age: Elder (60+)'));
    await tester.pumpAndSettle();
    expect(find.text('Martin Dokidis'), findsNothing);
    expect(find.text('Cristofer Lipshutz'), findsOneWidget);

    // Search by phone number.
    await tester.tap(find.byIcon(Icons.filter_list));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '987654');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Martin Dokidis'), findsOneWidget);
    expect(find.text('Cristofer Lipshutz'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // Tap FAB to open AddUserDialog and add a new user with phone.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add A New User'), findsOneWidget);

    final dialogFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogFields.at(0), 'Zara Ali');
    await tester.enterText(dialogFields.at(1), '26');
    await tester.enterText(dialogFields.at(2), '9000011111');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Zara Ali'), findsOneWidget);
  });

  testWidgets('HomeScreen displays empty state when no users exist',
      (tester) async {
    final locationService = LocationService(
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
      ChangeNotifierProvider(
        create: (_) => UserViewModel(
          _FakeUserRepository(seed: const []),
          locationService: locationService,
        ),
        child: ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => const MaterialApp(home: HomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No users found'), findsOneWidget);
    expect(find.text('Tap + to add a new user.'), findsOneWidget);
  });

  testWidgets('HomeScreen displays inline error state and retries',
      (tester) async {
    final repo = _FakeUserRepository(shouldFail: true);
    final locationService = LocationService(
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
      ChangeNotifierProvider(
        create: (_) => UserViewModel(repo, locationService: locationService),
        child: ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => const MaterialApp(home: HomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Database read error'), findsWidgets);

    repo.shouldFail = false;
    await tester.tap(find.text('Retry').first);
    await tester.pumpAndSettle();

    expect(find.text('Martin Dokidis'), findsOneWidget);
  });

  testWidgets(
      'HomeScreen shows logout confirmation, clears data and navigates to Welcome',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_is_logged_in': true,
      'auth_phone_number': '919876543210',
    });

    final authService = Msg91AuthService();
    final authViewModel = AuthViewModel(authService);
    await authViewModel.checkSession();

    final repo = _FakeUserRepository();
    final locationService = LocationService(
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
        userRepository: repo,
        locationService: locationService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Are you sure you want to log out?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(await authService.isLoggedIn(), isFalse);
    expect(await authService.getSavedPhone(), isNull);
    expect(await repo.fetchUsers(page: 0), isEmpty);
  });
}
