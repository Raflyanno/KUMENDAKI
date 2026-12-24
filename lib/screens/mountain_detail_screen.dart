import 'package:material_ui/material_ui.dart';

import '../models/entities.dart';
import '../models/enums.dart';
import '../services/rbac_service.dart';
import '../services/safety_gate_service.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';
import '../widgets/design_widgets.dart';
import 'planner_screen.dart';

class MountainDetailScreen extends StatefulWidget {
  final Mountain mountain;
  final KumendakiState state;

  const MountainDetailScreen({
    super.key,
    required this.mountain,
    required this.state,
  });

  @override
  State<MountainDetailScreen> createState() => _MountainDetailScreenState();
}

class _MountainDetailScreenState extends State<MountainDetailScreen> {
  int _selectedRouteIdx = 0;
  bool _bookmarked = false;
  late Future<List<Checkpoint>> _checkpointsFuture;

  @override
  void initState() {
    super.initState();
    _checkpointsFuture = widget.state.getCheckpoints(widget.mountain.id);
  }

  String _mountainPhotoUrl(Mountain m) {
    final name = m.name.toLowerCase();
    if (name.contains('merbabu')) {
      return 'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('slamet')) {
      return 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('sindoro')) {
      return 'https://images.unsplash.com/photo-1605649487212-47bdab064df7?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('sumbing')) {
      return 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('prau')) {
      return 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('lawu')) {
      return 'https://images.unsplash.com/photo-1454496522488-7a8e488e8606?auto=format&fit=crop&w=1000&q=80';
    }
    return 'https://images.unsplash.com/photo-1486870591958-9b9d0d1dda99?auto=format&fit=crop&w=1000&q=80';
  }

  List<String> _routesFor(Mountain m) {
    if (m.name.toLowerCase().contains('merbabu')) {
      return ['Selo', 'Suwanting', 'Wekas', 'Thekelan'];
    }
    return ['Basecamp Utama', 'Jalur Timur', 'Jalur Selatan'];
  }

