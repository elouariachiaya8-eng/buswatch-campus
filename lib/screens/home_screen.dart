import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/report.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = BusRepository();
  final _searchCtrl = TextEditingController();
  List<BusLine> _lines = [];
  List<ReportDetail> _recent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Charge les lignes (filtrées par la recherche) et les derniers signalements
  Future<void> _load() async {
    final lines = await _repo.getLines(query: _searchCtrl.text);
    final recent = await _repo.getRecentReports();
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _recent = recent;
      _loading = false;
    });
  }

  // Ouvre un écran, puis recharge l'accueil au retour
  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _load();
  }

  // En-tête dégradé avec titre et barre de recherche
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(Icons.directions_bus, color: Colors.white, size: 30),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BusWatch Campus',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    Text('Suivi des bus universitaires',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne ou un arrêt',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }

  Widget _emptyText(String text) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: TextStyle(color: Colors.grey.shade600)),
    );
  }

  Widget _buildLineCard(BusLine line) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colorFromHex(line.colorHex),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(line.code,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ),
        title: Text(line.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: const Text('Voir les arrêts et l\'ETA'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(LineDetailScreen(line: line)),
      ),
    );
  }

  Widget _buildReportCard(ReportDetail d, DateFormat fmt) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorFromHex(d.colorHex),
          child: Text(d.lineCode,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ),
        title: Text(d.stopName,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            '${fmt.format(d.report.createdAt)} • Affluence : ${crowdLabel(d.report.crowdLevel)}'),
        trailing: StatusBadge(status: d.report.status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('HH:mm');
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const AddReportScreen()),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler un bus'),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _sectionTitle('Lignes'),
                if (_lines.isEmpty) _emptyText('Aucune ligne trouvée.'),
                for (final line in _lines) _buildLineCard(line),
                const SizedBox(height: 12),
                _sectionTitle('Derniers signalements'),
                if (_recent.isEmpty)
                  _emptyText('Aucun signalement pour le moment.'),
                for (final d in _recent) _buildReportCard(d, fmt),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

