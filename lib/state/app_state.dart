import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/anti_cheat_validator.dart';
import '../services/auth_service.dart';
import '../services/backend_config.dart';
import '../services/bmkg_weather_service.dart';
import '../services/database_helper.dart';
import '../services/rbac_service.dart';
import '../services/sync_service.dart';

class RemoteRefreshResult {
  final int mountainsUpdated;
  final int weatherUpdated;
  final bool usedSupabase;
  final String message;

  const RemoteRefreshResult({
    required this.mountainsUpdated,
    required this.weatherUpdated,
    required this.usedSupabase,
    required this.message,
  });
}

/// State Manager terpadu aplikasi KUMENDAKI (terhubung ke SQLite lokal + Supabase + BMKG)
class KumendakiState extends ChangeNotifier {
  final DatabaseHelper _db;
  final SyncService syncService;
  final AuthService authService;
  final BmkgWeatherService weatherService;

  KumendakiState({
    DatabaseHelper? db,
    SyncService? syncService,
    AuthService? authService,
    BmkgWeatherService? weatherService,
  })  : _db = db ?? DatabaseHelper.instance,
        syncService = syncService ?? SyncService(),
        authService = authService ?? AuthService(),
        weatherService = weatherService ?? BmkgWeatherService();

  AppUser currentUser = SeedData.demoUsers.first; // Default: Pendaki
  List<Mountain> mountains = [];
  List<SafetyAuditLog> auditLogs = [];
  List<UserPassportSticker> stickers = [];
  int totalPoints = 0;
  bool isInitialized = false;
  bool onboardingCompleted = false;
  bool isRefreshingRemote = false;

  Future<void> init() async {
    final signedInUser = await authService.loadSignedInProfile();
    if (signedInUser != null) {
      currentUser = signedInUser;
    }
    mountains = await _db.getMountains();
    auditLogs = await _db.getAuditLogs();
    stickers = await _db.getStickers(currentUser.id);
    totalPoints = stickers.length * 250;
    onboardingCompleted = await _db.getOnboardingCompleted();
    isInitialized = true;
    notifyListeners();
  }

  Future<AuthResult> signInWithSupabase({
    required String email,
    required String password,
  }) async {
    final res = await authService.signIn(email: email, password: password);
    if (res.success && res.user != null) {
      await switchUser(res.user!);
    }
    return res;
  }