  Color _statusDotColor(VolcanicStatus status) {
    switch (status) {
      case VolcanicStatus.aman:
        return DesignColors.summit;
      case VolcanicStatus.waspada:
        return DesignColors.caution;
      case VolcanicStatus.siagaBlacklist:
        return DesignColors.hazard;
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.mountain;
    final routes = _routesFor(m);
    final selectedRoute = routes[_selectedRouteIdx % routes.length];
    final dotColor = _statusDotColor(m.volcanicStatus);
    final statusText = m.volcanicStatus == VolcanicStatus.aman
        ? 'STATUS: Buka'
        : 'STATUS: ${m.volcanicStatus.label}';

    final gate = SafetyGateService.evaluate(
      mountain: m,
      allMountains: widget.state.mountains,
    );

    return Scaffold(
      backgroundColor: DesignColors.canvas,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 270,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _mountainPhotoUrl(m),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: DesignColors.surface,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.transparent,
                          DesignColors.canvas,
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 16,
                    right: 16,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const GlassCircle(
                                size: 36,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                GlassPill(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: dotColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        statusText,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _bookmarked = !_bookmarked,
                                  ),
                                  child: GlassCircle(
                                    size: 36,
                                    child: Icon(
                                      _bookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 110),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Title & Elevation row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.region,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: DesignColors.zinc400,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.name.replaceFirst('Gunung ', ''),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: DesignColors.alpine,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${m.elevationMdpl} m',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: DesignColors.alpine,
                          ),
                        ),
                        Text(
                          selectedRoute,
                          style: const TextStyle(
                            fontSize: 11,
                            color: DesignColors.zinc400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Jalur Pendakian Resmi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Jalur Pendakian Resmi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: DesignColors.alpine,
                      ),
                    ),
                    Text(
                      '${routes.length} Basecamp Aktif',
                      style: const TextStyle(
                        fontSize: 11,
                        color: DesignColors.zinc400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(routes.length, (i) {
                      final active = i == _selectedRouteIdx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedRouteIdx = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? Colors.white
                                  : DesignColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active
                                    ? Colors.white
                                    : DesignColors.borderStrong,
                              ),
                            ),
                            child: Text(
                              routes[i],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? DesignColors.canvas
                                    : DesignColors.zinc400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),

                // 2x2 Metrics Grid
                Row(
                  children: [
                    const Expanded(
                      child: _MetricCard(
                        label: 'Jarak Sekali Jalan',
                        value: '5.6 km',
                        subtitle: 'Basecamp ke Puncak',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        label: 'Kenaikan Elevasi',
                        value: '+${(m.elevationMdpl * 0.42).round()} m',
                        subtitle: 'Radius ${m.safeRadiusKm.toStringAsFixed(1)} km',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(
                      child: _MetricCard(
                        label: 'Estimasi Pendakian',
                        value: '6j 30m',
                        subtitle: 'Sedang • Punggungan',
                        subtitleColor: DesignColors.summit,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        label: 'Ketersediaan Air',
                        value: m.weatherCondition == WeatherCondition.cerah
                            ? 'Rendah'
                            : 'Sedang',
                        valueColor: DesignColors.caution,
                        subtitle: 'Bawa 4L dari Basecamp',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Elevation Profile Card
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Profil Elevasi',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: DesignColors.alpine,
                                ),
                              ),
                              Text(
                                'Jalur $selectedRoute • Pos Pantau',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: DesignColors.zinc400,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'Max Slope 34°',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: DesignColors.zinc400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 82,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _ElevationLinePainter(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('BC',
                              style: TextStyle(
                                  fontSize: 10, color: DesignColors.zinc400)),
                          const Text('P1',
                              style: TextStyle(
                                  fontSize: 10, color: DesignColors.zinc400)),
                          const Text('P2',
                              style: TextStyle(
                                  fontSize: 10, color: DesignColors.zinc400)),
                          const Text('SB',
                              style: TextStyle(
                                  fontSize: 10, color: DesignColors.zinc400)),
                          Text(
                            '${m.elevationMdpl}m',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: DesignColors.alpine,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Checkpoint List
                FutureBuilder<List<Checkpoint>>(
                  future: _checkpointsFuture,
                  builder: (context, snapshot) {
                    final cps = snapshot.data ?? const [];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: DesignColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: DesignColors.borderStrong),
                      ),
                      child: Column(
                        children: cps.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final cp = entry.value;
                          final code = idx == cps.length - 1
                              ? 'PK'
                              : 'P${idx + 1}';
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: idx == cps.length - 1 ? 0 : 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: DesignColors.elevated,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: DesignColors.borderStrong,
                                    ),
                                  ),
                                  child: Text(
                                    code,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: DesignColors.alpine,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cp.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: DesignColors.alpine,
                                        ),
                                      ),
                                      Text(
                                        'Geofence ${cp.radiusMeters.toInt()} m',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: DesignColors.zinc400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${cp.elevationMdpl} m',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: DesignColors.alpine,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),

                // Summit Forecast
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: DesignColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DesignColors.borderStrong),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.nights_stay_outlined,
                        size: 20,
                        color: DesignColors.zinc400,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Summit Forecast • ${m.weatherCondition.label}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: DesignColors.alpine,
                              ),
                            ),
                            Text(
                              m.statusReason,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: DesignColors.zinc400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        gate.isAllowed ? 'Aman' : 'Waspada',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: gate.isAllowed
                              ? DesignColors.summit
                              : DesignColors.hazard,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
          color: DesignColors.canvas,
          child: SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: DesignColors.canvas,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              onPressed: () {
                if (!RbacService.canStartHike(widget.state.currentUser)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Peran Pengelola tidak dapat memulai sesi pendakian.',
                      ),
                    ),
                  );
                  return;
                }
                if (!gate.isAllowed) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: DesignColors.hazard,
                      content: Text(gate.message),
                    ),
                  );
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlannerScreen(
                      mountainId: m.id,
                      state: widget.state,
                    ),
                  ),
                );
              },
              child: Text(
                'Plan Hike via $selectedRoute  →',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color valueColor;
  final Color subtitleColor;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.subtitle,
    this.valueColor = DesignColors.alpine,
    this.subtitleColor = DesignColors.zinc400,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: DesignColors.zinc400,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ElevationLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = DesignColors.borderStrong
      ..strokeWidth = 0.8;
    for (int i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pts = [
      Offset(0, size.height * 0.85),
      Offset(size.width * 0.25, size.height * 0.65),
      Offset(size.width * 0.50, size.height * 0.48),
      Offset(size.width * 0.75, size.height * 0.28),
      Offset(size.width, size.height * 0.12),
    ];

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }

    final linePaint = Paint()
      ..color = DesignColors.alpine
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = DesignColors.summit;
    for (final p in pts) {
      canvas.drawCircle(p, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
