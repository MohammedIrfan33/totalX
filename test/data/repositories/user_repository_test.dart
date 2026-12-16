import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:totalx/data/local/database_helper.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/data/repositories/user_repository.dart';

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
          age: i <= 3 ? 20 + i : 30 + i,
        ),
      );
    }
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('UserRepository', () {
    test('paginates users by page and limit', () async {
      final page0 = await repo.fetchUsers(page: 0, limit: 10);
      final page1 = await repo.fetchUsers(page: 1, limit: 10);

      expect(page0.length, 10);
      expect(page1.length, 2);
    });

    test('filters by query and ageFilter', () async {
      final below25 = await repo.fetchUsers(
        page: 0,
        limit: 20,
        filter: AgeFilter.below25,
      );
      expect(below25.every((u) => u.age < 25), isTrue);

      final above25 = await repo.fetchUsers(
        page: 0,
        limit: 20,
        filter: AgeFilter.above25,
      );
      expect(above25.every((u) => u.age > 25), isTrue);

      final martin = await repo.fetchUsers(
        page: 0,
        limit: 20,
        query: 'martin',
      );
      expect(martin.length, 1);
      expect(martin.first.name, 'Martin Dokidis');
    });

    test('addUser inserts new user into SQLite', () async {
      await repo.addUser(const AppUser(id: '99', name: 'Zara Ali', age: 25));

      final searched = await repo.fetchUsers(
        page: 0,
        limit: 10,
        query: 'Zara',
      );
      expect(searched.length, 1);
      expect(searched.first.name, 'Zara Ali');
    });
  });
}