  Future<AuthResult> signUpWithSupabase({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final res = await authService.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
    if (res.success && res.user != null) {
      await switchUser(res.user!);
    }
    return res;
  }

  Future<void> signOutSupabase() async {
    await authService.signOut();
    await switchUser(SeedData.demoUsers.first);
  }

  /// Sinkronisasi data gunung dari Supabase (jika dikonfigurasi) dan prakiraan cuaca live BMKG.
  Future<RemoteRefreshResult> refreshRemoteData() async {
    isRefreshingRemote = true;
    notifyListeners();

    int mountainsUpdated = 0;
    int weatherUpdated = 0;
    bool usedSupabase = false;

    try {
      final client = BackendConfig.clientOrNull;
      if (client != null) {
        try {
          final rows = await client.from('mountains').select();
          for (final raw in rows) {
            final map = Map<String, dynamic>.from(raw as Map);
            final mountain = Mountain.fromMap(map);
            await _db.updateMountain(mountain);
            mountainsUpdated++;
          }
          usedSupabase = true;
        } catch (_) {
          // Abaikan bila offline atau tabel belum tersedia, lanjut pakai cache SQLite.
        }
      }

      final currentList = await _db.getMountains();
      final weatherMap = await weatherService.fetchAllCluster();
      for (final m in currentList) {
        final snap = weatherMap[m.id];
        if (snap != null) {
          final updated = m.copyWith(
            weatherCondition: snap.condition,
            referenceSource: snap.sourceLabel,
          );
          await _db.updateMountain(updated);
          weatherUpdated++;
        }
      }

      mountains = await _db.getMountains();

      final msg = weatherUpdated == 0 && !usedSupabase
          ? 'Mode offline: menampilkan cache SQLite lokal.'
          : 'Diperbarui: $weatherUpdated cuaca BMKG${usedSupabase ? ' & $mountainsUpdated gunung dari Supabase' : ''}.';

      return RemoteRefreshResult(
        mountainsUpdated: mountainsUpdated,
        weatherUpdated: weatherUpdated,
        usedSupabase: usedSupabase,
        message: msg,
      );
    } finally {
      isRefreshingRemote = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    onboardingCompleted = true;
    await _db.setOnboardingCompleted(true);
    notifyListeners();
  }

  Future<void> switchUser(AppUser user) async {
    currentUser = user;
    stickers = await _db.getStickers(currentUser.id);
    totalPoints = stickers.length * 250;
    notifyListeners();
  }

  Mountain getMountainById(String id) {
    return mountains.firstWhere((m) => m.id == id);
  }

  Future<List<Checkpoint>> getCheckpoints(String mountainId) {
    return _db.getCheckpointsForMountain(mountainId);
  }

  /// F4 + N1: Pembaruan status gunung dengan pengecekan RBAC & pencatatan audit
  Future<ApiResponse<SafetyAuditLog>> updateMountainStatus({
    required Mountain mountain,
    required VolcanicStatus newStatus,
    required WeatherCondition newWeather,
    required String referenceSource,
  }) async {
    final response = RbacService.authorizeStatusUpdate(
      actor: currentUser,
      mountain: mountain,
      newStatus: newStatus,
      referenceSource: referenceSource,
    );

    if (!response.isSuccess || response.data == null) {
      return response;
    }

    final updated = mountain.copyWith(
      volcanicStatus: newStatus,
      weatherCondition: newWeather,
      referenceSource: referenceSource.trim(),
      statusReason: newStatus == VolcanicStatus.siagaBlacklist
          ? 'Status dinaikkan menjadi Siaga-Blacklist oleh Pengelola ($referenceSource).'
          : newStatus == VolcanicStatus.waspada
              ? 'Status Waspada (Level II). Patuhi radius aman ($referenceSource).'
              : 'Status Aman (Level I). Jalur dibuka ($referenceSource).',
    );

    await _db.updateMountain(updated);
    await _db.insertAuditLog(response.data!);

    final client = BackendConfig.clientOrNull;
    if (client != null && client.auth.currentUser != null) {
      try {
        await client
            .from('mountains')
            .update(updated.toMap())
            .eq('id', updated.id);
        await client.from('safety_audit_logs').insert(response.data!.toMap());
      } catch (_) {
        // RLS/offline fallback: perubahan tetap tersimpan di SQLite lokal.
      }
    }

    mountains = await _db.getMountains();
    auditLogs = await _db.getAuditLogs();
    notifyListeners();
    return response;
  }

  Future<void> recordOfflineGpsPoint(GpsPoint point) async {
    await _db.insertGpsPointTransactional(point);
  }

  Future<List<GpsPoint>> loadActivityPoints(String activityId) {
    return _db.getGpsPoints(activityId);
  }

  /// F3 + N3: Sinkronisasi antrean GPS + Validasi Antikecurangan + Buka Stiker Paspor
  Future<(ValidationResult, SyncReport)> finishAndValidateHike({
    required String activityId,
    required Mountain mountain,
    required DateTime startedAt,
  }) async {
    final localPoints = await _db.getGpsPoints(activityId);
    final checkpoints = await _db.getCheckpointsForMountain(mountain.id);

    // 1. Sinkronisasi antrean ke server simulasi (idempotent)
    final syncReport = await syncService.syncPoints(localPoints);
    await _db.markPointsSynced(activityId);

    // 2. Validasi puncak antikecurangan
    final validation = AntiCheatValidator.validate(
      points: localPoints,
      mountainCheckpoints: checkpoints,
    );

    // 3. Simpan hasil sesi pendakian
    final activity = HikeActivity(
      id: activityId,
      userId: currentUser.id,
      mountainId: mountain.id,
      startedAt: startedAt,
      endedAt: DateTime.now(),
      validationStatus: validation.status,
      validationMessage: validation.reason,
      pointsEarned: validation.pointsAwarded,
      checkedInCheckpointIds: validation.verifiedCheckpointIds,
    );
    await _db.saveHikeActivity(activity);

    // 4. Buka stiker paspor jika valid
    if (validation.unlockSticker) {
      final existing = stickers.where((s) => s.mountainId == mountain.id);
      if (existing.isEmpty) {
        final newSticker = UserPassportSticker(
          id: 'stk_${currentUser.id}_${mountain.id}',
          userId: currentUser.id,
          mountainId: mountain.id,
          mountainName: mountain.name,
          stickerEmoji: mountain.stickerEmoji,
          posX: 40.0 + (stickers.length * 45.0) % 180,
          posY: 40.0 + (stickers.length * 35.0) % 140,
          rotationDeg: (stickers.length % 2 == 0) ? -6.0 : 6.0,
          unlockedAt: DateTime.now(),
        );
        await _db.upsertSticker(newSticker);
        stickers = await _db.getStickers(currentUser.id);
      }
      totalPoints += validation.pointsAwarded;
    }

    notifyListeners();
    return (validation, syncReport);
  }

  Future<void> updateStickerTransform(UserPassportSticker updated) async {
    await _db.upsertSticker(updated);
    stickers = await _db.getStickers(currentUser.id);
    notifyListeners();
  }
}
