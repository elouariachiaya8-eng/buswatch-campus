import '../data/bus_repository.dart';

class AntiSpamService {
  static const cooldown = Duration(minutes: 2);

  final BusRepository _repo;
  AntiSpamService(this._repo);

  /// Temps restant avant de pouvoir signaler à nouveau cette ligne,
  /// ou null si le signalement est autorisé.
  Future<Duration?> remainingCooldown(int lineId, {DateTime? now}) async {
    final last = await _repo.getLatestReport(lineId);
    if (last == null) return null;
    final elapsed = (now ?? DateTime.now()).difference(last.createdAt);
    return elapsed < cooldown ? cooldown - elapsed : null;
  }
}