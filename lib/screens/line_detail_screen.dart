import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../widgets/status_badge.dart';

class LineDetailScreen extends StatefulWidget {
  final BusLine line;
  const LineDetailScreen({super.key, required this.line});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  final _repo = BusRepository();
  List<BusStop> _stops = [];
  List<StopEta> _etas = [];
  Report? _report; // dernier signalement récent (null si aucun ou périmé)
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Charge les arrêts + le dernier signalement, puis calcule l'ETA
  Future<void> _load() async {
    final stops = await _repo.getStops(widget.line.id!);
    final last = await _repo.getLatestReport(widget.line.id!);
    final recent = (last != null && EtaCalculator.isRecent(last)) ? last : null;
    if (!mounted) return;
    setState(() {
      _stops = stops;
      _report = recent;
      _etas = EtaCalculator.compute(stops, recent);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(widget.line.colorHex);
    final fmt = DateFormat('HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: Text('Ligne ${widget.line.code}'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.line.name,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          _buildSummary(fmt),
          const SizedBox(height: 12),
          for (final e in _etas) _buildStopTile(e, fmt, color),
        ],
      ),
    );
  }

  // Carte du haut : où le bus a été vu, état et affluence
  Widget _buildSummary(DateFormat fmt) {
    final r = _report;
    if (r == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Aucun signalement récent'),
          subtitle: Text('Soyez le premier à signaler le bus.'),
        ),
      );
    }
    final stop = _stops.firstWhere((s) => s.id == r.stopId);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.directions_bus),
        title: Text('Bus vu à ${stop.name} à ${fmt.format(r.createdAt)}'),
        subtitle: Text('Affluence : ${r.crowdLevel}/3'),
        trailing: StatusBadge(status: r.status),
      ),
    );
  }

  // Une ligne par arrêt : passé, position actuelle, ou ETA
  Widget _buildStopTile(StopEta e, DateFormat fmt, Color lineColor) {
    IconData icon;
    Color c;
    String trailing = '';
    switch (e.state) {
      case StopState.passed:
        icon = Icons.check_circle;
        c = Colors.grey;
        trailing = 'Passé';
        break;
      case StopState.current:
        icon = Icons.directions_bus;
        c = lineColor;
        trailing = 'Vu ${fmt.format(e.time!)}';
        break;
      case StopState.upcoming:
        icon = Icons.radio_button_unchecked;
        c = Colors.orange.shade800;
        trailing =
        e.time == null ? 'ETA indisponible' : 'ETA ${fmt.format(e.time!)}';
        break;
      case StopState.unknown:
        icon = Icons.radio_button_unchecked;
        c = Colors.grey;
        break;
    }
    return ListTile(
      leading: Icon(icon, color: c),
      title: Text(
        e.stop.name,
        style: TextStyle(
            fontWeight: e.state == StopState.current ? FontWeight.bold : null),
      ),
      trailing:
      Text(trailing, style: TextStyle(color: c, fontWeight: FontWeight.w600)),
    );
  }
}