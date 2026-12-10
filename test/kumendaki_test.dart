import 'package:flutter_test/flutter_test.dart';
import 'package:kumendaki/data/seed_data.dart';
import 'package:kumendaki/models/enums.dart';
import 'package:kumendaki/services/anti_cheat_validator.dart';
import 'package:kumendaki/services/rbac_service.dart';
import 'package:kumendaki/services/safety_gate_service.dart';
import 'package:kumendaki/services/sync_service.dart';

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
}
