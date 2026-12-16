import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:totalx/core/constants/app_constants.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/errors/error_handler.dart';
import 'package:totalx/core/services/image_picker_service.dart';
import 'package:totalx/core/services/location_service.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/data/repositories/user_repository.dart';

class UserViewModel extends ChangeNotifier {
  UserViewModel(
    this._repository, {
    LocationService? locationService,
    ImagePickerService? imagePickerService,
  })  : _locationService = locationService ?? LocationService(),
        _imagePickerService = imagePickerService ?? ImagePickerService();

  final UserRepository _repository;
  final LocationService _locationService;
  final ImagePickerService _imagePickerService;

  final List<AppUser> _users = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 0;
  String _searchQuery = '';
  AgeFilter _ageFilter = AgeFilter.all;
  String _location = AppStrings.defaultLocation;
  bool _isLoadingLocation = false;
  LocationIssue? _locationIssue;
  String? _errorMessage;
  String? _listErrorMessage;
  Timer? _searchDebounce;

  List<AppUser> get users => List.unmodifiable(_users);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  AgeFilter get ageFilter => _ageFilter;
  String get location => _location;
  bool get isLoadingLocation => _isLoadingLocation;
  LocationIssue? get locationIssue => _locationIssue;
  String? get errorMessage => _errorMessage;
  String? get listErrorMessage => _listErrorMessage;
  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _ageFilter != AgeFilter.all;

  Future<void> loadCurrentLocation() async {
    if (_isLoadingLocation) return;

    _isLoadingLocation = true;
    _locationIssue = null;
    notifyListeners();

    try {
      _location = await _locationService.getCurrentLocationName();
    } on LocationException catch (e) {
      _locationIssue = e.issue;
      _errorMessage = ErrorHandler.getMessage(e);
    } catch (e) {
      _locationIssue = LocationIssue.fetchFailed;
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoadingLocation = false;
      notifyListeners();
    }
  }

  Future<void> handleLocationAction() async {
    switch (_locationIssue) {
      case LocationIssue.serviceDisabled:
        await _locationService.openLocationSettings();
      case LocationIssue.permissionDeniedForever:
        await _locationService.openAppSettings();
      case LocationIssue.permissionDenied:
      case LocationIssue.fetchFailed:
      case null:
        await loadCurrentLocation();
    }
  }

  Future<void> loadInitialUsers() async {
    _isLoading = true;
    _errorMessage = null;
    _listErrorMessage = null;
    _currentPage = 0;
    _hasMore = true;
    notifyListeners();

    try {
      final batch = await _repository.fetchUsers(
        page: 0,
        limit: AppConstants.pageSize,
        query: _searchQuery,
        filter: _ageFilter,
      );
      _users
        ..clear()
        ..addAll(batch);
      _hasMore = batch.length == AppConstants.pageSize;
      _currentPage = 1;
    } catch (e) {
      final message = ErrorHandler.getMessage(e);
      _errorMessage = message;
      _listErrorMessage = message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreUsers() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final batch = await _repository.fetchUsers(
        page: _currentPage,
        limit: AppConstants.pageSize,
        query: _searchQuery,
        filter: _ageFilter,
      );
      _users.addAll(batch);
      _hasMore = batch.length == AppConstants.pageSize;
      _currentPage++;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void onSearchChanged(
    String query, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(delay, () => searchUsers(query));
  }

  Future<void> searchUsers(String query) async {
    _searchDebounce?.cancel();
    _searchQuery = query;
    await loadInitialUsers();
  }

  Future<void> setAgeFilter(AgeFilter filter) async {
    if (_ageFilter == filter) return;
    _ageFilter = filter;
    await loadInitialUsers();
  }

  Future<void> clearFilters() async {
    _searchQuery = '';
    _ageFilter = AgeFilter.all;
    await loadInitialUsers();
  }

  Future<ImageProvider?> pickUserPhoto(ImageSource source) async {
    _errorMessage = null;
    try {
      return await _imagePickerService.pickPhoto(source);
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> addUser(AppUser user) async {
    _errorMessage = null;
    try {
      await _repository.addUser(user);
      await loadInitialUsers();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> clearAllData() async {
    _searchDebounce?.cancel();
    _errorMessage = null;
    try {
      await _repository.clearUsers();
      _users.clear();
      _searchQuery = '';
      _ageFilter = AgeFilter.all;
      _currentPage = 0;
      _hasMore = true;
      _listErrorMessage = null;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
