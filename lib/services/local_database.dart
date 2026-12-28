// services/local_database.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  factory LocalDatabase() => _instance;
  LocalDatabase._internal();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'birrawrapped.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pending_beers (
            local_id    TEXT PRIMARY KEY,
            user_id     TEXT NOT NULL,
            beer_id     TEXT NOT NULL,
            date        TEXT NOT NULL,
            time        TEXT NOT NULL,
            day_of_week TEXT NOT NULL,
            synced      INTEGER DEFAULT 0,
            attempted   INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE pending_beers ADD COLUMN attempted INTEGER DEFAULT 0');
          // No sabem si les que ja hi havia s'han intentat enviar: que es comprovin
          await db.update('pending_beers', {'attempted': 1});
        }
      },
    );
  }

  Future<void> insertPendingBeer(Map<String, dynamic> beer) async {
    final database = await db;
    await database.insert(
      'pending_beers',
      beer,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, dynamic>>> getPendingBeers(String userId) async {
    final database = await db;
    return database.query(
      'pending_beers',
      where: 'synced = 0 AND user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Es marca just abans d'enviar-la: a partir d'aquí pot ser que el servidor
  /// ja la tingui encara que no n'hàgim rebut la resposta.
  Future<void> markAsAttempted(String localId) async {
    final database = await db;
    await database.update(
      'pending_beers',
      {'attempted': 1},
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> markAsSynced(String localId) async {
    final database = await db;
    await database.update(
      'pending_beers',
      {'synced': 1},
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }
}
