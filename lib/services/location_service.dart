import 'package:geolocator/geolocator.dart';

import '../models/entities.dart';

/// Hasil pengecekan kesiapan layanan & izin GPS perangkat.
class LocationAccessResult {
  final bool isReady;
  final String? errorMessage;

  const LocationAccessResult({
    required this.isReady,
    this.errorMessage,
  });

  const LocationAccessResult.ready() : this(isReady: true);

  const LocationAccessResult.denied(String message)
      : this(isReady: false, errorMessage: message);
}

/// Pembungkus layanan GPS nyata berbasis `geolocator` untuk pelacakan luring.
class LocationService {
  Future<LocationAccessResult> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationAccessResult.denied(
        'Layanan GPS perangkat mati. Aktifkan Lokasi/GPS terlebih dahulu.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationAccessResult.denied(
        'Izin akses lokasi ditolak. Pelacakan GPS membutuhkan izin lokasi.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      return const LocationAccessResult.denied(
        'Izin lokasi ditolak permanen. Buka Pengaturan aplikasi untuk mengizinkan akses lokasi.',
      );
    }

    return const LocationAccessResult.ready();
  }

  Future<Position> getCurrentPosition() {
    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Stream<Position> positionStream({int distanceFilterMeters = 10}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    );
  }

  static GpsPoint toGpsPoint({
    required Position position,
    required String activityId,
  }) {
    final ts = position.timestamp;
    return GpsPoint(
      id: '${activityId}_gps_${ts.millisecondsSinceEpoch}',
      activityId: activityId,
      latitude: position.latitude,
      longitude: position.longitude,
      elevationMdpl: position.altitude,
      recordedAt: ts,
      isMocked: position.isMocked,
    );
  }
}
