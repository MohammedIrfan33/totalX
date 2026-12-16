import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/error_handler.dart';
import '../data/models/user_model.dart';
import '../data/repositories/user_repository.dart';

/// ViewModel managing user list, lazy loading, search, age sorting, and adding users.
class UserViewModel extends ChangeNotifier {
  final UserRepository _repository;

  UserViewModel({UserRepository? repository})
      : _repository = repository ?? UserRepository();

  final List<UserModel> _users = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 0;
  String _searchQuery = '';
  AgeCategoryFilter _ageFilter = AgeCategoryFilter.all;
  String? _errorMessage;

  List<UserModel> get users => List.unmodifiable(_users);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  AgeCategoryFilter get ageFilter => _ageFilter;
  String? get errorMessage => _errorMessage;

  /// Loads the initial page of users (resets pagination).
  Future<void> loadUsers() async {
    _isLoading = true;
    _errorMessage = null;
    _currentPage = 0;
    _hasMore = true;
    notifyListeners();

    try {
      final batch = await _repository.fetchUsers(
        page: _currentPage,
        query: _searchQuery,
        filter: _ageFilter,
      );
      _users
        ..clear()
        ..addAll(batch);
      _hasMore = batch.length == AppConstants.pageSize;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches the next page of users when scrolling near the bottom.
  Future<void> loadMoreUsers() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final batch = await _repository.fetchUsers(
        page: nextPage,
        query: _searchQuery,
        filter: _ageFilter,
      );
      _currentPage = nextPage;
      _users.addAll(batch);
      _hasMore = batch.length == AppConstants.pageSize;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> setSearchQuery(String query) async {
    if (_searchQuery == query) return;
    _searchQuery = query;
    await loadUsers();
  }

  Future<void> setAgeFilter(AgeCategoryFilter filter) async {
    if (_ageFilter == filter) return;
    _ageFilter = filter;
    await loadUsers();
  }

  Future<bool> addUser({
    required String name,
    required String phoneNumber,
    required int age,
    String? imagePath,
  }) async {
    _errorMessage = null;
    try {
      await _repository.addUser(
        name: name,
        phoneNumber: phoneNumber,
        age: age,
        imagePath: imagePath,
      );
      await loadUsers();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      notifyListeners();
      return false;
    }
  }
}
