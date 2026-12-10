enum UserRole {
  guest,
  pendaki,
  admin,
}

enum VolcanicStatus {
  aman,           // PVMBG Level I (Normal)
  waspada,        // PVMBG Level II (Waspada)
  siagaBlacklist, // PVMBG Level III (Siaga) & Level IV (Awas)
}

enum WeatherCondition {
  cerah,
  berawan,
  hujanRingan,
  hujanLebat, // Diasumsikan cuaca ekstrem pada MVP
  hujanPetir, // Diasumsikan cuaca ekstrem pada MVP
}

enum HikeDuration {
  tektok,
  camping,
}

enum ValidationStatus {
  pending,
  verified,
  rejected,
}

extension VolcanicStatusX on VolcanicStatus {
  String get label {
    switch (this) {
      case VolcanicStatus.aman:
        return 'Aman (Level I)';
      case VolcanicStatus.waspada:
        return 'Waspada (Level II)';
      case VolcanicStatus.siagaBlacklist:
        return 'Siaga - Blacklist (Level III/IV)';
    }
  }

  String get dbValue => name;

  static VolcanicStatus fromDb(String value) {
    return VolcanicStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => VolcanicStatus.aman,
    );
  }
}

extension WeatherConditionX on WeatherCondition {
  String get label {
    switch (this) {
      case WeatherCondition.cerah:
        return 'Cerah';
      case WeatherCondition.berawan:
        return 'Berawan';
      case WeatherCondition.hujanRingan:
        return 'Hujan Ringan';
      case WeatherCondition.hujanLebat:
        return 'Hujan Lebat (Ekstrem)';
      case WeatherCondition.hujanPetir:
        return 'Hujan Petir (Ekstrem)';
    }
  }

  bool get isExtreme =>
      this == WeatherCondition.hujanLebat ||
      this == WeatherCondition.hujanPetir;

  static WeatherCondition fromDb(String value) {
    return WeatherCondition.values.firstWhere(
      (e) => e.name == value,
      orElse: () => WeatherCondition.cerah,
    );
  }
}

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.guest:
        return 'Guest';
      case UserRole.pendaki:
        return 'Pendaki';
      case UserRole.admin:
        return 'Admin';
    }
  }
}

extension HikeDurationX on HikeDuration {
  String get label {
    switch (this) {
      case HikeDuration.tektok:
        return 'Tektok (1 Hari)';
      case HikeDuration.camping:
        return 'Camping';
    }
  }
}