import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/kumendaki_theme.dart';
import 'home_screen.dart';

/// Layar 01 (Figma: 01_Splash_&_Onboarding): Splash & Onboarding KUMENDAKI
class OnboardingScreen extends StatelessWidget {
  final KumendakiState state;

  const OnboardingScreen({super.key, required this.state});

  Future<void> _goToHome(BuildContext context) async {
    await state.completeOnboarding();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen(state: state)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KumendakiColors.deepPine,
      body: Stack(
        children: [
          // Topographic contour backdrop
          const Positioned.fill(
            child: CustomPaint(
              painter: _TopoBackdropPainter(),
            ),
          ),
          // Layered mountain silhouettes at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 360,
            child: CustomPaint(
              painter: _MountainSilhouettePainter(),
            ),
          ),
          // Bottom gradient scrim for CTA readability
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 260,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      KumendakiColors.deepPine.withValues(alpha: 0.0),
                      KumendakiColors.deepPine.withValues(alpha: 0.88),
                      KumendakiColors.deepPine,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Main foreground content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Brand Hero
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.06),
                                    border: Border.all(
                                      color: KumendakiColors.phosphorusLime
                                          .withValues(alpha: 0.55),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.explore_outlined,
                                    size: 40,
                                    color: KumendakiColors.phosphorusLime,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'KUMENDAKI',
                                  style: TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 2.4,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Navigasi Cerdas, Aman & Terpersonalisasi di Atap Nusantara',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFFC9D1CD),
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: KumendakiColors.phosphorusLime
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: const Text(
                                    'FIELD JOURNAL • EKSPEDISI NO. 001',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: KumendakiColors.phosphorusLime,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Glassmorphic Feature Cards
                          const Padding(
                            padding: EdgeInsets.fromLTRB(20, 26, 20, 0),
                            child: Column(
                              children: [
                                _GlassFeatureCard(
                                  icon: Icons.warning_amber_rounded,
                                  title:
                                      'Filter Otomatis Status Vulkanik & Cuaca',
                                  subtitle:
                                      'Sinkron PVMBG & BMKG — jalur berbahaya dikunci otomatis',
                                ),
                                SizedBox(height: 10),
                                _GlassFeatureCard(
                                  icon: Icons.gps_fixed_rounded,
                                  title: 'Pelacakan GPS Offline Antar-Pos',
                                  subtitle:
                                      'Geofence 25 m per pos, hemat baterai, tanpa sinyal seluler',
                                ),
                                SizedBox(height: 10),
                                _GlassFeatureCard(
                                  icon: Icons.verified_user_outlined,
                                  title:
                                      'Paspor Digital & Koleksi Stiker Gunung',
                                  subtitle:
                                      'Validasi anti-fake GPS, satu stiker untuk tiap puncak',
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // Bottom CTA
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                            child: Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: FilledButton(
                                    onPressed: () => _goToHome(context),
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          KumendakiColors.beaconOrange,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      elevation: 6,
                                      shadowColor: KumendakiColors.beaconOrange
                                          .withValues(alpha: 0.4),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Mulai Ekspedisi',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward_rounded,
                                            size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: () => _goToHome(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                  ),
                                  child: const Text(
                                    'Masuk ke Akun Pendaki',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'DATA STATUS: PVMBG ESDM & BMKG • MODE OFFLINE TERSEDIA',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF8A9590),
                                    letterSpacing: 0.38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _GlassFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: KumendakiColors.beaconOrange.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: KumendakiColors.beaconOrange,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFC9D1CD).withValues(alpha: 0.85),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopoBackdropPainter extends CustomPainter {
  const _TopoBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 10; i++) {
      final path = Path();
      final yOffset = size.height * (0.08 + i * 0.085);
      path.moveTo(0, yOffset);
      path.cubicTo(
        size.width * 0.28,
        yOffset - 28 + (i % 3) * 10,
        size.width * 0.68,
        yOffset + 30 - (i % 2) * 12,
        size.width,
        yOffset - 8,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MountainSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backPaint = Paint()
      ..color = const Color(0xFF1F3D2B).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    final backPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.42)
      ..lineTo(size.width * 0.25, size.height * 0.18)
      ..lineTo(size.width * 0.52, size.height * 0.36)
      ..lineTo(size.width * 0.78, size.height * 0.12)
      ..lineTo(size.width, size.height * 0.34)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(backPath, backPaint);

    final frontPaint = Paint()
      ..color = const Color(0xFF102420).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final frontPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.56)
      ..lineTo(size.width * 0.35, size.height * 0.32)
      ..lineTo(size.width * 0.64, size.height * 0.48)
      ..lineTo(size.width * 0.88, size.height * 0.28)
      ..lineTo(size.width, size.height * 0.44)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
