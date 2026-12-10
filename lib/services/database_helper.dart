import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../data/seed_data.dart';
import '../models/entities.dart';

/// Penyimpanan Luring SQLite (Offline-First) dengan Penulisan Transaksional per Titik GPS
/// serta fallback in-memory saat dijalankan di Web (kIsWeb).
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  Database? _db;

  // Penyimpanan in-memory khusus mode Web (kIsWeb)
  final List<Mountain> _memMountains = List<Mountain>.from(SeedData.mountains);
  final List<Checkpoint> _memCheckpoints =
      List<Checkpoint>.from(SeedData.checkpoints);
  final Map<String, HikeActivity> _memActivities = {};
  final Map<String, List<GpsPoint>> _memGpsPoints = {};
  final List<UserPassportSticker> _memStickers = [];
  final List<SafetyAuditLog> _memAuditLogs = [];

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Database SQLite tidak digunakan pada mode Web.');
    }
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'kumendaki_offline.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE mountains (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            region TEXT NOT NULL,
            elevation_mdpl INTEGER NOT NULL,
            volcanic_status TEXT NOT NULL,
            weather_condition TEXT NOT NULL,
            status_reason TEXT NOT NULL,
            safe_radius_km REAL NOT NULL,
            reference_source TEXT NOT NULL,
            sticker_id TEXT NOT NULL,
            sticker_emoji TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE checkpoints (
            id TEXT PRIMARY KEY,
            mountain_id TEXT NOT NULL,
            sequence_order INTEGER NOT NULL,
            name TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            elevation_mdpl INTEGER NOT NULL,
            radius_meters REAL NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE hike_activities (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            mountain_id TEXT NOT NULL,
            started_at TEXT NOT NULL,
            ended_at TEXT,
            validation_status TEXT NOT NULL,
            validation_message TEXT,
            points_earned INTEGER NOT NULL,
            checked_in_ids TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE gps_points (
            id TEXT PRIMARY KEY,
            activity_id TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            elevation_mdpl REAL NOT NULL,
            recorded_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE user_passport_stickers (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            mountain_id TEXT NOT NULL,
            mountain_name TEXT NOT NULL,
            sticker_emoji TEXT NOT NULL,
            pos_x REAL NOT NULL,
            pos_y REAL NOT NULL,
            rotation_deg REAL NOT NULL,
            unlocked_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE safety_audit_logs (
            id TEXT PRIMARY KEY,
            mountain_id TEXT NOT NULL,
            mountain_name TEXT NOT NULL,
            admin_id TEXT NOT NULL,
            admin_name TEXT NOT NULL,
            previous_status TEXT NOT NULL,
            new_status TEXT NOT NULL,
            reference_source TEXT NOT NULL,
            changed_at TEXT NOT NULL
          )
        ''');

        // Seed data awal 6 gunung Jateng-DIY & checkpoints
        final batch = db.batch();
        for (final m in SeedData.mountains) {
          batch.insert('mountains', m.toMap());
        }
        for (final cp in SeedData.checkpoints) {
          batch.insert('checkpoints', cp.toMap());
        }
        await batch.commit(noResult: true);
      },
    );
  }

  Future<List<Mountain>> getMountains() async {
    if (kIsWeb) {
      return List<Mountain>.from(_memMountains);
    }
    final db = await database;
    final rows = await db.query('mountains');
    return rows.map(Mountain.fromMap).toList();
  }

  Future<void> updateMountain(Mountain mountain) async {
    if (kIsWeb) {
      final idx = _memMountains.indexWhere((m) => m.id == mountain.id);
      if (idx != -1) {
        _memMountains[idx] = mountain;
      } else {
        _memMountains.add(mountain);
      }
      return;
    }
    final db = await database;
    await db.update(
      'mountains',
      mountain.toMap(),
      where: 'id = ?',
      whereArgs: [mountain.id],
    );
  }

  Future<List<Checkpoint>> getCheckpointsForMountain(String mountainId) async {
    if (kIsWeb) {
      final list = _memCheckpoints
          .where((cp) => cp.mountainId == mountainId)
          .toList()
        ..sort((a, b) => a.sequenceOrder.compareTo(b.sequenceOrder));
      return list;
    }
    final db = await database;
    final rows = await db.query(
      'checkpoints',
      where: 'mountain_id = ?',
      whereArgs: [mountainId],
      orderBy: 'sequence_order ASC',
    );
    return rows.map(Checkpoint.fromMap).toList();
  }

  /// Penulisan transaksional per titik GPS agar bertahan saat aplikasi ditutup paksa (N3 / U6)
  Future<void> insertGpsPointTransactional(GpsPoint point) async {
    if (kIsWeb) {
      final list = _memGpsPoints.putIfAbsent(point.activityId, () => []);
      final existingIdx = list.indexWhere((p) => p.id == point.id);
      if (existingIdx != -1) {
        list[existingIdx] = point;
      } else {
        list.add(point);
      }
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'gps_points',
        point.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<List<GpsPoint>> getGpsPoints(String activityId) async {
    if (kIsWeb) {
      final list = List<GpsPoint>.from(_memGpsPoints[activityId] ?? const [])
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
      return list;
    }
    final db = await database;
    final rows = await db.query(
      'gps_points',
      where: 'activity_id = ?',
      whereArgs: [activityId],
      orderBy: 'recorded_at ASC',
    );
    return rows.map(GpsPoint.fromMap).toList();
  }

  Future<void> markPointsSynced(String activityId) async {
    if (kIsWeb) {
      final list = _memGpsPoints[activityId];
      if (list != null) {
        for (var i = 0; i < list.length; i++) {
          list[i] = list[i].copyWith(isSynced: true);
        }
      }
      return;
    }
    final db = await database;
    await db.update(
      'gps_points',
      {'is_synced': 1},
      where: 'activity_id = ?',
      whereArgs: [activityId],
    );
  }

  Future<void> saveHikeActivity(HikeActivity activity) async {
    if (kIsWeb) {
      _memActivities[activity.id] = activity;
      return;
    }
    final db = await database;
    await db.insert(
      'hike_activities',
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<UserPassportSticker>> getStickers(String userId) async {
    if (kIsWeb) {
      return _memStickers.where((s) => s.userId == userId).toList();
    }
    final db = await database;
    final rows = await db.query(
      'user_passport_stickers',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map(UserPassportSticker.fromMap).toList();
  }

  Future<void> upsertSticker(UserPassportSticker sticker) async {
    if (kIsWeb) {
      final idx = _memStickers.indexWhere((s) => s.id == sticker.id);
      if (idx != -1) {
        _memStickers[idx] = sticker;
      } else {
        _memStickers.add(sticker);
      }
      return;
    }
    final db = await database;
    await db.insert(
      'user_passport_stickers',
      sticker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// SAFETY_AUDIT_LOGS bersifat append-only (tidak menyediakan metode delete)
  Future<void> insertAuditLog(SafetyAuditLog log) async {
    if (kIsWeb) {
      _memAuditLogs.insert(0, log);
      return;
    }
    final db = await database;
    await db.insert('safety_audit_logs', log.toMap());
  }

  Future<List<SafetyAuditLog>> getAuditLogs() async {
    if (kIsWeb) {
      return List<SafetyAuditLog>.from(_memAuditLogs);
    }
    final db = await database;
    final rows = await db.query(
      'safety_audit_logs',
      orderBy: 'changed_at DESC',
    );
    return rows.map(SafetyAuditLog.fromMap).toList();
  }
}