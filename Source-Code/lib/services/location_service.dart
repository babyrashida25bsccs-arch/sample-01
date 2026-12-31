import 'dart:math' as math;

enum LocationPermissionState { granted, denied, serviceDisabled }

class GeoPoint {
  const GeoPoint({
    required this.latitude,
    required this.longitude,
    this.label = '',
  });

  final double latitude;
  final double longitude;
  final String label;
}

class LocationResult {
  const LocationResult({
    required this.state,
    this.point,
    this.message,
  });

  final LocationPermissionState state;
  final GeoPoint? point;
  final String? message;
}

/// Calculates approximate great-circle distance in kilometers using the Haversine formula.
double haversineDistanceKm(GeoPoint a, GeoPoint b) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRadians(b.latitude - a.latitude);
  final dLon = _toRadians(b.longitude - a.longitude);
  final lat1 = _toRadians(a.latitude);
  final lat2 = _toRadians(b.latitude);

  final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1) * math.cos(lat2) * math.sin(dLon / 2) * math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
  return earthRadiusKm * c;
}

double _toRadians(double deg) => deg * (math.pi / 180.0);

class LocationService {
  static const String permissionRationale =
      'LostPawFinder uses your approximate location to show nearby missing and found pets and calculate distances. Exact addresses are never shared publicly.';

  /// Returns a manual or GPS location; handles denied/unavailable states gracefully.
  Future<LocationResult> getCurrentLocation({GeoPoint? manualFallback}) async {
    if (manualFallback != null) {
      return LocationResult(
        state: LocationPermissionState.granted,
        point: manualFallback,
      );
    }
    return const LocationResult(
      state: LocationPermissionState.serviceDisabled,
      message: 'Device GPS plugin is not connected yet. Select an area manually or wire geolocator.',
    );
  }

  String formatDistance(GeoPoint from, GeoPoint to) {
    final km = haversineDistanceKm(from, to);
    if (km < 1.0) {
      return '${(km * 1000).round()} m away';
    }
    return '${km.toStringAsFixed(1)} km away';
  }
}
