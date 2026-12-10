import '../models/entities.dart';
import '../models/enums.dart';

class SeedData {
  static const List<AppUser> demoUsers = [
    AppUser(
      id: 'usr_pendaki_01',
      displayName: 'Rafly (Pendaki)',
      email: 'rafly.pendaki@kumendaki.local',
      role: UserRole.pendaki,
    ),
    AppUser(
      id: 'usr_admin_01',
      displayName: 'Pengelola KUMENDAKI',
      email: 'admin@kumendaki.local',
      role: UserRole.admin,
    ),
    AppUser(
      id: 'usr_guest_00',
      displayName: 'Pengunjung Tamu',
      email: '-',
      role: UserRole.guest,
    ),
  ];

  static const List<String> originCities = [
    'Purwokerto',
    'Yogyakarta',
    'Semarang',
    'Solo',
  ];

  /// 6 Gunung Klaster Jawa Tengah & DIY (Data Simulasi MVP)
  static const List<Mountain> mountains = [
    Mountain(
      id: 'mtn_prau',
      name: 'Gunung Prau',
      region: 'Wonosobo / Banjarnegara (Jawa Tengah)',
      elevationMdpl: 2565,
      volcanicStatus: VolcanicStatus.aman,
      weatherCondition: WeatherCondition.cerah,
      statusReason: 'Aktivitas vulkanik normal (Level I). Jalur Patak Banteng dibuka.',
      safeRadiusKm: 0.0,
      referenceSource: 'MAGMA Indonesia & Cuplikan BMKG Desa Patak Banteng (Simulasi)',
      stickerId: 'stk_prau',
      stickerEmoji: '🌅',
    ),
    Mountain(
      id: 'mtn_sindoro',
      name: 'Gunung Sindoro',
      region: 'Temanggung / Wonosobo (Jawa Tengah)',
      elevationMdpl: 3153,
      volcanicStatus: VolcanicStatus.aman,
      weatherCondition: WeatherCondition.berawan,
      statusReason: 'Aktivitas normal (Level I). Jalur Kledung aman didaki.',
      safeRadiusKm: 0.0,
      referenceSource: 'MAGMA Indonesia & Cuplikan BMKG Kledung (Simulasi)',
      stickerId: 'stk_sindoro',
      stickerEmoji: '🏔️',
    ),
    Mountain(
      id: 'mtn_sumbing',
      name: 'Gunung Sumbing',
      region: 'Magelang / Wonosobo (Jawa Tengah)',
      elevationMdpl: 3371,
      volcanicStatus: VolcanicStatus.waspada,
      weatherCondition: WeatherCondition.hujanRingan,
      statusReason: 'Level II (Waspada). Hindari mendekati kawah dalam radius 1 km.',
      safeRadiusKm: 1.0,
      referenceSource: 'MAGMA Indonesia PVMBG (Simulasi)',
      stickerId: 'stk_sumbing',
      stickerEmoji: '🌋',
    ),
    Mountain(
      id: 'mtn_merbabu',
      name: 'Gunung Merbabu',
      region: 'Boyolali / Magelang (Jawa Tengah)',
      elevationMdpl: 3145,
      volcanicStatus: VolcanicStatus.aman,
      weatherCondition: WeatherCondition.cerah,
      statusReason: 'Aktivitas normal (Level I). Jalur Selo beroperasi normal.',
      safeRadiusKm: 0.0,
      referenceSource: 'MAGMA Indonesia & Cuplikan BMKG Selo (Simulasi)',
      stickerId: 'stk_merbabu',
      stickerEmoji: '⛺',
    ),
    Mountain(
      id: 'mtn_slamet',
      name: 'Gunung Slamet',
      region: 'Banyumas / Purbalingga / Pemalang (Jawa Tengah)',
      elevationMdpl: 3428,
      volcanicStatus: VolcanicStatus.waspada,
      weatherCondition: WeatherCondition.berawan,
      statusReason: 'Level II (Waspada). Dilarang beraktivitas dalam radius 2 km dari kawah puncak.',
      safeRadiusKm: 2.0,
      referenceSource: 'MAGMA Indonesia PVMBG (Simulasi)',
      stickerId: 'stk_slamet',
      stickerEmoji: '🦅',
    ),
    Mountain(
      id: 'mtn_merapi',
      name: 'Gunung Merapi',
      region: 'Sleman (DIY) / Boyolali / Magelang (Jateng)',
      elevationMdpl: 2930,
      volcanicStatus: VolcanicStatus.siagaBlacklist,
      weatherCondition: WeatherCondition.berawan,
      statusReason:
          'Level III (Siaga). Pendakian ditutup total karena potensi guguran lava & awan panas (radius bahaya 5–7 km).',
      safeRadiusKm: 7.0,
      referenceSource: 'MAGMA Indonesia / PVMBG per Oktober 2026 (Studi Kasus Blacklist)',
      stickerId: 'stk_merapi',
      stickerEmoji: '🔥',
    ),
  ];

