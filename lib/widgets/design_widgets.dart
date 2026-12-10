import 'package:material_ui/material_ui.dart';
import '../theme/design_system_theme.dart';

/// Glass pill container matching .glass-pill from design.html
class GlassPill extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry borderRadius;

  const GlassPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: DesignColors.glassPillBg,
        borderRadius: borderRadius,
        border: Border.all(color: DesignColors.borderStrong),
      ),
      child: child,
    );
  }
}

/// Glass circle container matching .glass-circle from design.html
class GlassCircle extends StatelessWidget {
  final Widget child;
  final double size;

  const GlassCircle({
    super.key,
    required this.child,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: DesignColors.glassCircleBg,
        shape: BoxShape.circle,
        border: Border.all(color: DesignColors.borderStrong),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Glass dock matching .glass-dock from design.html
class GlassDock extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassDock({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: DesignColors.glassDockBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: DesignColors.borderStrong),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.58),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Phone frame matching .phone-frame from design.html (390px wide)
class PhoneFrame extends StatelessWidget {
  final Widget child;

  const PhoneFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 390,
      constraints: const BoxConstraints(minWidth: 390),
      decoration: BoxDecoration(
        color: DesignColors.canvas,
        borderRadius: BorderRadius.circular(44),
        border: Border.all(color: const Color(0x1CFFFFFF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 72,
            offset: const Offset(0, 32),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.08),
            blurRadius: 0,
            spreadRadius: 1,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Card vignette gradient overlay matching .card-vignette from design.html
class CardVignette extends StatelessWidget {
  final Widget child;

  const CardVignette({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x470B0E11),
                  Color(0x0A0B0E11),
                  Color(0x380B0E11),
                  Color(0xDB0B0E11),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Mountain title text matching .mountain-title from design.html
class MountainTitle extends StatelessWidget {
  final String text;
  final double fontSize;

  const MountainTitle({
    super.key,
    required this.text,
    this.fontSize = 50,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF5F7FA),
          Color(0x8F8FA8A8),
        ],
      ).createShader(bounds),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -0.04,
          height: 0.94,
        ),
      ),
    );
  }
}

/// Hero vignette gradient overlay matching .hero-vignette from design.html
class HeroVignette extends StatelessWidget {
  final Widget child;

  const HeroVignette({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x850B0E11),
                  Color(0x1F0B0E11),
                  Color(0xB80B0E11),
                  Color(0xFF0B0E11),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}