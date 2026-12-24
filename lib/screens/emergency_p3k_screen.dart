import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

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

  Future<void> _launchEmergencyUri(
    BuildContext context, {
    required Uri uri,
    required String fallbackCopyText,
    required String fallbackMessage,
  }) async {
    try {
      final launched = await launchUrl(uri);
      if (launched || !context.mounted) return;
    } catch (_) {
      // Fallback to clipboard below when dialer/SMS is unavailable.
    }
    await Clipboard.setData(ClipboardData(text: fallbackCopyText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(fallbackMessage)),
    );
  }

  void _showSarActions(
    BuildContext context, {
    required String coordSummary,
  }) {
    final mountainName = mountain?.name ?? 'Lokasi Pendakian';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141A18),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HUBUNGI TIM SAR / DARURAT',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: KumendakiColors.statusDanger,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pilih saluran panggilan atau SMS darurat dengan koordinat GPS.',
                  style: TextStyle(fontSize: 14, color: Color(0xFFC9D1CD)),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: KumendakiColors.statusDanger,
                    child: Icon(Icons.phone_in_talk_rounded, color: Colors.white),
                  ),
                  title: const Text(
                    'Telepon BASARNAS (115)',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Panggilan langsung ke pusat pencarian & pertolongan',
                    style: TextStyle(color: Color(0xFF8A9590), fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _launchEmergencyUri(
                      context,
                      uri: Uri(scheme: 'tel', path: '115'),
                      fallbackCopyText: '115',
                      fallbackMessage:
                          'Nomor BASARNAS 115 disalin (perangkat tidak mendukung panggilan langsung).',
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: KumendakiColors.beaconOrange,
                    child: Icon(Icons.emergency_rounded, color: Colors.white),
                  ),
                  title: const Text(
                    'Telepon Darurat Nasional (112)',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Bebas pulsa untuk keadaan darurat umum',
                    style: TextStyle(color: Color(0xFF8A9590), fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _launchEmergencyUri(
                      context,
                      uri: Uri(scheme: 'tel', path: '112'),
                      fallbackCopyText: '112',
                      fallbackMessage:
                          'Nomor Darurat 112 disalin (perangkat tidak mendukung panggilan langsung).',
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF26302C),
                    child: Icon(Icons.sms_outlined, color: KumendakiColors.phosphorusLime),
                  ),
                  title: const Text(
                    'Kirim SMS Koordinat ke 115',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Sertakan lokasi: $coordSummary',
                    style: const TextStyle(color: Color(0xFF8A9590), fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    final smsBody =
                        'DARURAT KUMENDAKI ($mountainName): Butuh evakuasi/bantuan di koordinat $coordSummary.';
                    _launchEmergencyUri(
                      context,
                      uri: Uri(
                        scheme: 'sms',
                        path: '115',
                        queryParameters: {'body': smsBody},
                      ),
                      fallbackCopyText: smsBody,
                      fallbackMessage:
                          'Pesan darurat & koordinat disalin ke clipboard.',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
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
                  Row(
                    children: [
                      Expanded(
                        child: _EmergencyContactCard(
                          icon: Icons.phone_in_talk_outlined,
                          label: 'BASARNAS / SAR',
                          value: '115 / 112',
                          hint: 'Ketuk untuk hubungi',
                          accentColor: KumendakiColors.statusDanger,
                          onTap: () => _showSarActions(
                            context,
                            coordSummary: '$latText, $lonText ($elev mdpl)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _EmergencyContactCard(
                          icon: Icons.radio_outlined,
                          label: 'FREKUENSI HT',
                          value: '142.500 MHz',
                          hint: 'Ketuk untuk salin',
                          onTap: () {
                            Clipboard.setData(
                              const ClipboardData(text: '142.500 MHz'),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Frekuensi HT 142.500 MHz disalin ke clipboard.',
                                ),
                              ),
                            );
                          },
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
  final String? hint;
  final Color? accentColor;
  final VoidCallback? onTap;

  const _EmergencyContactCard({
    required this.icon,
    required this.label,
    required this.value,
    this.hint,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF141A18),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor?.withValues(alpha: 0.45) ??
                  const Color(0xFF26302C),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 18, color: accentColor ?? Colors.white),
                  if (onTap != null)
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: 14,
                      color: Color(0xFF8A9590),
                    ),
                ],
              ),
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
              if (hint != null) ...[
                const SizedBox(height: 4),
                Text(
                  hint!,
                  style: TextStyle(
                    fontSize: 11,
                    color: accentColor ?? const Color(0xFF8A9590),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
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
