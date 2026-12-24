import '../models/entities.dart';
import '../models/enums.dart';
import 'geo_utils.dart';

class ValidationResult {
  final ValidationStatus status;
  final String reason;
  final int pointsAwarded;
  final bool unlockSticker;
  final List<String> verifiedCheckpointIds;

  const ValidationResult({
    required this.status,
    required this.reason,
    required this.pointsAwarded,
    required this.unlockSticker,
    required this.verifiedCheckpointIds,
  });
}

/// F3: Validator Puncak Antikecurangan (urutan checkpoint + kewajaran kecepatan & elevasi)
class AntiCheatValidator {
  /// Ambang batas kecepatan pendakian wajar pada MVP (km/jam)
  static const double maxReasonableSpeedKmh = 15.0;

  /// Ambang batas perubahan elevasi vertikal ekstrem per menit (meter/menit)
  static const double maxElevationRatePerMin = 60.0;

  static ValidationResult validate({
    required List<GpsPoint> points,
    required List<Checkpoint> mountainCheckpoints,
  }) {
    if (points.any((p) => p.isMocked)) {
      return const ValidationResult(
        status: ValidationStatus.rejected,
        reason:
            'Terdeteksi lokasi palsu (Mock Location / Fake GPS) dari sistem perangkat. Poin 0 & stiker dikunci.',
        pointsAwarded: 0,
        unlockSticker: false,
        verifiedCheckpointIds: [],
      );
    }

    if (points.any((p) =>
        !p.latitude.isFinite ||
        !p.longitude.isFinite ||
        !p.elevationMdpl.isFinite ||
        p.latitude < -90 ||
        p.latitude > 90 ||
        p.longitude < -180 ||
        p.longitude > 180 ||
        p.elevationMdpl < -100 ||
        p.elevationMdpl > 9000)) {
      return const ValidationResult(
        status: ValidationStatus.rejected,
        reason: 'Koordinat atau elevasi GPS tidak valid / di luar batas wajar.',
        pointsAwarded: 0,
        unlockSticker: false,
        verifiedCheckpointIds: [],
      );
    }

    if (points.length < 2) {
      return const ValidationResult(
        status: ValidationStatus.rejected,
        reason: 'Data jejak GPS tidak mencukupi untuk validasi puncak.',
        pointsAwarded: 0,
        unlockSticker: false,
        verifiedCheckpointIds: [],
      );
    }

    final sortedPoints = [...points]
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    // 1. Cek kewajaran kecepatan dan lonjakan elevasi antar titik (deteksi Fake GPS)
    for (int i = 1; i < sortedPoints.length; i++) {
      final prev = sortedPoints[i - 1];
      final curr = sortedPoints[i];

      final seconds = curr.recordedAt.difference(prev.recordedAt).inSeconds;
      if (seconds <= 0) {
        return const ValidationResult(
          status: ValidationStatus.rejected,
          reason: 'Timestamp GPS tidak berurutan atau terindikasi manipulasi.',
          pointsAwarded: 0,
          unlockSticker: false,
          verifiedCheckpointIds: [],
        );
      }

      final distMeters = GeoUtils.distanceMeters(
        lat1: prev.latitude,
        lon1: prev.longitude,
        lat2: curr.latitude,
        lon2: curr.longitude,
      );
      final speedKmh = (distMeters / 1000.0) / (seconds / 3600.0);

      if (speedKmh > maxReasonableSpeedKmh) {
        return ValidationResult(
          status: ValidationStatus.rejected,
          reason:
              'Terdeteksi anomali kecepatan / Fake GPS: berpindah ${(distMeters / 1000).toStringAsFixed(2)} km dalam $seconds detik (${speedKmh.toStringAsFixed(1)} km/jam). Poin 0 & stiker dikunci.',
          pointsAwarded: 0,
          unlockSticker: false,
          verifiedCheckpointIds: const [],
        );
      }

      final elevDiff = (curr.elevationMdpl - prev.elevationMdpl).abs();
      final elevRatePerMin = elevDiff / (seconds / 60.0);
      if (elevRatePerMin > maxElevationRatePerMin) {
        return ValidationResult(
          status: ValidationStatus.rejected,
          reason:
              'Terdeteksi lonjakan elevasi tidak wajar (${elevDiff.toStringAsFixed(0)} m dalam $seconds detik).',
          pointsAwarded: 0,
          unlockSticker: false,
          verifiedCheckpointIds: const [],
        );
      }
    }

    // 2. Cek urutan checkpoint menggunakan geofence (50 m)
    final orderedCps = [...mountainCheckpoints]
      ..sort((a, b) => a.sequenceOrder.compareTo(b.sequenceOrder));

    if (orderedCps.isEmpty) {
      return const ValidationResult(
        status: ValidationStatus.verified,
        reason: 'VALIDASI SISTEM KUMENDAKI LULUS. Jejak GPS konsisten.',
        pointsAwarded: 150,
        unlockSticker: true,
        verifiedCheckpointIds: [],
      );
    }

    int expectedIdx = 0;
    final matchedIds = <String>[];

    for (final pt in sortedPoints) {
      if (expectedIdx >= orderedCps.length) break;
      final targetCp = orderedCps[expectedIdx];
      final d = GeoUtils.distanceMeters(
        lat1: pt.latitude,
        lon1: pt.longitude,
        lat2: targetCp.latitude,
        lon2: targetCp.longitude,
      );
      if (d <= targetCp.radiusMeters) {
        matchedIds.add(targetCp.id);
        expectedIdx++;
      }
    }

    if (matchedIds.length < orderedCps.length) {
      final missingCp = orderedCps[expectedIdx].name;
      return ValidationResult(
        status: ValidationStatus.rejected,
        reason:
            'Urutan checkpoint belum lengkap. Pos yang terlewat: $missingCp (${matchedIds.length}/${orderedCps.length} pos terverifikasi).',
        pointsAwarded: 0,
        unlockSticker: false,
        verifiedCheckpointIds: matchedIds,
      );
    }

    return ValidationResult(
      status: ValidationStatus.verified,
      reason:
          'VALIDASI SISTEM KUMENDAKI LULUS. Seluruh ${orderedCps.length} pos & kewajaran kecepatan terverifikasi.',
      pointsAwarded: 250,
      unlockSticker: true,
      verifiedCheckpointIds: matchedIds,
    );
  }
}
