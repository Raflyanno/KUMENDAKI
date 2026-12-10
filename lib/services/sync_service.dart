import '../models/entities.dart';

class SyncReport {
  final int totalUploaded;
  final int duplicatesSkipped;
  final Duration elapsed;

  const SyncReport({
    required this.totalUploaded,
    required this.duplicatesSkipped,
    required this.elapsed,
  });
}

/// N3: Layanan Sinkronisasi Antrean GPS Luring dengan Idempotency (Anti-Duplikasi)
class SyncService {
  final Map<String, GpsPoint> _simulatedServerStore = {};

  Future<SyncReport> syncPoints(List<GpsPoint> localPoints) async {
    final sw = Stopwatch()..start();
    int uploaded = 0;
    int skipped = 0;

    for (final pt in localPoints) {
      if (_simulatedServerStore.containsKey(pt.id)) {
        skipped++;
      } else {
        _simulatedServerStore[pt.id] = pt;
        uploaded++;
      }
    }

    sw.stop();
    return SyncReport(
      totalUploaded: uploaded,
      duplicatesSkipped: skipped,
      elapsed: sw.elapsed,
    );
  }

  List<GpsPoint> getServerPointsForActivity(String activityId) {
    return _simulatedServerStore.values
        .where((p) => p.activityId == activityId)
        .toList();
  }
}
