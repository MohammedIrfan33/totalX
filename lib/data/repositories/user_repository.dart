import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/user_model.dart';

/// Repository managing user records, search, age-category sorting, and lazy loading.
class UserRepository {
  final List<UserModel> _allUsers = [
    const UserModel(id: '1', name: 'Aarav Sharma', phoneNumber: '9876543210', age: 28),
    const UserModel(id: '2', name: 'Bharati Devi', phoneNumber: '9876543211', age: 65),
    const UserModel(id: '3', name: 'Chirag Patel', phoneNumber: '9876543212', age: 34),
    const UserModel(id: '4', name: 'Dinesh Verma', phoneNumber: '9876543213', age: 72),
    const UserModel(id: '5', name: 'Esha Nair', phoneNumber: '9876543214', age: 24),
    const UserModel(id: '6', name: 'Farhan Khan', phoneNumber: '9876543215', age: 61),
    const UserModel(id: '7', name: 'Gita Iyer', phoneNumber: '9876543216', age: 58),
    const UserModel(id: '8', name: 'Harish Rao', phoneNumber: '9876543217', age: 68),
    const UserModel(id: '9', name: 'Isha Gupta', phoneNumber: '9876543218', age: 29),
    const UserModel(id: '10', name: 'Jatin Mehta', phoneNumber: '9876543219', age: 45),
    const UserModel(id: '11', name: 'Kamala Menon', phoneNumber: '9876543220', age: 64),
    const UserModel(id: '12', name: 'Lokesh Joshi', phoneNumber: '9876543221', age: 31),
    const UserModel(id: '13', name: 'Meena Kumari', phoneNumber: '9876543222', age: 70),
    const UserModel(id: '14', name: 'Nikhil Das', phoneNumber: '9876543223', age: 22),
    const UserModel(id: '15', name: 'Omprakash Singh', phoneNumber: '9876543224', age: 62),
  ];

  /// Fetches a paginated batch of users matching [query] and [filter].
  Future<List<UserModel>> fetchUsers({
    required int page,
    int pageSize = AppConstants.pageSize,
    String query = '',
    AgeCategoryFilter filter = AgeCategoryFilter.all,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final normalizedQuery = query.trim().toLowerCase();
    final filtered = _allUsers.where((user) {
      final matchesQuery = normalizedQuery.isEmpty ||
          user.name.toLowerCase().contains(normalizedQuery) ||
          user.phoneNumber.contains(normalizedQuery);

      final matchesAge = switch (filter) {
        AgeCategoryFilter.all => true,
        AgeCategoryFilter.older => user.age > AppConstants.ageThreshold,
        AgeCategoryFilter.younger => user.age <= AppConstants.ageThreshold,
      };

      return matchesQuery && matchesAge;
    }).toList();

    final startIndex = page * pageSize;
    if (startIndex >= filtered.length) {
      return [];
    }
    final endIndex = (startIndex + pageSize).clamp(0, filtered.length);
    return filtered.sublist(startIndex, endIndex);
  }

  /// Adds a new user to the top of the list.
  Future<UserModel> addUser({
    required String name,
    required String phoneNumber,
    required int age,
    String? imagePath,
  }) async {
    if (name.trim().isEmpty || phoneNumber.trim().isEmpty) {
      throw const ValidationException('Name and phone number are required.');
    }
    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      phoneNumber: phoneNumber.trim(),
      age: age,
      imagePath: imagePath,
    );
    _allUsers.insert(0, newUser);
    return newUser;
  }
}
