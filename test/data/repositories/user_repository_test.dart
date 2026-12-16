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
          age: i <= 3 ? 65 : 30 + i,
          phone: '98765432${i.toString().padLeft(2, '0')}',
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

    test('filters by name/phone query and ageFilter (60+ / < 60)', () async {
      final elder = await repo.fetchUsers(
        page: 0,
        limit: 20,
        filter: AgeFilter.elder,
      );
      expect(elder.every((u) => u.age >= 60), isTrue);

      final younger = await repo.fetchUsers(
        page: 0,
        limit: 20,
        filter: AgeFilter.younger,
      );
      expect(younger.every((u) => u.age < 60), isTrue);

      final byName = await repo.fetchUsers(
        page: 0,
        limit: 20,
        query: 'martin',
      );
      expect(byName.length, 1);
      expect(byName.first.name, 'Martin Dokidis');

      final byPhone = await repo.fetchUsers(
        page: 0,
        limit: 20,
        query: '9876543201',
      );
      expect(byPhone.length, 1);
      expect(byPhone.first.name, 'Martin Dokidis');
    });

    test('addUser inserts new user into SQLite', () async {
      await repo.addUser(
        const AppUser(id: '99', name: 'Zara Ali', age: 25, phone: '9000011111'),
      );

      final searched = await repo.fetchUsers(
        page: 0,
        limit: 10,
        query: '9000011111',
      );
      expect(searched.length, 1);
      expect(searched.first.name, 'Zara Ali');

      await repo.clearUsers();
      expect(await repo.fetchUsers(page: 0, limit: 10), isEmpty);
    });
  });
}
