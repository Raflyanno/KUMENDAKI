import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/entities.dart';
import '../models/enums.dart';
import '../services/anti_cheat_validator.dart';
import '../services/sync_service.dart';
import '../state/app_state.dart';
import '../theme/kumendaki_theme.dart';
import 'passport_screen.dart';
import 'share_card_screen.dart';

/// Layar 08 (Figma: 08_Anti_Cheat_Summit_Verification):
/// Hasil Audit GPS Anti-Kecurangan & Pembukaan Stiker Puncak
class SummitVerificationScreen extends StatelessWidget {
  final KumendakiState state;
  final Mountain mountain;
  final ValidationResult validation;
  final SyncReport syncReport;
  final Duration duration;

  const SummitVerificationScreen({
    super.key,
    required this.state,
    required this.mountain,
    required this.validation,
    required this.syncReport,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final verified = validation.status == ValidationStatus.verified;
    final bgColor =
        verified ? KumendakiColors.deepPine : const Color(0xFF2B1414);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _VerificationTopoPainter()),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // Top Summary Pill & Title
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: verified
                          ? KumendakiColors.phosphorusLime
                          : const Color(0xFFFBE4E2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${mountain.name.toUpperCase()} • ${mountain.elevationMdpl} MDPL',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: verified
                            ? const Color(0xFF0B0E0D)
                            : KumendakiColors.statusDanger,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  verified ? 'Ekspedisi Tervalidasi!' : 'Validasi Puncak Ditolak',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  verified
                      ? 'Selamat, ${state.currentUser.displayName} — jejak GPS lolos audit anti-curang.'
                      : 'Anomali jejak GPS terdeteksi oleh sistem anti-kecurangan.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFC9D1CD),
                  ),
                ),
                const SizedBox(height: 22),

                // Centerpiece Sticker Stage
                SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (verified
                                      ? KumendakiColors.phosphorusLime
                                      : KumendakiColors.statusDanger)
                                  .withValues(alpha: 0.26),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Transform.rotate(
                        angle: 6 * math.pi / 180,
                        child: Container(
                          width: 156,
                          height: 156,
                          decoration: BoxDecoration(
                            color: verified
                                ? Colors.white
                                : const Color(0xFF3B1E1E),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: verified
                                  ? KumendakiColors.phosphorusLime
                                  : KumendakiColors.statusDanger,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                verified ? mountain.stickerEmoji : '🚫',
                                style: const TextStyle(fontSize: 54),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                mountain.name
                                    .replaceFirst('Gunung ', '')
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: verified
                                      ? KumendakiColors.deepPine
                                      : Colors.white,
                                ),
                              ),
                              Text(
                                '${mountain.elevationMdpl} MDPL',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: verified
                                      ? const Color(0xFF5C6662)
                                      : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        child: Transform.rotate(
                          angle: -3 * math.pi / 180,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: verified
                                  ? KumendakiColors.beaconOrange
                                  : KumendakiColors.statusDanger,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              verified
                                  ? 'STIKER BARU TERBUKA!'
                                  : 'STIKER DIKUNCI',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.66,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Points & Sync Pills
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: verified
                            ? KumendakiColors.beaconOrange
                            : KumendakiColors.statusDanger,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        verified
                            ? '+${validation.pointsAwarded} Poin Pendaki'
                            : '0 Poin (Ditolak)',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: KumendakiColors.phosphorusLime,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${syncReport.totalUploaded} Titik Tersinkron',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0B0E0D),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Glassmorphic Anti-Cheat Audit Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            verified
                                ? Icons.verified_user_outlined
                                : Icons.gpp_bad_outlined,
                            size: 18,
                            color: verified
                                ? KumendakiColors.phosphorusLime
                                : const Color(0xFFFF8A80),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              verified
                                  ? 'VALIDASI SISTEM ANTI-CHEAT LULUS'
                                  : 'AUDIT TELEMETRI MENDETEKSI ANOMALI',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: verified
                                    ? KumendakiColors.phosphorusLime
                                    : const Color(0xFFFF8A80),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: Colors.white12),
                      const SizedBox(height: 10),
                      Text(
                        validation.reason,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Sinkronisasi Idempotency: ${syncReport.totalUploaded} titik diunggah, ${syncReport.duplicatesSkipped} duplikat dilewati (${syncReport.elapsed.inMilliseconds} ms).',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: Color(0xFFC9D1CD),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Primary CTA -> PassportScreen
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: KumendakiColors.beaconOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PassportScreen(
                            state: state,
                            latestValidation: validation,
                            latestSyncReport: syncReport,
                          ),
                        ),
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Tempel Stiker ke Paspor Profil',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
                if (verified) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.06),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ShareCardScreen(
                              state: state,
                              mountain: mountain,
                              duration: duration,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text(
                        'Buat Kartu Bagikan Rute',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationTopoPainter extends CustomPainter {
  const _VerificationTopoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 10; i++) {
      final path = Path();
      final y = size.height * (0.08 + i * 0.09);
      path.moveTo(0, y);
      path.cubicTo(
        size.width * 0.3,
        y - 25,
        size.width * 0.7,
        y + 25,
        size.width,
        y - 6,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
