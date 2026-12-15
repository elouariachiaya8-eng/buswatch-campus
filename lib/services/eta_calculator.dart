import '../models/bus_stop.dart';
import '../models/report.dart';

// Position d'un arrêt par rapport au bus
enum StopState { passed, current, upcoming, unknown }

// Résultat du calcul pour un arrêt
class StopEta {
  final BusStop stop;
  final StopState state;
  final DateTime? time; // heure de passage (arrêt passé), heure du signalement ou ETA

  const StopEta(this.stop, this.state, this.time);
}

class EtaCalculator {
  /// Un signalement plus vieux que 60 minutes est considéré comme périmé.
  static const recentWindow = Duration(minutes: 60);

  static bool isRecent(Report r, {DateTime? now}) =>
      (now ?? DateTime.now()).difference(r.createdAt) <= recentWindow;

  /// [stops] doit être trié par stop_order.
  /// ETA d'un arrêt = heure du signalement
  ///   + somme des mins_from_prev des arrêts après l'arrêt signalé,
  ///     jusqu'à cet arrêt.
  static List<StopEta> compute(List<BusStop> stops, Report? report) {
    // Pas de signalement : on ne peut rien estimer
    if (report == null) {
      return stops.map((s) => StopEta(s, StopState.unknown, null)).toList();
    }

    final idx = stops.indexWhere((s) => s.id == report.stopId);
    if (idx < 0) {
      return stops.map((s) => StopEta(s, StopState.unknown, null)).toList();
    }

    final result = <StopEta>[];
    var cumul = 0; // minutes cumulées depuis l'arrêt signalé

    for (var i = 0; i < stops.length; i++) {
      if (i < idx) {
        // Arrêts avant le bus : déjà passés.
        // Heure de passage estimée = heure du signalement
        //   - minutes entre cet arrêt et l'arrêt signalé.
        var back = 0;
        for (var j = i + 1; j <= idx; j++) {
          back += stops[j].minsFromPrev;
        }
        result.add(StopEta(stops[i], StopState.passed,
            report.createdAt.subtract(Duration(minutes: back))));
      } else if (i == idx) {
        // Arrêt où le bus a été vu
        result.add(StopEta(stops[i], StopState.current, report.createdAt));
      } else {
        // Arrêts suivants : on additionne les durées inter-arrêts
        cumul += stops[i].minsFromPrev;
        // Bus en panne : pas d'ETA fiable
        final time = report.status == ReportStatus.panne
            ? null
            : report.createdAt.add(Duration(minutes: cumul));
        result.add(StopEta(stops[i], StopState.upcoming, time));
      }
    }
    return result;
  }
}
