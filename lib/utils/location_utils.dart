class LocationPoint {
  const LocationPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocationUtils {
  const LocationUtils._();

  static LocationPoint? coordinateFromJson(Map<String, dynamic> json) {
    final latitude = _firstDouble([
      json['latitude'],
      json['lat'],
      json['map_latitude'],
      json['location_latitude'],
      json['geo_latitude'],
      _nestedValue(json, 'location', const ['latitude', 'lat']),
      _nestedValue(json, 'coordinates', const ['latitude', 'lat']),
      _nestedValue(json, 'coordinate', const ['latitude', 'lat']),
    ]);

    final longitude = _firstDouble([
      json['longitude'],
      json['lng'],
      json['long'],
      json['lon'],
      json['map_longitude'],
      json['location_longitude'],
      json['geo_longitude'],
      _nestedValue(json, 'location', const ['longitude', 'lng', 'long', 'lon']),
      _nestedValue(json, 'coordinates', const [
        'longitude',
        'lng',
        'long',
        'lon',
      ]),
      _nestedValue(json, 'coordinate', const [
        'longitude',
        'lng',
        'long',
        'lon',
      ]),
    ]);

    if (!hasValidCoordinate(latitude, longitude)) return null;

    return LocationPoint(latitude: latitude!, longitude: longitude!);
  }

  static bool hasValidCoordinate(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;
    if (latitude < -90 || latitude > 90) return false;
    if (longitude < -180 || longitude > 180) return false;

    // 0,0 is commonly used as an empty coordinate and renders as open ocean.
    return latitude.abs() > 0.000001 || longitude.abs() > 0.000001;
  }

  static LocationPoint? cityCenter(String value) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) return null;

    for (final entry in _cityCenters.entries) {
      if (normalized == entry.key || normalized.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;
  }

  static dynamic _nestedValue(
    Map<String, dynamic> json,
    String key,
    List<String> nestedKeys,
  ) {
    final nested = json[key];
    if (nested is! Map) return null;

    for (final nestedKey in nestedKeys) {
      final value = nested[nestedKey];
      if (value != null) return value;
    }

    return null;
  }

  static double? _firstDouble(List<dynamic> values) {
    for (final value in values) {
      final parsed = _parseDouble(value);
      if (parsed != null) return parsed;
    }

    return null;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();

    final normalized = value.toString().trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;

    return double.tryParse(normalized);
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static const Map<String, LocationPoint> _cityCenters = {
    'jakarta': LocationPoint(latitude: -6.200000, longitude: 106.816666),
    'bandung': LocationPoint(latitude: -6.917464, longitude: 107.619123),
    'yogyakarta': LocationPoint(latitude: -7.795580, longitude: 110.369490),
    'jogja': LocationPoint(latitude: -7.795580, longitude: 110.369490),
    'surabaya': LocationPoint(latitude: -7.257472, longitude: 112.752090),
    'semarang': LocationPoint(latitude: -6.966667, longitude: 110.416664),
    'malang': LocationPoint(latitude: -7.966620, longitude: 112.632629),
    'bali': LocationPoint(latitude: -8.409518, longitude: 115.188919),
    'denpasar': LocationPoint(latitude: -8.670458, longitude: 115.212631),
    'kuta': LocationPoint(latitude: -8.723796, longitude: 115.175228),
    'ubud': LocationPoint(latitude: -8.506854, longitude: 115.262478),
    'bogor': LocationPoint(latitude: -6.597147, longitude: 106.806039),
    'tangerang': LocationPoint(latitude: -6.178306, longitude: 106.631889),
    'bekasi': LocationPoint(latitude: -6.238270, longitude: 106.975571),
    'depok': LocationPoint(latitude: -6.402484, longitude: 106.794243),
    'medan': LocationPoint(latitude: 3.595196, longitude: 98.672226),
    'makassar': LocationPoint(latitude: -5.147665, longitude: 119.432732),
    'palembang': LocationPoint(latitude: -2.976074, longitude: 104.775429),
    'batam': LocationPoint(latitude: 1.045626, longitude: 104.030457),
    'lombok': LocationPoint(latitude: -8.650000, longitude: 116.324944),
    'mataram': LocationPoint(latitude: -8.583333, longitude: 116.116669),
    'solo': LocationPoint(latitude: -7.575489, longitude: 110.824326),
    'surakarta': LocationPoint(latitude: -7.575489, longitude: 110.824326),
  };
}
