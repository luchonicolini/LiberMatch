import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => const DeviceLocationService(),
);

sealed class DeviceLocationResult {
  const DeviceLocationResult();
}

final class DeviceLocationSuccess extends DeviceLocationResult {
  const DeviceLocationSuccess({
    required this.city,
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
  });

  final String city;
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
}

final class DeviceLocationServiceDisabled extends DeviceLocationResult {
  const DeviceLocationServiceDisabled();
}

final class DeviceLocationPermissionDenied extends DeviceLocationResult {
  const DeviceLocationPermissionDenied({required this.isPermanent});

  final bool isPermanent;
}

final class DeviceLocationFailure extends DeviceLocationResult {
  const DeviceLocationFailure(this.message);

  final String message;
}

/// Resolves the user's real device location and general city/neighborhood.
class DeviceLocationService {
  const DeviceLocationService();

  Future<DeviceLocationResult> detectLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const DeviceLocationServiceDisabled();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const DeviceLocationPermissionDenied(isPermanent: false);
    }

    if (permission == LocationPermission.deniedForever) {
      return const DeviceLocationPermissionDenied(isPermanent: true);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final city = await _resolveCityName(
        position.latitude,
        position.longitude,
      );

      return DeviceLocationSuccess(
        city: city,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
      );
    } catch (_) {
      return const DeviceLocationFailure(
        'No pudimos obtener tu ubicación actual. Intentá de nuevo.',
      );
    }
  }

  Future<String> _resolveCityName(double latitude, double longitude) async {
    try {
      final placemarks = await geocoding.Geocoding().placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final candidates = [place.locality, place.administrativeArea];
        for (final raw in candidates) {
          final value = (raw ?? '').trim();
          if (value.isNotEmpty && !_looksLikePostalCode(value)) {
            return value;
          }
        }
      }
    } catch (_) {
      // Fallback to generic label if reverse geocoding is unavailable.
    }
    return 'Ubicación verificada';
  }

  bool _looksLikePostalCode(String value) {
    return RegExp(r'\d').hasMatch(value);
  }
}