  /// Checkpoint simulasi dengan radius geofence 50 meter
  static const List<Checkpoint> checkpoints = [
    // Gunung Prau (Jalur Patak Banteng - Simulasi)
    Checkpoint(
      id: 'cp_prau_0',
      mountainId: 'mtn_prau',
      sequenceOrder: 1,
      name: 'Basecamp Patak Banteng',
      latitude: -7.21300,
      longitude: 109.92200,
      elevationMdpl: 1970,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_prau_1',
      mountainId: 'mtn_prau',
      sequenceOrder: 2,
      name: 'Pos 1 Sikut Dewo',
      latitude: -7.20950,
      longitude: 109.92250,
      elevationMdpl: 2150,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_prau_2',
      mountainId: 'mtn_prau',
      sequenceOrder: 3,
      name: 'Pos 2 Canggal Walangan',
      latitude: -7.20550,
      longitude: 109.92300,
      elevationMdpl: 2340,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_prau_3',
      mountainId: 'mtn_prau',
      sequenceOrder: 4,
      name: 'Puncak Prau (Sunrise Camp)',
      latitude: -7.20150,
      longitude: 109.92350,
      elevationMdpl: 2565,
      radiusMeters: 50,
    ),
    // Default checkpoints untuk gunung lain (simulasi)
    Checkpoint(
      id: 'cp_sindoro_0',
      mountainId: 'mtn_sindoro',
      sequenceOrder: 1,
      name: 'Basecamp Kledung',
      latitude: -7.33800,
      longitude: 110.03600,
      elevationMdpl: 1410,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_sindoro_1',
      mountainId: 'mtn_sindoro',
      sequenceOrder: 2,
      name: 'Pos 2 Watu Tatah',
      latitude: -7.32200,
      longitude: 110.02100,
      elevationMdpl: 2250,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_sindoro_2',
      mountainId: 'mtn_sindoro',
      sequenceOrder: 3,
      name: 'Puncak Sindoro',
      latitude: -7.30000,
      longitude: 109.99200,
      elevationMdpl: 3153,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_merbabu_0',
      mountainId: 'mtn_merbabu',
      sequenceOrder: 1,
      name: 'Basecamp Selo',
      latitude: -7.49500,
      longitude: 110.45700,
      elevationMdpl: 1850,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_merbabu_1',
      mountainId: 'mtn_merbabu',
      sequenceOrder: 2,
      name: 'Sabana 1',
      latitude: -7.47200,
      longitude: 110.44800,
      elevationMdpl: 2700,
      radiusMeters: 50,
    ),
    Checkpoint(
      id: 'cp_merbabu_2',
      mountainId: 'mtn_merbabu',
      sequenceOrder: 3,
      name: 'Puncak Kenteng Songo',
      latitude: -7.45400,
      longitude: 110.44000,
      elevationMdpl: 3145,
      radiusMeters: 50,
    ),
  ];

