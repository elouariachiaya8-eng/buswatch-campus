import 'package:sqflite/sqflite.dart';

/// Jeu de données initial : 4 lignes, 5 à 7 arrêts chacune.
/// Chaque arrêt : (nom, minutes depuis l'arrêt précédent).
class DemoSeeder {
  static const _lines = <_SeedLine>[
    _SeedLine('L1', 'Gare - Centre-Ville - EST Nador', '#1E5FA8', [
      ('Gare Routière', 0),
      ('Centre-Ville', 5),
      ('Bibliothèque', 6),
      ('Cité Universitaire', 8),
      ('Faculté des Sciences', 4),
      ('EST Nador', 5),
    ]),
    _SeedLine('L2', 'Selouane - EST Nador', '#2A9D8F', [
      ('Selouane Centre', 0),
      ('Marché Selouane', 4),
      ('Carrefour Al Massira', 6),
      ('Pont Principal', 5),
      ('Cité Universitaire', 7),
      ('EST Nador', 4),
    ]),
    _SeedLine('L3', 'Beni Enzar - Campus', '#E76F51', [
      ('Poste Frontière', 0),
      ('Beni Enzar Centre', 5),
      ('Port Nador', 7),
      ('Hôpital Hassani', 6),
      ('Faculté des Sciences', 8),
      ('Bibliothèque', 3),
      ('Campus Universitaire', 4),
    ]),
    _SeedLine('L4', 'Cité U - Gare Routière', '#8E44AD', [
      ('Cité Universitaire', 0),
      ('Faculté des Sciences', 4),
      ('Bibliothèque', 3),
      ('Centre-Ville', 6),
      ('Gare Routière', 5),
    ]),
  ];

  static Future<void> seed(Database db) async {
    for (final line in _lines) {
      // On récupère l'id généré pour relier les arrêts à leur ligne
      final lineId = await db.insert('bus_lines', {
        'code': line.code,
        'name': line.name,
        'color_hex': line.color,
      });

      final batch = db.batch();
      for (var i = 0; i < line.stops.length; i++) {
        batch.insert('bus_stops', {
          'line_id': lineId,
          'name': line.stops[i].$1,
          'stop_order': i + 1,
          'mins_from_prev': line.stops[i].$2,
        });
      }
      await batch.commit(noResult: true);
    }
  }
}

class _SeedLine {
  final String code;
  final String name;
  final String color;
  final List<(String, int)> stops;
  const _SeedLine(this.code, this.name, this.color, this.stops);
}
