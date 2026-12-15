
import 'package:flutter/material.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/anti_spam_service.dart';

class AddReportScreen extends StatefulWidget {
  final BusLine? initialLine;
  const AddReportScreen({super.key, this.initialLine});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _repo = BusRepository();
  late final AntiSpamService _antiSpam = AntiSpamService(_repo);

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];
  int? _lineId;
  int? _stopId;
  String _status = ReportStatus.passage;
  int _crowd = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final lines = await _repo.getLines();
    if (!mounted) return;
    setState(() => _lines = lines);
    if (widget.initialLine != null) {
      await _selectLine(widget.initialLine!.id!);
    }
  }

  // Quand la ligne change, on recharge ses arrêts
  Future<void> _selectLine(int id) async {
    final stops = await _repo.getStops(id);
    if (!mounted) return;
    setState(() {
      _lineId = id;
      _stops = stops;
      _stopId = null;
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    if (_lineId == null || _stopId == null) {
      _snack('Choisissez une ligne et un arrêt.');
      return;
    }
    setState(() => _saving = true);

    // Anti-spam : 1 signalement par ligne toutes les 2 minutes
    final remaining = await _antiSpam.remainingCooldown(_lineId!);
    if (remaining != null) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack('Un signalement a déjà été fait sur cette ligne. '
          'Réessayez dans ${remaining.inSeconds + 1}s.');
      return;
    }

    await _repo.insertReport(Report(
      lineId: _lineId!,
      stopId: _stopId!,
      status: _status,
      crowdLevel: _crowd,
      createdAt: DateTime.now(),
    ));
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un bus')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<int>(
            value: _lineId,
            decoration: const InputDecoration(
                labelText: 'Ligne', border: OutlineInputBorder()),
            items: [
              for (final l in _lines)
                DropdownMenuItem(
                    value: l.id, child: Text('${l.code} - ${l.name}')),
            ],
            onChanged: (v) {
              if (v != null) _selectLine(v);
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _stopId,
            decoration: const InputDecoration(
                labelText: 'Arrêt', border: OutlineInputBorder()),
            items: [
              for (final s in _stops)
                DropdownMenuItem(value: s.id, child: Text(s.name)),
            ],
            onChanged: (v) => setState(() => _stopId = v),
          ),
          const SizedBox(height: 20),
          Text('État du bus', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final s in ReportStatus.all)
                ChoiceChip(
                  label: Text(ReportStatus.label(s)),
                  selected: _status == s,
                  onSelected: (_) => setState(() => _status = s),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Affluence', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final e in const {
                1: '1 - Faible',
                2: '2 - Moyenne',
                3: '3 - Élevée'
              }.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: _crowd == e.key,
                  onSelected: (_) => setState(() => _crowd = e.key),
                ),
            ],
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.send),
            label: const Text('Publier le signalement'),
          ),
        ],
      ),
    );
  }
}
