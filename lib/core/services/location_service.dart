import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';

typedef ServiceEnabledCheck = Future<bool> Function();
typedef PermissionCheck = Future<LocationPermission> Function();
typedef PositionFetch = Future<Position> Function();
typedef PlacemarkLookup = Future<List<Placemark>> Function(
  double latitude,
  double longitude,
);
typedef SettingsOpener = Future<bool> Function();

class LocationService {
  LocationService({
    ServiceEnabledCheck? isLocationServiceEnabled,
    PermissionCheck? checkPermission,
    PermissionCheck? requestPermission,
    PositionFetch? getCurrentPosition,
    PlacemarkLookup? placemarkLookup,
    SettingsOpener? openLocationSettings,
    SettingsOpener? openAppSettings,
  })  : _isLocationServiceEnabled =
            isLocationServiceEnabled ?? Geolocator.isLocationServiceEnabled,
        _checkPermission = checkPermission ?? Geolocator.checkPermission,
        _requestPermission = requestPermission ?? Geolocator.requestPermission,
        _getCurrentPosition = getCurrentPosition ??
            (() => Geolocator.getCurrentPosition(
                  locationSettings: const LocationSettings(
                    accuracy: LocationAccuracy.medium,
                  ),
                )),
        _placemarkLookup = placemarkLookup ??
            ((lat, lng) => Geocoding().placemarkFromCoordinates(lat, lng)),
        _openLocationSettings =
            openLocationSettings ?? Geolocator.openLocationSettings,
        _openAppSettings = openAppSettings ?? Geolocator.openAppSettings;

  final ServiceEnabledCheck _isLocationServiceEnabled;
  final PermissionCheck _checkPermission;
  final PermissionCheck _requestPermission;
  final PositionFetch _getCurrentPosition;
  final PlacemarkLookup _placemarkLookup;
  final SettingsOpener _openLocationSettings;
  final SettingsOpener _openAppSettings;

  Future<String> getCurrentLocationName() async {
    final serviceEnabled = await _isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        AppStrings.locationServicesDisabled,
        issue: LocationIssue.serviceDisabled,
      );
    }

    var permission = await _checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException(
        AppStrings.locationPermissionDenied,
        issue: LocationIssue.permissionDenied,
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        AppStrings.locationPermissionDeniedForever,
        issue: LocationIssue.permissionDeniedForever,
      );
    }

    try {
      final position = await _getCurrentPosition();
      final placemarks = await _placemarkLookup(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        return AppStrings.defaultLocation;
      }

      final place = placemarks.first;
      final city = place.locality?.isNotEmpty == true
          ? place.locality!
          : (place.subAdministrativeArea ?? '');
      final state = place.administrativeArea ?? '';

      if (city.isNotEmpty && state.isNotEmpty) {
        return '$city, $state';
      }
      if (city.isNotEmpty) return city;
      if (state.isNotEmpty) return state;
      return AppStrings.defaultLocation;
    } on AppException {
      rethrow;
    } catch (_) {
      throw const LocationException(
        AppStrings.locationFetchFailed,
        issue: LocationIssue.fetchFailed,
      );
    }
  }

  Future<bool> openLocationSettings() => _openLocationSettings();

  Future<bool> openAppSettings() => _openAppSettings();
}
