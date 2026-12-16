import 'package:totalx/core/constants/app_constants.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/data/local/database_helper.dart';
import 'package:totalx/data/models/user_model.dart';

class UserRepository {
  UserRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  Future<List<AppUser>> fetchUsers({
    required int page,
    int limit = AppConstants.pageSize,
    String query = '',
    AgeFilter filter = AgeFilter.all,
  }) async {
    if (page < 0 || limit <= 0) {
      throw const ValidationException(AppStrings.genericError);
    }

    return _databaseHelper.fetchUsers(
      page: page,
      limit: limit,
      query: query,
      filter: filter,
    );
  }

  Future<void> addUser(AppUser user) async {
    if (user.name.trim().isEmpty || user.age <= 0) {
      throw const ValidationException(AppStrings.genericError);
    }
    await _databaseHelper.insertUser(user);
  }

  Future<void> clearUsers() async {
    await _databaseHelper.clearUsers();
  }
}
