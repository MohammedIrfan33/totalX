import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/services/location_service.dart';
import 'package:totalx/data/local/database_helper.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/data/repositories/user_repository.dart';
import 'package:totalx/view_models/user_view_model.dart';

void main() {
  sqfliteFfiInit();

  late DatabaseHelper dbHelper;
  late UserRepository repo;

  setUp(() async {
    dbHelper = DatabaseHelper.withFactory(
      factory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    repo = UserRepository(databaseHelper: dbHelper);

    for (var i = 1; i <= 12; i++) {
      await repo.addUser(
        AppUser(
          id: '$i',
          name: i == 1 ? 'Martin Dokidis' : 'User $i',
          age: i <= 3 ? 65 : 35,
          phone: '98765432${i.toString().padLeft(2, '0')}',
        ),
      );
    }
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('UserViewModel', () {
    test('loads initial batch and lazy loads next batch', () async {
      final vm = UserViewModel(repo);

      await vm.loadInitialUsers();
      expect(vm.users.length, 10);
      expect(vm.hasMore, isTrue);

      await vm.loadMoreUsers();
      expect(vm.users.length, 12);
      expect(vm.hasMore, isFalse);
    });

    test('searchUsers and setAgeFilter update displayed list', () async {
      final vm = UserViewModel(repo);

      await vm.searchUsers('Martin');
      expect(vm.users.length, 1);

      await vm.searchUsers('9876543201');
      expect(vm.users.length, 1);
      expect(vm.users.first.name, 'Martin Dokidis');

      await vm.searchUsers('');
      await vm.setAgeFilter(AgeFilter.elder);
      expect(vm.users.every((u) => u.age >= 60), isTrue);

      await vm.clearFilters();
      expect(vm.ageFilter, AgeFilter.all);
      expect(vm.users.length, 10);
    });

    test('onSearchChanged debounces rapid queries', () async {
      final vm = UserViewModel(repo);

      vm.onSearchChanged('User', delay: const Duration(milliseconds: 50));
      vm.onSearchChanged('Martin', delay: const Duration(milliseconds: 50));

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(vm.users.length, 1);
      expect(vm.users.first.name, 'Martin Dokidis');
    });

    test('loadCurrentLocation updates location from LocationService', () async {
      final vm = UserViewModel(
        repo,
        locationService: LocationService(
          isLocationServiceEnabled: () async => true,
          checkPermission: () async => LocationPermission.whileInUse,
          getCurrentPosition: () async => Position(
            longitude: 76.2673,
            latitude: 9.9312,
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
            Placemark(locality: 'Ernakulam', administrativeArea: 'Kerala'),
          ],
        ),
      );

      await vm.loadCurrentLocation();
      expect(vm.location, 'Ernakulam, Kerala');
      expect(vm.isLoadingLocation, isFalse);
      expect(vm.locationIssue, isNull);
    });

    test('sets locationIssue and opens settings on handleLocationAction',
        () async {
      var openedAppSettings = false;
      final vm = UserViewModel(
        repo,
        locationService: LocationService(
          isLocationServiceEnabled: () async => true,
          checkPermission: () async => LocationPermission.deniedForever,
          openAppSettings: () async {
            openedAppSettings = true;
            return true;
          },
        ),
      );

      await vm.loadCurrentLocation();
      expect(vm.locationIssue, LocationIssue.permissionDeniedForever);
      expect(vm.errorMessage, isNotNull);

      await vm.handleLocationAction();
      expect(openedAppSettings, isTrue);
    });

    test('clearAllData clears SQLite users and resets state', () async {
      final vm = UserViewModel(repo);
      await vm.loadInitialUsers();
      expect(vm.users, isNotEmpty);

      await vm.clearAllData();
      expect(vm.users, isEmpty);
      expect(vm.ageFilter, AgeFilter.all);
      expect(vm.searchQuery, isEmpty);
    });
  });
}
