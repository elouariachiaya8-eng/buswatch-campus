// Les 4 états possibles d'un signalement
class ReportStatus {
  static const passage = 'PASSAGE';
  static const complet = 'COMPLET';
  static const retard = 'RETARD';
  static const panne = 'PANNE';
  static const all = [passage, complet, retard, panne];

  static String label(String s) {
    switch (s) {
      case passage:
        return "À l'heure";
      case complet:
        return 'Complet';
      case retard:
        return 'Retard';
      case panne:
        return 'Panne';
      default:
        return s;
    }
  }
}

class Report {
  final int? id;
  final int lineId;
  final int stopId;
  final String status;
  final int crowdLevel; // affluence de 1 à 3
  final DateTime createdAt;

  const Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'line_id': lineId,
      'stop_id': stopId,
      'status': status,
      'crowd_level': crowdLevel,
      'created_at': createdAt.toIso8601String(), // DateTime -> texte
    };
  }

  factory Report.fromMap(Map<String, dynamic> m) {
    return Report(
      id: m['id'] as int?,
      lineId: m['line_id'] as int,
      stopId: m['stop_id'] as int,
      status: m['status'] as String,
      crowdLevel: m['crowd_level'] as int,
      createdAt: DateTime.parse(m['created_at'] as String), // texte -> DateTime
    );
  }
}

// Signalement + infos de la ligne et de l'arrêt (pour l'affichage)
class ReportDetail {
  final Report report;
  final String lineCode;
  final String colorHex;
  final String stopName;

  const ReportDetail({
    required this.report,
    required this.lineCode,
    required this.colorHex,
    required this.stopName,
  });

  factory ReportDetail.fromMap(Map<String, dynamic> m) {
    return ReportDetail(
      report: Report.fromMap(m),
      lineCode: m['line_code'] as String,
      colorHex: m['color_hex'] as String,
      stopName: m['stop_name'] as String,
    );
  }
}
