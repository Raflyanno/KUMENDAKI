import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/seed_data.dart';
import '../models/entities.dart';
import '../theme/kumendaki_theme.dart';

/// Layar 06 (Figma: 06_Offline_Emergency_&_P3K_Guide):
/// Mode Darurat 100% Offline, Koordinat GPS Perangkat, Kontak SAR, dan 4 Triase P3K
class EmergencyP3kScreen extends StatelessWidget {
  final Mountain? mountain;
  final double? currentLat;
  final double? currentLon;
  final double? currentElevation;

  const EmergencyP3kScreen({
    super.key,
    this.mountain,
    this.currentLat,
    this.currentLon,
    this.currentElevation,
  });

  String _formatCoord(double value, String posDir, String negDir) {
    final dir = value >= 0 ? posDir : negDir;
    final abs = value.abs();
    final deg = abs.floor();
    final minFloat = (abs - deg) * 60;
    final min = minFloat.floor();
    final sec = ((minFloat - min) * 60).toStringAsFixed(1);
    return '$deg°${min.toString().padLeft(2, '0')}\'$sec"$dir';
  }

  @override
  Widget build(BuildContext context) {
    final lat = currentLat ?? -7.2116;
    final lon = currentLon ?? 109.9228;
    final elev = currentElevation?.toInt() ?? mountain?.elevationMdpl ?? 2480;
    final latText = _formatCoord(lat, 'N', 'S');
    final lonText = _formatCoord(lon, 'E', 'W');

    return Theme(
      data: ThemeData.dark(useMaterial3: true),
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0E0D),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Tactical Red Header
            Container(
              color: KumendakiColors.statusDanger,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0E0D),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3.5,
                                backgroundColor:
                                    KumendakiColors.phosphorusLime,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'MODE DARURAT • 100% OFFLINE',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.44,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Panduan Darurat & P3K',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.84,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dirancang untuk terbaca jelas saat kabut, hujan, atau panik. Teks besar, kontras tinggi, tanpa sinyal.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Hazard Band
            const SizedBox(
              height: 12,
              width: double.infinity,
              child: CustomPaint(painter: _EmergencyHazardBandPainter()),
            ),

            // Body Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Offline GPS Beacon
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141A18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF2A3330)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.gps_fixed_rounded,
                              size: 16,
                              color: KumendakiColors.phosphorusLime,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'GPS LOCK • TANPA JARINGAN SELULER',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: KumendakiColors.phosphorusLime,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Koordinat GPS Perangkat (Tanpa Sinyal Seluler):',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFC9D1CD),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const SizedBox(
                              width: 34,
                              child: Text(
                                'LAT',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: Color(0xFF8A9590),
                                ),
                              ),
                            ),
                            Text(
                              latText,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const SizedBox(
                              width: 34,
                              child: Text(
                                'LON',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: Color(0xFF8A9590),
                                ),
                              ),
                            ),
                            Text(
                              lonText,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: KumendakiColors.phosphorusLime,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$elev MDPL',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0B0E0D),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border:
                                    Border.all(color: const Color(0xFF3A4541)),
                              ),
                              child: const Text(
                                'AKURASI ±4 M',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFC9D1CD),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF141A18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text: '$latText, $lonText ($elev mdpl)',
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Koordinat darurat disalin ke clipboard.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text(
                              'Salin Koordinat',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // SAR & HT Frequency Row
                  const Row(
                    children: [
                      Expanded(
                        child: _EmergencyContactCard(
                          icon: Icons.phone_in_talk_outlined,
                          label: 'BASARNAS / SAR',
                          value: '115 / 112',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _EmergencyContactCard(
                          icon: Icons.radio_outlined,
                          label: 'FREKUENSI HT',
                          value: '142.500 MHz',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  const Text(
                    'TRIASE CEPAT',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: KumendakiColors.statusDanger,
                      letterSpacing: 0.88,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Protokol Pertolongan Pertama',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.44,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Triase Cards from SeedData.offlineFirstAidGuides
                  ...SeedData.offlineFirstAidGuides.asMap().entries.map((e) {
                    final idx = e.key;
                    final guide = e.value;
                    final accentColors = [
                      KumendakiColors.statusWarning,
                      KumendakiColors.beaconOrange,
                      KumendakiColors.phosphorusLime,
                      KumendakiColors.statusDanger,
                    ];
                    final accent = accentColors[idx % accentColors.length];
                    final number = (idx + 1).toString().padLeft(2, '0');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141A18),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF26302C)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(width: 6, color: accent),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    14, 16, 16, 18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          number,
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: accent,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            guide.title,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Gejala: ${guide.symptoms}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFFFCD34D),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...guide.steps.map(
                                      (s) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: Text(
                                          '• $s',
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            color: Color(0xFFD8DDD9),
                                            height: 1.45,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 8),
                  const Text(
                    'Panduan ini adalah pertolongan pertama, bukan pengganti tenaga medis. Hubungi SAR / 112 / Basarnas 115 secepatnya bila kondisi memburuk.',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Color(0xFF8A9590),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _EmergencyContactCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141A18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF26302C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 9.5,
              color: Color(0xFF8A9590),
              letterSpacing: 0.38,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyHazardBandPainter extends CustomPainter {
  const _EmergencyHazardBandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF141A18);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final stripePaint = Paint()..color = KumendakiColors.statusDanger;
    const stripeWidth = 10.0;
    for (double x = -size.height;
        x < size.width + size.height;
        x += stripeWidth * 2) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + stripeWidth, size.height)
        ..lineTo(x + stripeWidth + size.height, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, stripePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
