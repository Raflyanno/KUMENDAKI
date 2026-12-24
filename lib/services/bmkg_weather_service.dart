import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/enums.dart';

class BmkgWeatherSnapshot {
  final String mountainId;
  final WeatherCondition condition;
  final String description;
  final double? temperatureC;
  final int? humidityPercent;
  final String sourceLabel;

  const BmkgWeatherSnapshot({
    required this.mountainId,
    required this.condition,
    required this.description,
    this.temperatureC,
    this.humidityPercent,
    required this.sourceLabel,
  });
}

/// Klien API Publik BMKG Open Data untuk prakiraan cuaca tingkat kelurahan/desa (adm4)
/// di sekitar basecamp 6 gunung Jawa Tengah & DIY.
class BmkgWeatherService {
  final http.Client _client;

  BmkgWeatherService({http.Client? client}) : _client = client ?? http.Client();

  /// Kode wilayah adm4 (Desa/Kelurahan basecamp) pada API publik BMKG.
  static const Map<String, String> mountainAdm4Codes = {
    'mtn_prau': '33.07.12.2007', // Patakbanteng, Kejajar, Wonosobo
    'mtn_sindoro': '33.23.13.2001', // Kledung, Temanggung
    'mtn_sumbing': '33.08.16.2001', // Kaliangkrik, Magelang
    'mtn_merbabu': '33.09.01.2001', // Selo, Boyolali
    'mtn_slamet': '33.03.11.2001', // Karangreja / Bambangan, Purbalingga
    'mtn_merapi': '34.04.16.2001', // Pakem / Kaliurang, Sleman
  };

  Future<BmkgWeatherSnapshot?> fetchForMountain(String mountainId) async {
    final adm4 = mountainAdm4Codes[mountainId];
    if (adm4 == null) return null;

    final uri = Uri.parse(
      'https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=$adm4',
    );

    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return null;
      return parseForecastResponse(
        mountainId: mountainId,
        body: response.body,
      );
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, BmkgWeatherSnapshot>> fetchAllCluster() async {
    final entries = await Future.wait(
      mountainAdm4Codes.keys.map((id) async {
        final snap = await fetchForMountain(id);
        return MapEntry(id, snap);
      }),
    );

    final result = <String, BmkgWeatherSnapshot>{};
    for (final entry in entries) {
      if (entry.value != null) {
        result[entry.key] = entry.value!;
      }
    }
    return result;
  }

  static BmkgWeatherSnapshot? parseForecastResponse({
    required String mountainId,
    required String body,
  }) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return null;
    final dataList = decoded['data'];
    if (dataList is! List || dataList.isEmpty) return null;

    final firstLocation = dataList.first;
    if (firstLocation is! Map<String, dynamic>) return null;

    final lokasi = firstLocation['lokasi'] as Map<String, dynamic>?;
    final desa = lokasi?['desa'] as String?;
    final kec = lokasi?['kecamatan'] as String?;

    final cuacaGroups = firstLocation['cuaca'];
    if (cuacaGroups is! List || cuacaGroups.isEmpty) return null;
    final firstDay = cuacaGroups.first;
    if (firstDay is! List || firstDay.isEmpty) return null;
    final slot = firstDay.first;
    if (slot is! Map<String, dynamic>) return null;

    final weatherCode = (slot['weather'] as num?)?.toInt();
    final desc = (slot['weather_desc'] as String?) ?? 'Berawan';
    final temp = (slot['t'] as num?)?.toDouble();
    final humidity = (slot['hu'] as num?)?.toInt();

    final areaLabel = [desa, kec].whereType<String>().join(', ');
    return BmkgWeatherSnapshot(
      mountainId: mountainId,
      condition: mapWeatherCondition(weatherCode: weatherCode, desc: desc),
      description: desc,
      temperatureC: temp,
      humidityPercent: humidity,
      sourceLabel: areaLabel.isEmpty
          ? 'BMKG Open Data (Live)'
          : 'BMKG Open Data • $areaLabel',
    );
  }

  static WeatherCondition mapWeatherCondition({
    int? weatherCode,
    required String desc,
  }) {
    final lower = desc.toLowerCase();
    if (lower.contains('petir') ||
        lower.contains('badai') ||
        (weatherCode != null && weatherCode >= 95)) {
      return WeatherCondition.hujanPetir;
    }
    if (lower.contains('lebat') || weatherCode == 63) {
      return WeatherCondition.hujanLebat;
    }
    if (lower.contains('hujan') ||
        (weatherCode != null && weatherCode >= 60 && weatherCode < 63)) {
      return WeatherCondition.hujanRingan;
    }
    if (lower.contains('cerah') && !lower.contains('berawan')) {
      return WeatherCondition.cerah;
    }
    if (weatherCode != null && weatherCode <= 1) {
      return WeatherCondition.cerah;
    }
    return WeatherCondition.berawan;
  }
}