  static TransitRoute getTransitRoute(String mountainId, String originCity) {
    if (mountainId == 'mtn_prau' && originCity == 'Purwokerto') {
      return const TransitRoute(
        id: 'tr_pwt_prau',
        mountainId: 'mtn_prau',
        originCity: 'Purwokerto',
        basecampName: 'Basecamp Patak Banteng (Dieng)',
        steps: [
          '1. Terminal Bulupitu Purwokerto -> Bus Efisiensi/Mikrobus menuju Terminal Mendolo Wonosobo (~3 jam).',
          '2. Terminal Mendolo -> Bus mikro jurusan Dieng, turun langsung di Basecamp Patak Banteng (~45 menit).',
        ],
        estimatedDuration: '3 jam 45 menit',
        estimatedCost: 'Rp55.000 – Rp75.000 (simulasi)',
      );
    }

    return TransitRoute(
      id: 'tr_${originCity.toLowerCase()}_$mountainId',
      mountainId: mountainId,
      originCity: originCity,
      basecampName: 'Basecamp Utama (Data Simulasi)',
      steps: [
        '1. Berangkat dari terminal/stasiun utama $originCity menuju terminal kabupaten terdekat.',
        '2. Lanjutkan angkutan umum/ojek pangkalan menuju basecamp resmi pendakian.',
      ],
      estimatedDuration: '3 – 5 jam (estimasi simulasi)',
      estimatedCost: 'Rp60.000 – Rp120.000 (simulasi)',
    );
  }

  /// Smart Checklist Dinamis (F1) berdasarkan durasi & cuaca
  static List<ChecklistItem> buildSmartChecklist({
    required HikeDuration duration,
    required WeatherCondition weather,
  }) {
    final items = <ChecklistItem>[
      ChecklistItem(
        id: 'chk_id',
        label: 'Kartu Identitas & Log Pendaftaran',
        isMandatory: true,
      ),
      ChecklistItem(
        id: 'chk_jacket',
        label: 'Jaket Windproof / Thermal (Anti Hipotermia)',
        isMandatory: true,
      ),
      ChecklistItem(
        id: 'chk_headlamp',
        label: 'Headlamp + Baterai Cadangan',
        isMandatory: true,
      ),
      ChecklistItem(
        id: 'chk_p3k',
        label: 'Kotak P3K Pribadi & Emergency Blanket',
        isMandatory: true,
      ),
      ChecklistItem(
        id: 'chk_water',
        label: 'Air Minum Minimal 1,5–2 Liter & Logistik',
        isMandatory: true,
      ),
      ChecklistItem(
        id: 'chk_raincoat',
        label: 'Jas Hujan / Ponco & Drybag',
        isMandatory: weather == WeatherCondition.hujanRingan ||
            weather == WeatherCondition.berawan,
      ),
    ];

    if (duration == HikeDuration.camping) {
      items.addAll([
        ChecklistItem(
          id: 'chk_tent',
          label: 'Tenda Double-Layer & Pasak',
          isMandatory: true,
        ),
        ChecklistItem(
          id: 'chk_sb',
          label: 'Sleeping Bag & Matras Aluminium Foil',
          isMandatory: true,
        ),
        ChecklistItem(
          id: 'chk_stove',
          label: 'Kompor Portable, Gas, & Nesting',
          isMandatory: false,
        ),
      ]);
    } else {
      items.add(
        ChecklistItem(
          id: 'chk_pole',
          label: 'Trekking Pole (Opsional Tektok)',
          isMandatory: false,
        ),
      );
    }

    return items;
  }

  /// Panduan P3K Luring (tersedia tanpa internet pada Layar 3)
  static const List<FirstAidGuide> offlineFirstAidGuides = [
    FirstAidGuide(
      title: 'Penanganan Hipotermia',
      symptoms: 'Menggigil hebat, bicara melantur, ujung jari pucat/kebiruan, mengantuk.',
      steps: [
        'Segera pindahkan pendaki ke tempat terlindung dari angin/hujan (tenda atau bivak).',
        'Ganti seluruh pakaian basah dengan pakaian kering berlapis.',
        'Bungkus tubuh menggunakan sleeping bag dan emergency blanket.',
        'Berikan minuman hangat manis jika korban sadar penuh.',
        'Hubungi tim evakuasi basecamp segera saat sinyal tersedia.',
      ],
    ),
    FirstAidGuide(
      title: 'Tersesat / Kabut Tebal',
      symptoms: 'Kehilangan penanda jalur (pita/plang pos), jarak pandang < 10 meter.',
      steps: [
        'Terapkan prinsip STOP: Sit (Duduk tenang), Think (Berpikir), Observe (Amati), Plan (Rencanakan).',
        'Jangan memisahkan diri dari rombongan atau menuruni lembah secara acak.',
        'Pantau titik GPS terakhir di Layar 3 KUMENDAKI untuk kembali ke jalur semula.',
        'Bunyikan peluit darurat 3 kali berulang sebagai sinyal lokasi.',
      ],
    ),
    FirstAidGuide(
      title: 'Keseleo / Cedera Engkel',
      symptoms: 'Nyeri tajam pada pergelangan kaki, bengkak, sulit menumpu beban.',
      steps: [
        'Hentikan perjalanan dan istirahatkan kaki korban (Rest).',
        'Kompres dingin area cedera bila memungkinkan (Ice).',
        'Balut dengan perban elastis secukupnya tanpa menghentikan aliran darah (Compression).',
        'Posisikan kaki sedikit lebih tinggi dari jantung saat beristirahat (Elevation).',
      ],
    ),
  ];

