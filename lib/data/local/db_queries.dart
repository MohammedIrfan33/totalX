import 'package:totalx/data/models/user_model.dart';

abstract final class DbQueries {
  static const String databaseName = 'totalx.db';
  static const int databaseVersion = 1;

  static const String usersTable = 'users';
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colAge = 'age';
  static const String colPhotoPath = 'photo_path';
  static const String colCreatedAt = 'created_at';

  static const String createUsersTable = '''
    CREATE TABLE $usersTable (
      $colId TEXT PRIMARY KEY,
      $colName TEXT NOT NULL,
      $colAge INTEGER NOT NULL,
      $colPhotoPath TEXT,
      $colCreatedAt INTEGER NOT NULL
    )
  ''';

  static const String insertUser = '''
    INSERT OR REPLACE INTO $usersTable (
      $colId, $colName, $colAge, $colPhotoPath, $colCreatedAt
    ) VALUES (?, ?, ?, ?, ?)
  ''';

  static ({String sql, List<Object?> args}) selectUsers({
    required int limit,
    required int offset,
    String query = '',
    AgeFilter filter = AgeFilter.all,
  }) {
    final conditions = <String>[];
    final args = <Object?>[];

    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isNotEmpty) {
      conditions.add('LOWER($colName) LIKE ?');
      args.add('%$normalizedQuery%');
    }

    switch (filter) {
      case AgeFilter.all:
        break;
      case AgeFilter.below25:
        conditions.add('$colAge < ?');
        args.add(25);
      case AgeFilter.above25:
        conditions.add('$colAge > ?');
        args.add(25);
    }

    final whereClause =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    args.addAll([limit, offset]);

    final sql = '''
      SELECT $colId, $colName, $colAge, $colPhotoPath, $colCreatedAt
      FROM $usersTable
      $whereClause
      ORDER BY $colCreatedAt DESC
      LIMIT ? OFFSET ?
    ''';

    return (sql: sql, args: args);
  }
}
