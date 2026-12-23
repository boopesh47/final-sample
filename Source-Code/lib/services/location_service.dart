import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'location_service_stub.dart'
    if (dart.library.html) 'location_service_web.dart';

/// GPS coordinates returned by the device or browser.
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    this.accuracy,
  });

  final double latitude;
  final double longitude;
  final double? accuracy;

  factory LocationFix.fromMap(Map<String, dynamic> map) {
    return LocationFix(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      accuracy: (map['accuracy'] as num?)?.toDouble(),
    );
  }
}

/// GPS lookup wrapper with a manual-entry fallback in the form UI.
class LocationService {
  const LocationService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('access_map/location');

  final MethodChannel _channel;

  /// Returns null when permission is denied or no fix is available.
  Future<LocationFix?> getCurrentPosition({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final browserFix = await browserGeolocationFix();
      if (browserFix != null) return LocationFix.fromMap(browserFix);
      if (kIsWeb) return null;

      final result = await _channel
          .invokeMapMethod<String, dynamic>('getCurrentPosition')
          .timeout(timeout);
      if (result == null) return null;
      return LocationFix.fromMap(result);
    } catch (_) {
      return null;
    }
  }
}
