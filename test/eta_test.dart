
import 'package:flutter_test/flutter_test.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';

void main() {
  test("exemple du cahier des charges : bus à Centre-Ville à 08:10", () {
    final stops = [
      const BusStop(id: 1, lineId: 1, name: 'Gare', stopOrder: 1, minsFromPrev: 0),
      const BusStop(id: 2, lineId: 1, name: 'Centre-Ville', stopOrder: 2, minsFromPrev: 5),
      const BusStop(id: 3, lineId: 1, name: 'Bibliothèque', stopOrder: 3, minsFromPrev: 6),
      const BusStop(id: 4, lineId: 1, name: 'Cité U', stopOrder: 4, minsFromPrev: 8),
      const BusStop(id: 5, lineId: 1, name: 'Faculté', stopOrder: 5, minsFromPrev: 4),
    ];
    final report = Report(
      lineId: 1,
      stopId: 2,
      status: ReportStatus.passage,
      crowdLevel: 2,
      createdAt: DateTime(2026, 12, 16, 8, 10),
    );

    final r = EtaCalculator.compute(stops, report);

    expect(r[0].state, StopState.passed);
    expect(r[1].state, StopState.current);
    expect(r[2].time, DateTime(2026, 12, 16, 8, 16));
    expect(r[3].time, DateTime(2026, 12, 16, 8, 24));
    expect(r[4].time, DateTime(2026, 12, 16, 8, 28));
  });
}