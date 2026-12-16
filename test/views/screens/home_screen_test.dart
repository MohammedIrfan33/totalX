import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:totalx/core/constants/app_constants.dart';
import 'package:totalx/core/services/location_service.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/data/repositories/user_repository.dart';
import 'package:totalx/view_models/user_view_model.dart';
import 'package:totalx/views/screens/home_screen.dart';

class _FakeUserRepository extends UserRepository {
  final List<AppUser> _users = [
    const AppUser(id: '1', name: 'Martin Dokidis', age: 34),
    const AppUser(id: '2', name: 'Cristofer Lipshutz', age: 65),
  ];

  @override
  Future<List<AppUser>> fetchUsers({
    required int page,
    int limit = AppConstants.pageSize,
    String query = '',
    AgeFilter filter = AgeFilter.all,
  }) async {
    final q = query.trim().toLowerCase();
    final filtered = _users
        .where((u) =>
            (q.isEmpty || u.name.toLowerCase().contains(q)) &&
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
    await tester.pumpAndSettle();

    expect(find.text('Cristofer Lipshutz'), findsOneWidget);
    expect(find.text('Martin Dokidis'), findsNothing);

    await tester.tap(find.byIcon(Icons.filter_list));
    await tester.pumpAndSettle();

    expect(find.text('Age: Above 25'), findsOneWidget);

    // Dismiss sort sheet and clear search.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    // Tap FAB to open AddUserDialog and add a new user.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add A New User'), findsOneWidget);

    final dialogFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogFields.at(0), 'Zara Ali');
    await tester.enterText(dialogFields.at(1), '26');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Zara Ali'), findsOneWidget);
  });
}
