import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
// import 'demo_seeder.dart'; // à décommenter à l'étape D

class DbHelper {
  DbHelper._(); // constructeur privé : on ne crée pas d'objet depuis l'extérieur
  static final DbHelper instance = DbHelper._(); // une seule instance (singleton)

  Database? _db;

  // Ouvre la base la première fois, puis réutilise la même connexion
  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'buswatch.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // Active les clés étrangères (désactivées par défaut dans SQLite)
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bus_lines (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT NOT NULL,
            name TEXT NOT NULL,
            color_hex TEXT NOT NULL
          )''');

        await db.execute('''
          CREATE TABLE bus_stops (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            line_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            stop_order INTEGER NOT NULL,
            mins_from_prev INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (line_id) REFERENCES bus_lines(id) ON DELETE CASCADE
          )''');

        await db.execute('''
          CREATE TABLE reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            line_id INTEGER NOT NULL,
            stop_id INTEGER NOT NULL,
            status TEXT NOT NULL,
            crowd_level INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (line_id) REFERENCES bus_lines(id) ON DELETE CASCADE,
            FOREIGN KEY (stop_id) REFERENCES bus_stops(id) ON DELETE CASCADE
          )''');

        // await DemoSeeder.seed(db); // à décommenter à l'étape D
      },
    );
  }
}
