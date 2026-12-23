import 'dart:html' as html;

/// Chrome Web implementation using the browser Geolocation API.
Future<Map<String, double>?> browserGeolocationFix() async {
  try {
    final position = await html.window.navigator.geolocation.getCurrentPosition(
      enableHighAccuracy: true,
      timeout: const Duration(seconds: 8),
      maximumAge: const Duration(minutes: 1),
    );
    final coords = position.coords;
    final latitude = coords?.latitude;
    final longitude = coords?.longitude;
    if (coords == null || latitude == null || longitude == null) return null;
    return {
      'latitude': latitude.toDouble(),
      'longitude': longitude.toDouble(),
      'accuracy': (coords.accuracy ?? 0).toDouble(),
    };
  } catch (_) {
    return null;
  }
}
