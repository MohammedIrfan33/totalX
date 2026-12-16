import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/data/local/db_queries.dart';
import 'package:totalx/data/models/user_model.dart';

class DatabaseHelper {
  DatabaseHelper._({
    DatabaseFactory? factory,
    String? dbPath,
  })  : _factory = factory,
        _dbPath = dbPath;

  static final DatabaseHelper instance = DatabaseHelper._();

  factory DatabaseHelper.withFactory({
    required DatabaseFactory factory,
    required String dbPath,
  }) {
    return DatabaseHelper._(factory: factory, dbPath: dbPath);
  }

  final DatabaseFactory? _factory;
  final String? _dbPath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final path = _dbPath ??
          p.join(await getDatabasesPath(), DbQueries.databaseName);
      final options = OpenDatabaseOptions(
        version: DbQueries.databaseVersion,
        onCreate: (db, version) async {
          await db.execute(DbQueries.createUsersTable);
        },
      );

      if (_factory != null) {
        return await _factory.openDatabase(path, options: options);
      }
      return await openDatabase(
        path,
        version: DbQueries.databaseVersion,
        onCreate: options.onCreate,
      );
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<void> insertUser(AppUser user) async {
    try {
      final db = await database;
      final map = user.toMap();
      await db.rawInsert(
        DbQueries.insertUser,
        [
          map[DbQueries.colId],
          map[DbQueries.colName],
          map[DbQueries.colAge],
          map[DbQueries.colPhone],
          map[DbQueries.colPhotoPath],
          map[DbQueries.colCreatedAt],
        ],
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<List<AppUser>> fetchUsers({
    required int page,
    required int limit,
    String query = '',
    AgeFilter filter = AgeFilter.all,
  }) async {
    try {
      final db = await database;
      final built = DbQueries.selectUsers(
        limit: limit,
        offset: page * limit,
        query: query,
        filter: filter,
      );
      final rows = await db.rawQuery(built.sql, built.args);
      return rows.map(AppUser.fromMap).toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<void> clearUsers() async {
    try {
      final db = await database;
      await db.rawDelete(DbQueries.deleteAllUsers);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