  /// 10 Titik GPX Normal Simulasi (untuk skenario U6)
  static List<GpsPoint> generateNormalPrauGpx(
    String activityId, {
    List<Checkpoint>? checkpoints,
    DateTime? startTime,
  }) {
    final start =
        startTime ?? DateTime.now().subtract(const Duration(hours: 2));

    final List<(double, double, double)> coords;
    if (checkpoints != null && checkpoints.isNotEmpty) {
      final ordered = [...checkpoints]
        ..sort((a, b) => a.sequenceOrder.compareTo(b.sequenceOrder));
      coords = [];
      for (int i = 0; i < ordered.length; i++) {
        final cp = ordered[i];
        final elev = 1800.0 + (i * 200.0);
        coords.add((cp.latitude, cp.longitude, elev));
        if (i < ordered.length - 1) {
          final next = ordered[i + 1];
          final nextElev = 1800.0 + ((i + 1) * 200.0);
          for (int step = 1; step <= 2; step++) {
            final t = step / 3.0;
            coords.add((
              cp.latitude + (next.latitude - cp.latitude) * t,
              cp.longitude + (next.longitude - cp.longitude) * t,
              elev + (nextElev - elev) * t,
            ));
          }
        }
      }
    } else {
      coords = [
        (-7.21300, 109.92200, 1970.0), // Basecamp (Check-in Pos 0)
        (-7.21180, 109.92215, 2030.0),
        (-7.21060, 109.92235, 2090.0),
        (-7.20950, 109.92250, 2150.0), // Pos 1 (Check-in Pos 1)
        (-7.20810, 109.92268, 2210.0),
        (-7.20680, 109.92285, 2280.0),
        (-7.20550, 109.92300, 2340.0), // Pos 2 (Check-in Pos 2)
        (-7.20410, 109.92318, 2420.0),
        (-7.20280, 109.92335, 2495.0),
        (-7.20150, 109.92350, 2565.0), // Puncak Prau (Check-in Pos 3)
      ];
    }

    final batchTag = start.millisecondsSinceEpoch;
    return List.generate(coords.length, (i) {
      final c = coords[i];
      return GpsPoint(
        id: '${activityId}_pt_${batchTag}_${i + 1}',
        activityId: activityId,
        latitude: c.$1,
        longitude: c.$2,
        elevationMdpl: c.$3,
        // Selisih 12 menit antar titik (~kecepatan jalan kaki wajar)
        recordedAt: start.add(Duration(minutes: i * 12)),
        isSynced: false,
      );
    });
  }

  /// GPX Palsu (Fake GPS): lompatan ~4,2 km dalam 30 detik (untuk skenario U3b)
  static List<GpsPoint> generateFakeGpsPrauGpx(
    String activityId, {
    DateTime? startTime,
    double startLat = -7.21300,
    double startLon = 109.92200,
    double startElev = 1970.0,
  }) {
    final start =
        startTime ?? DateTime.now().subtract(const Duration(minutes: 5));
    final batchTag = start.millisecondsSinceEpoch;
    return [
      GpsPoint(
        id: '${activityId}_fake_${batchTag}_1',
        activityId: activityId,
        latitude: startLat,
        longitude: startLon,
        elevationMdpl: startElev,
        recordedAt: start,
      ),
      GpsPoint(
        id: '${activityId}_fake_${batchTag}_2',
        activityId: activityId,
        // Lompatan ~4,2 km ke utara dalam 30 detik (~504 km/jam)
        latitude: startLat + 0.03780,
        longitude: startLon,
        elevationMdpl: startElev + 595.0,
        recordedAt: start.add(const Duration(seconds: 30)),
      ),
    ];
  }
}
