import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import 'add_report_screen.dart';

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

  // Premier arrêt à venir qui a une ETA
  StopEta? get _nextStop {
    for (final e in _etas) {
      if (e.state == StopState.upcoming && e.time != null) return e;
    }
    return null;
  }

  // Minutes avant l'heure donnée (jamais négatif)
  int _minutesUntil(DateTime t) {
    final m = t.difference(DateTime.now()).inMinutes;
    return m < 0 ? 0 : m;
  }

  Future<void> _openReportForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AddReportScreen(initialLine: widget.line)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('HH:mm');
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openReportForm,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler un bus'),
      ),
      body: Column(
        children: [
          _buildHeader(fmt),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                for (var i = 0; i < _etas.length; i++)
                  _buildTimelineTile(_etas[i], i, fmt),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // En-tête dégradé : titre + carte "Prochain bus"
  Widget _buildHeader(DateFormat fmt) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 20),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Icon(Icons.directions_bus_filled,
                    color: Colors.white, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('BusWatch Campus',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      Text(
                        'Ligne ${widget.line.code} • ${widget.line.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildNextCard(fmt),
            ),
          ],
        ),
      ),
    );
  }

  // Carte blanche : "Prochain bus : X min" + affluence + état
  Widget _buildNextCard(DateFormat fmt) {
    const orangeBold =
    TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold);
    const titleStyle =
    TextStyle(color: Colors.black87, fontSize: 17, fontWeight: FontWeight.bold);
    const subStyle = TextStyle(color: Colors.black87, fontSize: 14);

    Widget title;
    Widget subtitle;
    Widget? badge;
    final r = _report;

    if (_loading) {
      title = const SizedBox(height: 40);
      subtitle = const SizedBox.shrink();
    } else if (r == null) {
      title = const Text('Aucun signalement récent', style: titleStyle);
      subtitle = const Text('Soyez le premier à signaler le bus.',
          style: subStyle);
    } else {
      final next = _nextStop;
      if (next != null) {
        title = Text.rich(TextSpan(style: titleStyle, children: [
          const TextSpan(text: 'Prochain bus : '),
          TextSpan(text: '${_minutesUntil(next.time!)} min', style: orangeBold),
        ]));
      } else {
        final stop = _stops.firstWhere((s) => s.id == r.stopId);
        title = Text('Bus vu à ${stop.name}', style: titleStyle);
      }
      subtitle = Text.rich(TextSpan(style: subStyle, children: [
        const TextSpan(text: 'Affluence : '),
        TextSpan(text: crowdLabel(r.crowdLevel), style: orangeBold),
      ]));
      badge = StatusBadge(status: r.status);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE3EEF9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.directions_bus,
                color: AppColors.primary, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, const SizedBox(height: 4), subtitle],
            ),
          ),
          if (badge != null) badge,
        ],
      ),
    );
  }

  // Couleur du trait selon l'état de l'arrêt
  Color _segmentColor(StopState s) {
    switch (s) {
      case StopState.passed:
        return AppColors.primary;
      case StopState.current:
      case StopState.upcoming:
        return AppColors.orange;
      case StopState.unknown:
        return Colors.grey.shade300;
    }
  }

  // Une ligne de la chronologie : anneau + nom + heure
  Widget _buildTimelineTile(StopEta e, int index, DateFormat fmt) {
    final isFirst = index == 0;
    final isLast = index == _etas.length - 1;
    final topColor =
    isFirst ? Colors.transparent : _segmentColor(_etas[index - 1].state);
    final bottomColor = isLast ? Colors.transparent : _segmentColor(e.state);

    Widget dot;
    String subtitle = '';
    switch (e.state) {
      case StopState.passed:
        dot = _ring(AppColors.primary);
        if (e.time != null) subtitle = '(${fmt.format(e.time!)} Passé)';
        break;
      case StopState.current:
        dot = const Icon(Icons.directions_bus,
            size: 36, color: AppColors.primary);
        subtitle = '(Bus vu à ${fmt.format(e.time!)})';
        break;
      case StopState.upcoming:
        dot = _ring(AppColors.orange);
        if (e.time == null) {
          subtitle = '(ETA indisponible)';
        } else if (identical(e, _nextStop)) {
          subtitle =
          '(${fmt.format(e.time!)} ETA - ${_minutesUntil(e.time!)} min)';
        } else {
          subtitle = '(${fmt.format(e.time!)} ETA)';
        }
        break;
      case StopState.unknown:
        dot = _ring(Colors.grey.shade400);
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 56,
            child: Column(
              children: [
                Expanded(
                    child: Center(child: Container(width: 4, color: topColor))),
                dot,
                Expanded(
                    child:
                    Center(child: Container(width: 4, color: bottomColor))),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    e.stop.name,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: e.state == StopState.current
                            ? FontWeight.w800
                            : FontWeight.w700),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Anneau épais avec centre blanc, comme sur la maquette
  Widget _ring(Color color) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: color, width: 8),
      ),
    );
  }
}