import 'enums.dart';

/// Entitas 1: USERS (minimasi data: hanya id, displayName, email, role)
class AppUser {
  final String id;
  final String displayName;
  final String email;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.displayName,
    required this.email,
    required this.role,
  });
}

/// Entitas 2: MOUNTAINS
class Mountain {
  final String id;
  final String name;
  final String region;
  final int elevationMdpl;
  final VolcanicStatus volcanicStatus;
  final WeatherCondition weatherCondition;
  final String statusReason;
  final double safeRadiusKm;
  final String referenceSource;
  final String stickerId;
  final String stickerEmoji;

  const Mountain({
    required this.id,
    required this.name,
    required this.region,
    required this.elevationMdpl,
    required this.volcanicStatus,
    required this.weatherCondition,
    required this.statusReason,
    required this.safeRadiusKm,
    required this.referenceSource,
    required this.stickerId,
    required this.stickerEmoji,
  });

  bool get isBlacklisted => volcanicStatus == VolcanicStatus.siagaBlacklist;

  Mountain copyWith({
    VolcanicStatus? volcanicStatus,
    WeatherCondition? weatherCondition,
    String? statusReason,
    double? safeRadiusKm,
    String? referenceSource,
  }) {
    return Mountain(
      id: id,
      name: name,
      region: region,
      elevationMdpl: elevationMdpl,
      volcanicStatus: volcanicStatus ?? this.volcanicStatus,
      weatherCondition: weatherCondition ?? this.weatherCondition,
      statusReason: statusReason ?? this.statusReason,
      safeRadiusKm: safeRadiusKm ?? this.safeRadiusKm,
      referenceSource: referenceSource ?? this.referenceSource,
      stickerId: stickerId,
      stickerEmoji: stickerEmoji,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'region': region,
        'elevation_mdpl': elevationMdpl,
        'volcanic_status': volcanicStatus.dbValue,
        'weather_condition': weatherCondition.name,
        'status_reason': statusReason,
        'safe_radius_km': safeRadiusKm,
        'reference_source': referenceSource,
        'sticker_id': stickerId,
        'sticker_emoji': stickerEmoji,
      };

  factory Mountain.fromMap(Map<String, dynamic> map) => Mountain(
        id: map['id'] as String,
        name: map['name'] as String,
        region: map['region'] as String,
        elevationMdpl: map['elevation_mdpl'] as int,
        volcanicStatus: VolcanicStatusX.fromDb(map['volcanic_status'] as String),
        weatherCondition:
            WeatherConditionX.fromDb(map['weather_condition'] as String),
        statusReason: map['status_reason'] as String,
        safeRadiusKm: (map['safe_radius_km'] as num).toDouble(),
        referenceSource: map['reference_source'] as String,
        stickerId: map['sticker_id'] as String,
        stickerEmoji: map['sticker_emoji'] as String,
      );
}

/// Entitas 3: CHECKPOINTS
class Checkpoint {
  final String id;
  final String mountainId;
  final int sequenceOrder;
  final String name;
  final double latitude;
  final double longitude;
  final int elevationMdpl;
  final double radiusMeters;

  const Checkpoint({
    required this.id,
    required this.mountainId,
    required this.sequenceOrder,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.elevationMdpl,
    this.radiusMeters = 50.0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'mountain_id': mountainId,
        'sequence_order': sequenceOrder,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'elevation_mdpl': elevationMdpl,
        'radius_meters': radiusMeters,
      };

  factory Checkpoint.fromMap(Map<String, dynamic> map) => Checkpoint(
        id: map['id'] as String,
        mountainId: map['mountain_id'] as String,
        sequenceOrder: map['sequence_order'] as int,
        name: map['name'] as String,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        elevationMdpl: map['elevation_mdpl'] as int,
        radiusMeters: (map['radius_meters'] as num).toDouble(),
      );
}

/// Entitas 4: TRANSIT_ROUTES
class TransitRoute {
  final String id;
  final String mountainId;
  final String originCity;
  final String basecampName;
  final List<String> steps;
  final String estimatedDuration;
  final String estimatedCost;

  const TransitRoute({
    required this.id,
    required this.mountainId,
    required this.originCity,
    required this.basecampName,
    required this.steps,
    required this.estimatedDuration,
    required this.estimatedCost,
  });
}

/// Titik GPS luring yang tersimpan secara transaksional di SQLite
class GpsPoint {
  final String id;
  final String activityId;
  final double latitude;
  final double longitude;
  final double elevationMdpl;
  final DateTime recordedAt;
  final bool isSynced;
  final bool isMocked;

  GpsPoint copyWith({
    String? id,
    String? activityId,
    double? latitude,
    double? longitude,
    double? elevationMdpl,
    DateTime? recordedAt,
    bool? isSynced,
    bool? isMocked,
  }) {
    return GpsPoint(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      elevationMdpl: elevationMdpl ?? this.elevationMdpl,
      recordedAt: recordedAt ?? this.recordedAt,
      isSynced: isSynced ?? this.isSynced,
      isMocked: isMocked ?? this.isMocked,
    );
  }

  const GpsPoint({
    required this.id,
    required this.activityId,
    required this.latitude,
    required this.longitude,
    required this.elevationMdpl,
    required this.recordedAt,
    this.isSynced = false,
    this.isMocked = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'activity_id': activityId,
        'latitude': latitude,
        'longitude': longitude,
        'elevation_mdpl': elevationMdpl,
        'recorded_at': recordedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
        'is_mocked': isMocked ? 1 : 0,
      };

  factory GpsPoint.fromMap(Map<String, dynamic> map) => GpsPoint(
        id: map['id'] as String,
        activityId: map['activity_id'] as String,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        elevationMdpl: (map['elevation_mdpl'] as num).toDouble(),
        recordedAt: DateTime.parse(map['recorded_at'] as String),
        isSynced: (map['is_synced'] as int) == 1,
        isMocked: (map['is_mocked'] as int?) == 1,
      );
}

/// Entitas 5: HIKE_ACTIVITIES
class HikeActivity {
  final String id;
  final String userId;
  final String mountainId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final ValidationStatus validationStatus;
  final String validationMessage;
  final int pointsEarned;
  final List<String> checkedInCheckpointIds;

