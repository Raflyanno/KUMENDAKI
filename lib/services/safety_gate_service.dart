import '../models/entities.dart';
import '../models/enums.dart';

class SafetyGateDecision {
  final bool isAllowed;
  final bool hasWarning;
  final String title;
  final String message;
  final List<Mountain> alternativeMountains;

  const SafetyGateDecision({
    required this.isAllowed,
    required this.hasWarning,
    required this.title,
    required this.message,
    this.alternativeMountains = const [],
  });
}

/// F1: Volcanic & Weather Safety Gate
class SafetyGateService {
  static SafetyGateDecision evaluate({
    required Mountain mountain,
    required List<Mountain> allMountains,
  }) {
    final safeAlternatives = allMountains
        .where((m) =>
            m.id != mountain.id &&
            m.volcanicStatus == VolcanicStatus.aman &&
            !m.weatherCondition.isExtreme)
        .toList();

    // Kunci otomatis untuk Level III (Siaga) / IV (Awas)
    if (mountain.volcanicStatus == VolcanicStatus.siagaBlacklist) {
      return SafetyGateDecision(
        isAllowed: false,
        hasWarning: true,
        title: 'AKSES PENDAKIAN DIKUNCI (SIAGA / BLACKLIST)',
        message:
            '${mountain.name} berstatus ${mountain.volcanicStatus.label}. ${mountain.statusReason}',
        alternativeMountains: safeAlternatives,
      );
    }

    // Kunci otomatis untuk cuaca ekstrem (BMKG hujan lebat / hujan petir)
    if (mountain.weatherCondition.isExtreme) {
      return SafetyGateDecision(
        isAllowed: false,
        hasWarning: true,
        title: 'AKSES DIKUNCI (CUACA EKSTREM)',
        message:
            'Prakiraan cuaca basecamp ${mountain.name} menunjukkan ${mountain.weatherCondition.label}. Tunda keberangkatan demi keselamatan.',
        alternativeMountains: safeAlternatives,
      );
    }

    // Izinkan dengan peringatan radius untuk Level II (Waspada)
    if (mountain.volcanicStatus == VolcanicStatus.waspada) {
      return SafetyGateDecision(
        isAllowed: true,
        hasWarning: true,
        title: 'PERINGATAN STATUS WASPADA (LEVEL II)',
        message:
            '${mountain.statusReason} Pastikan mematuhi radius aman ${mountain.safeRadiusKm.toStringAsFixed(1)} km dari kawah.',
      );
    }

    // Aman (Level I) dan cuaca kondusif
    return SafetyGateDecision(
      isAllowed: true,
      hasWarning: false,
      title: 'STATUS AMAN UNTUK PENDAKIAN',
      message:
          '${mountain.name} berstatus Aman (${mountain.weatherCondition.label}). Lengkapi rute transit dan Smart Checklist sebelum memulai.',
    );
  }

  /// Validasi input wajib perencanaan (skenario U2)
  static String? validatePlanInput({
    required String? originCity,
    required HikeDuration? duration,
  }) {
    if (originCity == null || originCity.trim().isEmpty) {
      return 'Kota asal wajib dipilih sebelum melanjutkan.';
    }
    if (duration == null) {
      return 'Durasi pendakian (Tektok atau Camping) wajib dipilih.';
    }
    return null;
  }
}
