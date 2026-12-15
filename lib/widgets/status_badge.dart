
import 'package:flutter/material.dart';
import '../models/report.dart';

// Convertit '#1E5FA8' en Color
Color colorFromHex(String hex) =>
    Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));

Color statusColor(String status) {
  switch (status) {
    case ReportStatus.passage:
      return Colors.green.shade700;
    case ReportStatus.complet:
      return Colors.orange.shade800;
    case ReportStatus.retard:
      return Colors.amber.shade800;
    case ReportStatus.panne:
      return Colors.red.shade700;
    default:
      return Colors.grey;
  }
}

// 1 -> Faible, 2 -> Moyenne, 3 -> Élevée
String crowdLabel(int level) {
  switch (level) {
    case 1:
      return 'Faible';
    case 2:
      return 'Moyenne';
    default:
      return 'Élevée';
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c),
      ),
      child: Text(
        ReportStatus.label(status),
        style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}