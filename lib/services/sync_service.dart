import '../models/entities.dart';
import 'backend_config.dart';

class SyncReport {
  final int totalUploaded;
  final int duplicatesSkipped;
  final Duration elapsed;
  final bool usedRemoteBackend;

  const SyncReport({
    required this.totalUploaded,
    required this.duplicatesSkipped,
    required this.elapsed,
    this.usedRemoteBackend = false,
  });
}

/// N3: Layanan Sinkronisasi Antrean GPS Luring dengan Idempotency (Anti-Duplikasi).
/// Menggunakan Supabase (`gps_points` upsert `onConflict: 'id'`) saat backend dikonfigurasi
/// & sesi JWT aktif, serta fallback store lokal saat offline atau mode demo.
class SyncService {
  final Map<String, GpsPoint> _simulatedServerStore = {};

  Future<SyncReport> syncPoints(List<GpsPoint> localPoints) async {
    final sw = Stopwatch()..start();

    final client = BackendConfig.clientOrNull;
    final user = client?.auth.currentUser;
    if (client != null && user != null && localPoints.isNotEmpty) {
      try {
        final payload = localPoints
            .map(
              (pt) => {
                'id': pt.id,
                'user_id': user.id,
                'activity_id': pt.activityId,
                'latitude': pt.latitude,
                'longitude': pt.longitude,
                'elevation_mdpl': pt.elevationMdpl,
                'recorded_at': pt.recordedAt.toIso8601String(),
                'is_mocked': pt.isMocked,
              },
            )
            .toList();

        await client.from('gps_points').upsert(payload, onConflict: 'id');
        sw.stop();
        return SyncReport(
          totalUploaded: localPoints.length,
          duplicatesSkipped: 0,
          elapsed: sw.elapsed,
          usedRemoteBackend: true,
        );
      } catch (_) {
        // Fallback ke penyimpanan lokal bila jaringan terputus saat sinkronisasi.
      }
    }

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
      usedRemoteBackend: false,
    );
  }

  List<GpsPoint> getServerPointsForActivity(String activityId) {
    return _simulatedServerStore.values
        .where((p) => p.activityId == activityId)
        .toList();
  }
}