  const HikeActivity({
    required this.id,
    required this.userId,
    required this.mountainId,
    required this.startedAt,
    this.endedAt,
    this.validationStatus = ValidationStatus.pending,
    this.validationMessage = '',
    this.pointsEarned = 0,
    this.checkedInCheckpointIds = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'mountain_id': mountainId,
        'started_at': startedAt.toIso8601String(),
        'ended_at': endedAt?.toIso8601String(),
        'validation_status': validationStatus.name,
        'validation_message': validationMessage,
        'points_earned': pointsEarned,
        'checked_in_ids': checkedInCheckpointIds.join(','),
      };

  factory HikeActivity.fromMap(Map<String, dynamic> map) {
    final rawIds = (map['checked_in_ids'] as String? ?? '').trim();
    return HikeActivity(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      mountainId: map['mountain_id'] as String,
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: map['ended_at'] != null
          ? DateTime.parse(map['ended_at'] as String)
          : null,
      validationStatus: ValidationStatus.values.firstWhere(
        (e) => e.name == map['validation_status'],
        orElse: () => ValidationStatus.pending,
      ),
      validationMessage: map['validation_message'] as String? ?? '',
      pointsEarned: map['points_earned'] as int? ?? 0,
      checkedInCheckpointIds:
          rawIds.isEmpty ? [] : rawIds.split(',').where((e) => e.isNotEmpty).toList(),
    );
  }
}

/// Entitas 6 & 7: STICKERS & USER_PASSPORT_STICKERS
class UserPassportSticker {
  final String id;
  final String userId;
  final String mountainId;
  final String mountainName;
  final String stickerEmoji;
  final double posX;
  final double posY;
  final double rotationDeg;
  final DateTime unlockedAt;

  const UserPassportSticker({
    required this.id,
    required this.userId,
    required this.mountainId,
    required this.mountainName,
    required this.stickerEmoji,
    required this.posX,
    required this.posY,
    required this.rotationDeg,
    required this.unlockedAt,
  });

  UserPassportSticker copyWith({
    double? posX,
    double? posY,
    double? rotationDeg,
  }) {
    return UserPassportSticker(
      id: id,
      userId: userId,
      mountainId: mountainId,
      mountainName: mountainName,
      stickerEmoji: stickerEmoji,
      posX: posX ?? this.posX,
      posY: posY ?? this.posY,
      rotationDeg: rotationDeg ?? this.rotationDeg,
      unlockedAt: unlockedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'mountain_id': mountainId,
        'mountain_name': mountainName,
        'sticker_emoji': stickerEmoji,
        'pos_x': posX,
        'pos_y': posY,
        'rotation_deg': rotationDeg,
        'unlocked_at': unlockedAt.toIso8601String(),
      };

  factory UserPassportSticker.fromMap(Map<String, dynamic> map) =>
      UserPassportSticker(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        mountainId: map['mountain_id'] as String,
        mountainName: map['mountain_name'] as String,
        stickerEmoji: map['sticker_emoji'] as String,
        posX: (map['pos_x'] as num).toDouble(),
        posY: (map['pos_y'] as num).toDouble(),
        rotationDeg: (map['rotation_deg'] as num).toDouble(),
        unlockedAt: DateTime.parse(map['unlocked_at'] as String),
      );
}

/// Entitas 8: SAFETY_AUDIT_LOGS (append-only, tidak dapat dihapus)
class SafetyAuditLog {
  final String id;
  final String mountainId;
  final String mountainName;
  final String adminId;
  final String adminName;
  final VolcanicStatus previousStatus;
  final VolcanicStatus newStatus;
  final String referenceSource;
  final DateTime changedAt;

  const SafetyAuditLog({
    required this.id,
    required this.mountainId,
    required this.mountainName,
    required this.adminId,
    required this.adminName,
    required this.previousStatus,
    required this.newStatus,
    required this.referenceSource,
    required this.changedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'mountain_id': mountainId,
        'mountain_name': mountainName,
        'admin_id': adminId,
        'admin_name': adminName,
        'previous_status': previousStatus.dbValue,
        'new_status': newStatus.dbValue,
        'reference_source': referenceSource,
        'changed_at': changedAt.toIso8601String(),
      };

  factory SafetyAuditLog.fromMap(Map<String, dynamic> map) => SafetyAuditLog(
        id: map['id'] as String,
        mountainId: map['mountain_id'] as String,
        mountainName: map['mountain_name'] as String,
        adminId: map['admin_id'] as String,
        adminName: map['admin_name'] as String,
        previousStatus: VolcanicStatusX.fromDb(map['previous_status'] as String),
        newStatus: VolcanicStatusX.fromDb(map['new_status'] as String),
        referenceSource: map['reference_source'] as String,
        changedAt: DateTime.parse(map['changed_at'] as String),
      );
}

class ChecklistItem {
  final String id;
  final String label;
  final bool isMandatory;
  bool isChecked;

  ChecklistItem({
    required this.id,
    required this.label,
    required this.isMandatory,
    this.isChecked = false,
  });
}

class FirstAidGuide {
  final String title;
  final String symptoms;
  final List<String> steps;

  const FirstAidGuide({
    required this.title,
    required this.symptoms,
    required this.steps,
  });
}
