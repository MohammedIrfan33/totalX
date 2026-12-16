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
    test('inserts and fetches users with pagination, search, and age filter',
        () async {
      await dbHelper.insertUser(
        const AppUser(id: '1', name: 'Martin Dokidis', age: 34),
      );
      await dbHelper.insertUser(
        const AppUser(id: '2', name: 'Meera Krishnan', age: 22),
      );
      await dbHelper.insertUser(
        const AppUser(id: '3', name: 'Cristofer Lipshutz', age: 65),
      );

      final all = await dbHelper.fetchUsers(page: 0, limit: 10);
      expect(all.length, 3);

      final page0 = await dbHelper.fetchUsers(page: 0, limit: 2);
      final page1 = await dbHelper.fetchUsers(page: 1, limit: 2);
      expect(page0.length, 2);
      expect(page1.length, 1);

      final searched =
          await dbHelper.fetchUsers(page: 0, limit: 10, query: 'martin');
      expect(searched.length, 1);
      expect(searched.first.name, 'Martin Dokidis');

      final below25 = await dbHelper.fetchUsers(
        page: 0,
        limit: 10,
        filter: AgeFilter.below25,
      );
      expect(below25.length, 1);
      expect(below25.first.name, 'Meera Krishnan');

      final above25 = await dbHelper.fetchUsers(
        page: 0,
        limit: 10,
        filter: AgeFilter.above25,
      );
      expect(above25.length, 2);
    });
  });
}
