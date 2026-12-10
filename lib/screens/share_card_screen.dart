import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/entities.dart';
import '../state/app_state.dart';
import '../theme/kumendaki_theme.dart';

/// Layar 10 (Figma: 10_Expedition_Share_Card_Strava_Style):
/// Kartu Ekspedisi Siap Bagikan (Story 9:16, Feed 4:5, PNG Transparan)
class ShareCardScreen extends StatefulWidget {
  final KumendakiState state;
  final Mountain mountain;
  final Duration duration;

  const ShareCardScreen({
    super.key,
    required this.state,
    required this.mountain,
    this.duration = const Duration(hours: 6, minutes: 42),
  });

  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  int _selectedFormat = 0; // 0 = Story 9:16, 1 = Feed 4:5, 2 = Transparan

  String get _formatSubtitle {
    switch (_selectedFormat) {
      case 1:
        return 'Format Feed 4:5 • 1080 × 1350 px';
      case 2:
        return 'Overlay PNG Transparan • 1080 × 1920 px';
      default:
        return 'Format Story 9:16 • 1080 × 1920 px';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hours = widget.duration.inHours.toString().padLeft(2, '0');
    final mins = (widget.duration.inMinutes % 60).toString().padLeft(2, '0');
    final isTransparent = _selectedFormat == 2;
    final cardHeight = _selectedFormat == 1 ? 350.0 : 450.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F4EE),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          children: [
            // AppBar
            Row(
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFDFD9CE)),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: Color(0xFF141A18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kartu Ekspedisi Siap Bagikan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF141A18),
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        _formatSubtitle,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF5C6662),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Story Preview Stage
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 270,
                height: cardHeight,
                decoration: BoxDecoration(
                  color: isTransparent
                      ? const Color(0xFF1E2926)
                      : KumendakiColors.deepPine,
                  gradient: isTransparent
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF16302B),
                            Color(0xFF284B3E),
                            Color(0xFF0E1B18),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(22),
                  border: isTransparent
                      ? Border.all(
                          color: const Color(0xFF5C6662),
                          width: 1.5,
                        )
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: KumendakiColors.deepPine.withValues(alpha: 0.28),
                      blurRadius: 30,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: _ShareTopoOverlayPainter()),
                    ),
                    // 3D glowing elevation path
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 112,
                      height: 130,
                      child: CustomPaint(
                        painter: _ShareElevationRoutePainter(),
                      ),
                    ),
                    // Header Brand & Sticker
                    Positioned(
                      left: 18,
                      top: 22,
                      right: 18,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'KUMENDAKI',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 2.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.state.currentUser.displayName
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 9,
                                  color: Colors.white.withValues(alpha: 0.75),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                          Transform.rotate(
                            angle: 8 * math.pi / 180,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: KumendakiColors.phosphorusLime,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.mountain.stickerEmoji,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  Text(
                                    widget.mountain.name
                                        .replaceFirst('Gunung ', '')
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w800,
                                      color: KumendakiColors.deepPine,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom Stats & Verified Stamp
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.mountain.name.toUpperCase()} • ${widget.mountain.elevationMdpl} MDPL',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const _ShareStat(
                                  label: 'REGION', value: 'Jateng'),
                              _ShareStat(
                                label: 'PUNCAK',
                                value: '${widget.mountain.elevationMdpl}m',
                              ),
                              _ShareStat(
                                label: 'WAKTU',
                                value: '${hours}j ${mins}m',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Transform.rotate(
                            angle: -3 * math.pi / 180,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B0E0D).withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: KumendakiColors.phosphorusLime,
                                  width: 1.5,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 13,
                                    color: KumendakiColors.phosphorusLime,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'TERVERIFIKASI KUMENDAKI',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: KumendakiColors.phosphorusLime,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Format Selector Pills
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _FormatPill(
                  label: 'Story 9:16',
                  selected: _selectedFormat == 0,
                  onTap: () => setState(() => _selectedFormat = 0),
                ),
                const SizedBox(width: 8),
                _FormatPill(
                  label: 'Feed 4:5',
                  selected: _selectedFormat == 1,
                  onTap: () => setState(() => _selectedFormat = 1),
                ),
                const SizedBox(width: 8),
                _FormatPill(
                  label: 'PNG Transparan',
                  selected: _selectedFormat == 2,
                  onTap: () => setState(() => _selectedFormat = 2),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Save HD Button
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Kartu ekspedisi ${widget.mountain.name} (${_formatSubtitle.split('•').first.trim()}) siap disimpan.',
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: KumendakiColors.deepPine,
                  side: const BorderSide(
                    color: KumendakiColors.deepPine,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.download_outlined, size: 19),
                label: const Text(
                  'Simpan Gambar HD',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Share CTA
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Membuka sheet bagikan untuk ${widget.mountain.name}...',
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: KumendakiColors.beaconOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.share_outlined, size: 19),
                label: const Text(
                  'Bagikan ke Instagram Story / WhatsApp',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareStat extends StatelessWidget {
  final String label;
  final String value;

  const _ShareStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 8,
              color: Colors.white.withValues(alpha: 0.6),
              letterSpacing: 0.48,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FormatPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? KumendakiColors.deepPine : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? KumendakiColors.deepPine
                : const Color(0xFFDFD9CE),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF141A18),
          ),
        ),
      ),
    );
  }
}

class _ShareTopoOverlayPainter extends CustomPainter {
  const _ShareTopoOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 8; i++) {
      final path = Path();
      final y = size.height * (0.1 + i * 0.11);
      path.moveTo(0, y);
      path.cubicTo(
        size.width * 0.3,
        y - 20,
        size.width * 0.7,
        y + 20,
        size.width,
        y - 5,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShareElevationRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = KumendakiColors.beaconOrange.withValues(alpha: 0.35)
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final linePaint = Paint()
      ..color = KumendakiColors.phosphorusLime
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(8, size.height * 0.85)
      ..lineTo(size.width * 0.28, size.height * 0.62)
      ..lineTo(size.width * 0.55, size.height * 0.45)
      ..lineTo(size.width * 0.76, size.height * 0.25)
      ..lineTo(size.width - 8, size.height * 0.12);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);

    final summitDot = Paint()..color = KumendakiColors.phosphorusLime;
    canvas.drawCircle(
      Offset(size.width - 8, size.height * 0.12),
      5,
      summitDot,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
