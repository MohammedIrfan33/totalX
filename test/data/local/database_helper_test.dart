import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:totalx/data/local/database_helper.dart';
import 'package:totalx/data/models/user_model.dart';

void main() {
  sqfliteFfiInit();

  late DatabaseHelper dbHelper;

  setUp(() {
    dbHelper = DatabaseHelper.withFactory(
      factory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('DatabaseHelper (SQLite)', () {
    test('inserts and fetches users with name/phone search and age filter',
        () async {
      await dbHelper.insertUser(
        const AppUser(
          id: '1',
          name: 'Martin Dokidis',
          age: 34,
          phone: '9876543210',
        ),
      );
      await dbHelper.insertUser(
        const AppUser(
          id: '2',
          name: 'Meera Krishnan',
          age: 22,
          phone: '9123456789',
        ),
      );
      await dbHelper.insertUser(
        const AppUser(
          id: '3',
          name: 'Cristofer Lipshutz',
          age: 65,
          phone: '9988776655',
        ),
      );

      final all = await dbHelper.fetchUsers(page: 0, limit: 10);
      expect(all.length, 3);

      final page0 = await dbHelper.fetchUsers(page: 0, limit: 2);
      final page1 = await dbHelper.fetchUsers(page: 1, limit: 2);
      expect(page0.length, 2);
      expect(page1.length, 1);

      final byName =
          await dbHelper.fetchUsers(page: 0, limit: 10, query: 'martin');
      expect(byName.length, 1);
      expect(byName.first.name, 'Martin Dokidis');

      final byPhone =
          await dbHelper.fetchUsers(page: 0, limit: 10, query: '998877');
      expect(byPhone.length, 1);
      expect(byPhone.first.name, 'Cristofer Lipshutz');

      final elder = await dbHelper.fetchUsers(
        page: 0,
        limit: 10,
        filter: AgeFilter.elder,
      );
      expect(elder.length, 1);
      expect(elder.first.name, 'Cristofer Lipshutz');

      final younger = await dbHelper.fetchUsers(
        page: 0,
        limit: 10,
        filter: AgeFilter.younger,
      );
      expect(younger.length, 2);

      await dbHelper.clearUsers();
      expect(await dbHelper.fetchUsers(page: 0, limit: 10), isEmpty);
    });
  });
}
