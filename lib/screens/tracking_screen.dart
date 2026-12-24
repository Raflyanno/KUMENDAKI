import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

import '../data/seed_data.dart';
import '../models/entities.dart';
import '../services/geo_utils.dart';
import '../services/location_service.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';
import 'emergency_p3k_screen.dart';
import 'summit_verification_screen.dart';

class TrackingScreen extends StatefulWidget {
  final Mountain mountain;
  final KumendakiState state;

  const TrackingScreen({
    super.key,
    required this.mountain,
    required this.state,
  });

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final LocationService _locationService = LocationService();
  late final String _activityId;
  late final DateTime _startedAt;
  bool _airplaneModeSim = true;
  bool _isPaused = false;
  bool _isLiveGpsActive = false;
  bool _isRequestingGps = false;
  String? _gpsStatusError;
  StreamSubscription<Position>? _gpsSub;
  Timer? _elapsedTimer;
  int _elapsedSeconds = 0;
  List<Checkpoint> _checkpoints = [];
  List<GpsPoint> _recordedPoints = [];
  final Set<String> _checkedInIds = {};
  double _currentElevation = 1970;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _activityId = 'act_${_startedAt.millisecondsSinceEpoch}';
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_isPaused) {
        setState(() => _elapsedSeconds++);
      }
    });
    _initData();
  }

  @override
  void dispose() {
    _gpsSub?.cancel();
    _elapsedTimer?.cancel();
    super.dispose();
  }

  String get _elapsedFormatted {
    final hours = (_elapsedSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((_elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  Future<void> _toggleLiveGps() async {
    if (_isLiveGpsActive) {
      await _gpsSub?.cancel();
      _gpsSub = null;
      if (mounted) {
        setState(() => _isLiveGpsActive = false);
      }
      return;
    }

    setState(() {
      _isRequestingGps = true;
      _gpsStatusError = null;
    });

    final access = await _locationService.ensurePermission();
    if (!access.isReady) {
      if (mounted) {
        setState(() {
          _isRequestingGps = false;
          _gpsStatusError = access.errorMessage;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignColors.hazard,
            content: Text(access.errorMessage ?? 'Akses GPS ditolak.'),
          ),
        );
      }
      return;
    }

    try {
      final initialPos = await _locationService.getCurrentPosition();
      final initialPoint = LocationService.toGpsPoint(
        position: initialPos,
        activityId: _activityId,
      );
      await _recordPointsBatch([initialPoint]);

      _gpsSub = _locationService
          .positionStream(distanceFilterMeters: 10)
          .listen((pos) async {
        if (_isPaused) return;
        final pt = LocationService.toGpsPoint(
          position: pos,
          activityId: _activityId,
        );
        await _recordPointsBatch([pt]);
      }, onError: (Object err) {
        if (!mounted) return;
        setState(() {
          _isLiveGpsActive = false;
          _gpsStatusError = 'Koneksi GPS terputus: $err';
        });
      });

      if (mounted) {
        setState(() {
          _isLiveGpsActive = true;
          _isRequestingGps = false;
        });
        if (initialPos.isMocked) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: DesignColors.hazard,
              content: Text(
                'Peringatan: Perangkat terdeteksi menggunakan Mock Location / Fake GPS.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRequestingGps = false;
          _isLiveGpsActive = false;
          _gpsStatusError = 'Gagal mengunci sinyal GPS: $e';
        });
      }
    }
  }

  Future<void> _initData() async {
    final cps = await widget.state.getCheckpoints(widget.mountain.id);
    if (mounted) {
      setState(() {
        _checkpoints = cps;
        if (cps.isNotEmpty) {
          _currentElevation = cps.first.elevationMdpl.toDouble();
        }
      });
    }
  }

  Future<void> _recordPointsBatch(List<GpsPoint> batch) async {
    for (final pt in batch) {
      await widget.state.recordOfflineGpsPoint(pt);
      for (final cp in _checkpoints) {
        final dist = GeoUtils.distanceMeters(
          lat1: pt.latitude,
          lon1: pt.longitude,
          lat2: cp.latitude,
          lon2: cp.longitude,
        );
        if (dist <= cp.radiusMeters) {
          _checkedInIds.add(cp.id);
        }
      }
    }

    final stored = await widget.state.loadActivityPoints(_activityId);
    if (mounted) {
      setState(() {
        _recordedPoints = stored;
        if (stored.isNotEmpty) {
          _currentElevation = stored.last.elevationMdpl;
        }
      });
    }
  }

  /// Simulasi U6: Merekam titik GPX normal ke SQLite dalam Mode Pesawat
  Future<void> _simulateNormal10Points() async {
    final startTime = _recordedPoints.isNotEmpty
        ? _recordedPoints.last.recordedAt.add(const Duration(minutes: 12))
        : DateTime.now().subtract(const Duration(hours: 2));
    final gpx = SeedData.generateNormalPrauGpx(
      _activityId,
      checkpoints: _checkpoints,
      startTime: startTime,
    );
    await _recordPointsBatch(gpx);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${gpx.length}/${gpx.length} titik GPX normal tersimpan secara transaksional ke SQLite (Mode Pesawat).',
          ),
        ),
      );
    }
  }

  /// Simulasi U3(b): Merekam GPX Fake GPS (lompatan 4,2 km dalam 30 detik)
  Future<void> _simulateFakeGps() async {
    final startTime = _recordedPoints.isNotEmpty
        ? _recordedPoints.last.recordedAt.add(const Duration(minutes: 1))
        : DateTime.now().subtract(const Duration(minutes: 5));
    final firstCp = _checkpoints.isNotEmpty ? _checkpoints.first : null;
    final gpx = SeedData.generateFakeGpsPrauGpx(
      _activityId,
      startTime: startTime,
      startLat: firstCp?.latitude ?? -7.21300,
      startLon: firstCp?.longitude ?? 109.92200,
    );
    await _recordPointsBatch(gpx);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: DesignColors.hazard,
          content: Text(
            'Log Fake GPS (4,2 km / 30 detik) direkam ke SQLite untuk uji U3(b).',
          ),
        ),
      );
    }
  }

  Future<void> _checkInSingleCheckpoint(Checkpoint cp) async {
    final startTime = _recordedPoints.isNotEmpty
        ? _recordedPoints.last.recordedAt.add(const Duration(minutes: 15))
        : DateTime.now().subtract(const Duration(minutes: 30));
    final pt = GpsPoint(
      id: '${_activityId}_cp_${cp.id}_${startTime.millisecondsSinceEpoch}',
      activityId: _activityId,
      latitude: cp.latitude,
      longitude: cp.longitude,
      elevationMdpl: cp.elevationMdpl.toDouble(),
      recordedAt: startTime,
    );
    await _recordPointsBatch([pt]);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Check-in ${cp.name} tercatat ke SQLite.')),
      );
    }
  }

  Future<void> _finishAndSync() async {
    if (_airplaneModeSim) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Masih dalam Mode Pesawat! Matikan Mode Pesawat untuk sinkronisasi & validasi.',
          ),
        ),
      );
      return;
    }

    final (validation, syncReport) = await widget.state.finishAndValidateHike(
      activityId: _activityId,
      mountain: widget.mountain,
      startedAt: _startedAt,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SummitVerificationScreen(
          mountain: widget.mountain,
          validation: validation,
          syncReport: syncReport,
          state: widget.state,
          duration: DateTime.now().difference(_startedAt),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.mountain;
    final shortName = m.name.replaceFirst('Gunung ', '');
    final baseElev =
        _checkpoints.isNotEmpty ? _checkpoints.first.elevationMdpl : 1820;
    final vertClimbed = (_currentElevation - baseElev).clamp(0, 9999).toInt();
    final progress = _checkpoints.isEmpty
        ? 0.0
        : (_checkedInIds.length / _checkpoints.length).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: DesignColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Top Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: DesignColors.alpine,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: _airplaneModeSim
                            ? DesignColors.summit
                            : DesignColors.caution,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _airplaneModeSim
                          ? 'GPS Offline Lock • ${_recordedPoints.length} pts'
                          : 'Online Sync Ready • ${_recordedPoints.length} pts',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: DesignColors.summit,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _elapsedFormatted,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DesignColors.alpine,
                      ),
                    ),
                    Text(
                      _isPaused ? 'Paused' : 'Elapsed',
                      style: const TextStyle(
                        fontSize: 10,
                        color: DesignColors.zinc400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$shortName • ${m.region}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: DesignColors.alpine,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 14),

            // Ridge Wind Advisory Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DesignColors.caution.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: DesignColors.caution.withValues(alpha: 0.35),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: DesignColors.caution,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Ridge Wind Advisory',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: DesignColors.caution,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '34 km/h',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: DesignColors.caution,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Dense fog rolling over ridge after 15:30 WIB. Reach camp before 14:30.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: DesignColors.alpine,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Live Elevation & Progress Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DesignColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: DesignColors.borderStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _recordedPoints.isEmpty
                            ? 'Menunggu Kunci GPS...'
                            : '${_recordedPoints.last.latitude.toStringAsFixed(4)}° S • ${_recordedPoints.last.longitude.toStringAsFixed(4)}° E',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10.5,
                          color: DesignColors.zinc400,
                        ),
                      ),
                      const Text(
                        'Puncak',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: DesignColors.zinc400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 74,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _ActiveProgressPainter(progress: progress),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LiveMetric(
                        label: 'Ketinggian',
                        value: '${_currentElevation.toInt()} m',
                      ),
                      _LiveMetric(
                        label: 'Elevasi Naik',
                        value: '+$vertClimbed m',
                        valueColor: DesignColors.summit,
                      ),
                      _LiveMetric(
                        label: 'Ke Puncak',
                        value: '${((1.0 - progress) * 4.8).toStringAsFixed(1)} km',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Uji Titik & Mode Pesawat Controls
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DesignColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: DesignColors.borderStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Uji Titik & Mode Luring',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: DesignColors.alpine,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(
                          () => _airplaneModeSim = !_airplaneModeSim,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _airplaneModeSim
                                ? DesignColors.caution.withValues(alpha: 0.16)
                                : DesignColors.summit.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _airplaneModeSim
                                    ? Icons.airplanemode_active
                                    : Icons.wifi_rounded,
                                size: 13,
                                color: _airplaneModeSim
                                    ? DesignColors.caution
                                    : DesignColors.summit,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _airplaneModeSim
                                    ? 'Mode Pesawat: ON'
                                    : 'Mode Pesawat: OFF',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: _airplaneModeSim
                                      ? DesignColors.caution
                                      : DesignColors.summit,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _isLiveGpsActive
                            ? DesignColors.hazard.withValues(alpha: 0.2)
                            : DesignColors.summit.withValues(alpha: 0.18),
                        foregroundColor: _isLiveGpsActive
                            ? DesignColors.hazard
                            : DesignColors.summit,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      onPressed: _isRequestingGps ? null : _toggleLiveGps,
                      icon: Icon(
                        _isLiveGpsActive
                            ? Icons.gps_off_rounded
                            : Icons.my_location_rounded,
                        size: 16,
                      ),
                      label: Text(
                        _isRequestingGps
                            ? 'Mengunci GPS Perangkat...'
                            : _isLiveGpsActive
                                ? 'Hentikan GPS Nyata (Aktif)'
                                : 'Aktifkan GPS Perangkat Nyata',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (_gpsStatusError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _gpsStatusError!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: DesignColors.hazard,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: DesignColors.elevated,
                            foregroundColor: DesignColors.alpine,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          onPressed: _simulateNormal10Points,
                          icon: const Icon(
                            Icons.gps_fixed,
                            size: 16,
                            color: DesignColors.summit,
                          ),
                          label: const Text(
                            'Uji Titik Normal (U6)',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: DesignColors.hazard,
                            side: const BorderSide(color: DesignColors.hazard),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          onPressed: _simulateFakeGps,
                          icon: const Icon(Icons.bug_report_outlined, size: 16),
                          label: const Text(
                            'Fake GPS (U3b)',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Pos Checkpoint Progress
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DesignColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: DesignColors.borderStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pos Checkpoint Progress',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: DesignColors.alpine,
                        ),
                      ),
                      Text(
                        '${_checkedInIds.length} / ${_checkpoints.length} Passed',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: DesignColors.zinc400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._checkpoints.asMap().entries.map((entry) {
                    final cp = entry.value;
                    final passed = _checkedInIds.contains(cp.id);
                    final isNext = !passed &&
                        _checkpoints
                            .take(entry.key)
                            .every((prev) => _checkedInIds.contains(prev.id));

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isNext
                              ? DesignColors.elevated
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: isNext
                              ? Border.all(color: DesignColors.borderStrong)
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              passed
                                  ? Icons.check_circle_rounded
                                  : isNext
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_unchecked_rounded,
                              size: 18,
                              color: passed
                                  ? DesignColors.summit
                                  : isNext
                                      ? Colors.white
                                      : DesignColors.zinc500,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cp.name,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: passed || isNext
                                          ? DesignColors.alpine
                                          : DesignColors.zinc400,
                                    ),
                                  ),
                                  Text(
                                    '${cp.elevationMdpl} m${isNext ? " • Active target" : ""}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isNext
                                          ? DesignColors.summit
                                          : DesignColors.zinc400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isNext)
                              GestureDetector(
                                onTap: () => _checkInSingleCheckpoint(cp),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Check In',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: DesignColors.canvas,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DesignColors.alpine,
                      side: const BorderSide(color: DesignColors.borderStrong),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      if (_recordedPoints.isEmpty) {
                        setState(() => _isPaused = !_isPaused);
                      } else {
                        _finishAndSync();
                      }
                    },
                    icon: Icon(
                      _recordedPoints.isEmpty
                          ? (_isPaused ? Icons.play_arrow : Icons.pause)
                          : Icons.cloud_upload_outlined,
                      size: 18,
                    ),
                    label: Text(
                      _recordedPoints.isEmpty
                          ? (_isPaused ? 'Resume Track' : 'Pause Track')
                          : 'Sync & Validate',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: DesignColors.hazard.withValues(alpha: 0.2),
                      foregroundColor: DesignColors.hazard,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: DesignColors.hazard.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    onPressed: () {
                      final lastPt = _recordedPoints.isNotEmpty
                          ? _recordedPoints.last
                          : null;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmergencyP3kScreen(
                            mountain: widget.mountain,
                            currentLat: lastPt?.latitude,
                            currentLon: lastPt?.longitude,
                            currentElevation: _currentElevation,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.sos_rounded, size: 18),
                    label: const Text(
                      'SAR Beacon',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _LiveMetric({
    required this.label,
    required this.value,
    this.valueColor = DesignColors.alpine,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: DesignColors.zinc400),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _ActiveProgressPainter extends CustomPainter {
  final double progress;
  _ActiveProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = DesignColors.borderStrong
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final start = Offset(0, size.height * 0.85);
    final end = Offset(size.width, size.height * 0.15);
    canvas.drawLine(start, end, basePaint);

    final current = Offset(
      size.width * progress.clamp(0.05, 1.0),
      size.height * (0.85 - 0.70 * progress.clamp(0.05, 1.0)),
    );

    final activePaint = Paint()
      ..color = DesignColors.summit
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, current, activePaint);

    canvas.drawCircle(
      current,
      5,
      Paint()..color = DesignColors.summit,
    );
    canvas.drawCircle(
      end,
      3.5,
      Paint()..color = DesignColors.zinc400,
    );
  }

  @override
  bool shouldRepaint(covariant _ActiveProgressPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
