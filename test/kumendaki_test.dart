import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kumendaki/data/seed_data.dart';
import 'package:kumendaki/models/entities.dart';
import 'package:kumendaki/models/enums.dart';
import 'package:kumendaki/services/anti_cheat_validator.dart';
import 'package:kumendaki/services/bmkg_weather_service.dart';
import 'package:kumendaki/services/database_helper.dart';
import 'package:kumendaki/services/location_service.dart';
import 'package:kumendaki/services/rbac_service.dart';
import 'package:kumendaki/services/safety_gate_service.dart';
import 'package:kumendaki/services/sync_service.dart';
import 'package:kumendaki/state/app_state.dart';

void main() {
  group('Skenario Pengujian Proposal KUMENDAKI (U1–U4, U6)', () {
    test('U1: Gunung Prau (Aman) + Purwokerto + Camping meloloskan Safety Gate & checklist', () {
      final prau = SeedData.mountains.firstWhere((m) => m.id == 'mtn_prau');
      final gate = SafetyGateService.evaluate(
        mountain: prau,
        allMountains: SeedData.mountains,
      );
      final inputErr = SafetyGateService.validatePlanInput(
        originCity: 'Purwokerto',
        duration: HikeDuration.camping,
      );
      final route = SeedData.getTransitRoute(prau.id, 'Purwokerto');
      final checklist = SeedData.buildSmartChecklist(
        duration: HikeDuration.camping,
        weather: prau.weatherCondition,
      );

      expect(gate.isAllowed, isTrue);
      expect(inputErr, isNull);
      expect(route.originCity, 'Purwokerto');
      expect(checklist.any((c) => c.id == 'chk_tent' && c.isMandatory), isTrue);
    });

    test('U2: Input kota asal atau durasi kosong ditolak dengan pesan spesifik', () {
      final errOrigin = SafetyGateService.validatePlanInput(
        originCity: '',
        duration: HikeDuration.tektok,
      );
      final errDuration = SafetyGateService.validatePlanInput(
        originCity: 'Purwokerto',
        duration: null,
      );

      expect(errOrigin, isNotNull);
      expect(errDuration, isNotNull);
    });

    test('U3(a): Gunung Merapi berstatus Siaga-Blacklist dikunci & menyarankan alternatif', () {
      final merapi = SeedData.mountains.firstWhere((m) => m.id == 'mtn_merapi');
      final gate = SafetyGateService.evaluate(
        mountain: merapi,
        allMountains: SeedData.mountains,
      );

      expect(gate.isAllowed, isFalse);
      expect(gate.alternativeMountains, isNotEmpty);
    });

    test('U3(b): GPX palsu (lompatan 4,2 km dalam 30 detik) ditolak dengan poin 0', () {
      final fakePoints = SeedData.generateFakeGpsPrauGpx('act_fake');
      final prauCps =
          SeedData.checkpoints.where((c) => c.mountainId == 'mtn_prau').toList();

      final result = AntiCheatValidator.validate(
        points: fakePoints,
        mountainCheckpoints: prauCps,
      );

      expect(result.status, ValidationStatus.rejected);
      expect(result.pointsAwarded, 0);
      expect(result.unlockSticker, isFalse);
    });

    test('U4: Akun Pendaki memanggil endpoint ubah status menerima HTTP 403 Forbidden', () {
      final pendaki =
          SeedData.demoUsers.firstWhere((u) => u.role == UserRole.pendaki);
      final merapi = SeedData.mountains.firstWhere((m) => m.id == 'mtn_merapi');

      final res = RbacService.authorizeStatusUpdate(
        actor: pendaki,
        mountain: merapi,
        newStatus: VolcanicStatus.aman,
        referenceSource: 'Uji Coba Tidak Berhak',
      );

      expect(res.statusCode, 403);
      expect(res.isSuccess, isFalse);
      expect(res.data, isNull);
    });

    test('U6: 10/10 titik GPX normal lolos validasi & tersinkron tanpa duplikasi', () async {
      final syncService = SyncService();
      final normalPoints = SeedData.generateNormalPrauGpx('act_u6');
      final prauCps =
          SeedData.checkpoints.where((c) => c.mountainId == 'mtn_prau').toList();

      final firstSync = await syncService.syncPoints(normalPoints);
      final secondSync = await syncService.syncPoints(normalPoints);
      final validation = AntiCheatValidator.validate(
        points: normalPoints,
        mountainCheckpoints: prauCps,
      );

      expect(firstSync.totalUploaded, 10);
      expect(secondSync.totalUploaded, 0);
      expect(secondSync.duplicatesSkipped, 10);
      expect(syncService.getServerPointsForActivity('act_u6').length, 10);
      expect(validation.status, ValidationStatus.verified);
      expect(validation.unlockSticker, isTrue);
    });
  });

  group('Validasi Edge Case & State Offline KUMENDAKI', () {
    test('SafetyGate mengunci cuaca ekstrem dan memberi peringatan pada Waspada', () {
      final prau = SeedData.mountains.firstWhere((m) => m.id == 'mtn_prau');
      final badWeatherPrau = prau.copyWith(
        weatherCondition: WeatherCondition.hujanPetir,
      );
      final badDecision = SafetyGateService.evaluate(
        mountain: badWeatherPrau,
        allMountains: SeedData.mountains,
      );
      expect(badDecision.isAllowed, isFalse);
      expect(badDecision.hasWarning, isTrue);

      final waspadaPrau = prau.copyWith(
        volcanicStatus: VolcanicStatus.waspada,
      );
      final waspadaDecision = SafetyGateService.evaluate(
        mountain: waspadaPrau,
        allMountains: SeedData.mountains,
      );
      expect(waspadaDecision.isAllowed, isTrue);
      expect(waspadaDecision.hasWarning, isTrue);
    });

    test('AntiCheatValidator menolak jejak kurang dari 2 titik dan pos terlewat', () {
      final prauCps =
          SeedData.checkpoints.where((c) => c.mountainId == 'mtn_prau').toList();

      final tooFew = AntiCheatValidator.validate(
        points: [SeedData.generateNormalPrauGpx('act_few').first],
        mountainCheckpoints: prauCps,
      );
      expect(tooFew.status, ValidationStatus.rejected);
      expect(tooFew.pointsAwarded, 0);

      // Titik awal & akhir tanpa melewati pos tengah
      final t0 = DateTime(2026, 8, 1, 6, 0);
      final skipped = [
        GpsPoint(
          id: 'p1',
          activityId: 'act_skip',
          latitude: prauCps.first.latitude,
          longitude: prauCps.first.longitude,
          elevationMdpl: prauCps.first.elevationMdpl.toDouble(),
          recordedAt: t0,
        ),
        GpsPoint(
          id: 'p2',
          activityId: 'act_skip',
          latitude: prauCps.first.latitude + 0.001,
          longitude: prauCps.first.longitude,
          elevationMdpl: prauCps.first.elevationMdpl + 10,
          recordedAt: t0.add(const Duration(minutes: 10)),
        ),
      ];
      final skippedRes = AntiCheatValidator.validate(
        points: skipped,
        mountainCheckpoints: prauCps,
      );
      expect(skippedRes.status, ValidationStatus.rejected);
      expect(skippedRes.unlockSticker, isFalse);
    });

    test('KumendakiState mengelola RBAC, audit log, sync, dan stiker paspor', () async {
      final state = KumendakiState(db: DatabaseHelper.inMemory());
      await state.init();
      expect(state.isInitialized, isTrue);
      expect(state.mountains, hasLength(SeedData.mountains.length));

      final prau = state.getMountainById('mtn_prau');

      // Pendaki ditolak update status (403)
      final denied = await state.updateMountainStatus(
        mountain: prau,
        newStatus: VolcanicStatus.waspada,
        newWeather: WeatherCondition.cerah,
        referenceSource: 'Uji Pendaki',
      );
      expect(denied.statusCode, 403);
      expect(state.auditLogs, isEmpty);

      // Switch ke Admin dan update status -> berhasil & tercatat di audit log
      final admin =
          SeedData.demoUsers.firstWhere((u) => u.role == UserRole.admin);
      await state.switchUser(admin);
      final allowed = await state.updateMountainStatus(
        mountain: prau,
        newStatus: VolcanicStatus.waspada,
        newWeather: WeatherCondition.berawan,
        referenceSource: 'PVMBG Simulasi',
      );
      expect(allowed.statusCode, 200);
      expect(state.auditLogs, hasLength(1));
      expect(
        state.getMountainById('mtn_prau').volcanicStatus,
        VolcanicStatus.waspada,
      );

      // Selesaikan pendakian valid -> membuka stiker & menambah poin
      const actId = 'act_state_ok';
      final gpx = SeedData.generateNormalPrauGpx(actId);
      for (final pt in gpx) {
        await state.recordOfflineGpsPoint(pt);
      }
      final (validation, syncReport) = await state.finishAndValidateHike(
        activityId: actId,
        mountain: state.getMountainById('mtn_prau'),
        startedAt: gpx.first.recordedAt,
      );
      expect(validation.status, ValidationStatus.verified);
      expect(syncReport.totalUploaded, 10);
      expect(state.stickers.any((s) => s.mountainId == 'mtn_prau'), isTrue);
      expect(state.totalPoints, 250);
    });

    test('AntiCheatValidator menolak GPS perangkat dengan flag isMocked=true', () {
      final prauCps =
          SeedData.checkpoints.where((c) => c.mountainId == 'mtn_prau').toList();
      final mockedPoints = SeedData.generateNormalPrauGpx('act_mocked')
          .map((p) => p.copyWith(isMocked: true))
          .toList();

      final result = AntiCheatValidator.validate(
        points: mockedPoints,
        mountainCheckpoints: prauCps,
      );

      expect(result.status, ValidationStatus.rejected);
      expect(result.pointsAwarded, 0);
      expect(result.unlockSticker, isFalse);
      expect(result.reason, contains('Mock Location'));

      // Verifikasi round-trip serialisasi isMocked & konversi Position
      final map = mockedPoints.first.toMap();
      expect(map['is_mocked'], 1);
      expect(GpsPoint.fromMap(map).isMocked, isTrue);

      final pos = Position(
        longitude: 109.922,
        latitude: -7.213,
        timestamp: DateTime(2026, 8, 1, 7, 0),
        accuracy: 5,
        altitude: 2565,
        altitudeAccuracy: 3,
        heading: 0,
        headingAccuracy: 0,
        speed: 1.2,
        speedAccuracy: 0.5,
        isMocked: true,
      );
      final converted = LocationService.toGpsPoint(
        position: pos,
        activityId: 'act_pos',
      );
      expect(converted.isMocked, isTrue);
      expect(converted.elevationMdpl, 2565);
    });

    test('BmkgWeatherService memetakan JSON prakiraan BMKG dan memperbarui KumendakiState',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.host, 'api.bmkg.go.id');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'lokasi': {
                  'desa': 'Patakbanteng',
                  'kecamatan': 'Kejajar',
                },
                'cuaca': [
                  [
                    {
                      'weather': 95,
                      'weather_desc': 'Hujan Petir',
                      't': 14.0,
                      'hu': 92,
                    },
                  ],
                ],
              },
            ],
          }),
          200,
        );
      });

      final weatherService = BmkgWeatherService(client: mockClient);
      final state = KumendakiState(
        db: DatabaseHelper.inMemory(),
        weatherService: weatherService,
      );
      await state.init();

      final result = await state.refreshRemoteData();
      expect(result.weatherUpdated, 6);
      final prau = state.getMountainById('mtn_prau');
      expect(prau.weatherCondition, WeatherCondition.hujanPetir);
      expect(prau.referenceSource, contains('BMKG Open Data'));
    });

    test('AntiCheatValidator menolak koordinat di luar rentang geografis', () {
      final prauCps =
          SeedData.checkpoints.where((c) => c.mountainId == 'mtn_prau').toList();
      final invalidPoints = [
        GpsPoint(
          id: 'bad_1',
          activityId: 'act_bad',
          latitude: 95.0,
          longitude: 109.9,
          elevationMdpl: 2500,
          recordedAt: DateTime(2026, 8, 1, 7, 0),
        ),
        GpsPoint(
          id: 'bad_2',
          activityId: 'act_bad',
          latitude: -7.2,
          longitude: 109.9,
          elevationMdpl: 2510,
          recordedAt: DateTime(2026, 8, 1, 7, 5),
        ),
      ];

      final result = AntiCheatValidator.validate(
        points: invalidPoints,
        mountainCheckpoints: prauCps,
      );
      expect(result.status, ValidationStatus.rejected);
      expect(result.pointsAwarded, 0);
      expect(result.unlockSticker, isFalse);
    });
  });
}
