import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/services/location_service.dart';

Position _fakePosition() => Position(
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
    );

void main() {
  group('LocationService', () {
    test('returns formatted city and state when permission granted', () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.whileInUse,
        getCurrentPosition: () async => _fakePosition(),
        placemarkLookup: (_, _) async => const [
          Placemark(
            locality: 'Kochi',
            administrativeArea: 'Kerala',
          ),
        ],
      );

      expect(await service.getCurrentLocationName(), 'Kochi, Kerala');
    });

    test('throws LocationException(serviceDisabled) when GPS is disabled',
        () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => false,
      );

      expect(
        service.getCurrentLocationName,
        throwsA(
          isA<LocationException>()
              .having((e) => e.issue, 'issue', LocationIssue.serviceDisabled),
        ),
      );
    });

    test('throws LocationException(permissionDenied) when denied once',
        () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async => LocationPermission.denied,
      );

      expect(
        service.getCurrentLocationName,
        throwsA(
          isA<LocationException>()
              .having((e) => e.issue, 'issue', LocationIssue.permissionDenied),
        ),
      );
    });

    test(
        'throws LocationException(permissionDeniedForever) when permanently denied',
        () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.deniedForever,
      );

      expect(
        service.getCurrentLocationName,
        throwsA(
          isA<LocationException>().having(
            (e) => e.issue,
            'issue',
            LocationIssue.permissionDeniedForever,
          ),
        ),
      );
    });
  });
}
