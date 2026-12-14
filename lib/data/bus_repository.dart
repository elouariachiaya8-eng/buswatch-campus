
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

class BusRepository {
  final DbHelper _helper = DbHelper.instance;

  /// Lignes dont le code, le nom ou un arrêt correspond à la recherche.
  /// Avec une recherche vide ('%%'), toutes les lignes sont retournées.
  Future<List<BusLine>> getLines({String query = ''}) async {
    final db = await _helper.database;
    final q = '%${query.trim()}%';
    final rows = await db.rawQuery('''
      SELECT DISTINCT l.* FROM bus_lines l
      LEFT JOIN bus_stops s ON s.line_id = l.id
      WHERE l.code LIKE ? OR l.name LIKE ? OR s.name LIKE ?
      ORDER BY l.code
    ''', [q, q, q]);
    return rows.map(BusLine.fromMap).toList();
  }

  /// Arrêts d'une ligne, dans l'ordre.
  Future<List<BusStop>> getStops(int lineId) async {
    final db = await _helper.database;
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  /// Dernier signalement d'une ligne (null s'il n'y en a aucun).
  Future<Report?> getLatestReport(int lineId) async {
    final db = await _helper.database;
    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  /// Derniers signalements, avec le code de la ligne et le nom de l'arrêt.
  Future<List<ReportDetail>> getRecentReports({int limit = 5}) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT r.*, l.code AS line_code, l.color_hex AS color_hex,
             s.name AS stop_name
      FROM reports r
      JOIN bus_lines l ON l.id = r.line_id
      JOIN bus_stops s ON s.id = r.stop_id
      ORDER BY r.created_at DESC
      LIMIT ?
    ''', [limit]);
    return rows.map(ReportDetail.fromMap).toList();
  }

  /// Enregistre un signalement et retourne son id.
  Future<int> insertReport(Report report) async {
    final db = await _helper.database;
    return db.insert('reports', report.toMap());
  }
}