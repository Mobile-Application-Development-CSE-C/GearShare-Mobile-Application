import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../models/tool_model.dart';

/// Experiment 6: Native GPS Location Service powered by `geolocator` & `geocoding`.
/// Handles permission checks, disabled GPS, reverse geocoding, and distance
/// sorting for Nearby Tools.

enum LocationStatus {
  idle,
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

class LocationResult {
  final LocationStatus status;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final String address;
  final String message;
  final bool isFallbackDemo;

  const LocationResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.address = '',
    this.message = '',
    this.isFallbackDemo = false,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
}

class NearbyToolItem {
  final ToolModel tool;
  final double distanceKm;

  const NearbyToolItem({
    required this.tool,
    required this.distanceKm,
  });
}

class LocationService {
  LocationService._();

  /// Fallback center used only when user explicitly opts to preview nearby
  /// tools on a device/emulator/browser without GPS permission.
  static const double demoPollachiLat = 10.6609;
  static const double demoPollachiLng = 77.0048;

  static LocationResult demoFallbackLocation() => const LocationResult(
        status: LocationStatus.success,
        latitude: demoPollachiLat,
        longitude: demoPollachiLng,
        accuracyMeters: 25.0,
        address: 'Pollachi Town Center, Tamil Nadu (Demo GPS)',
        message: 'Using demo Pollachi coordinates.',
        isFallbackDemo: true,
      );

  /// Checks GPS service, requests runtime permission, fetches current position,
  /// and resolves a human-readable address when supported.
  static Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message:
              'Location services (GPS) are disabled. Please enable GPS in device settings.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            status: LocationStatus.permissionDenied,
            message:
                'Location permission was denied. Allow permission to find nearby tools.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.permissionDeniedForever,
          message:
              'Location permission is permanently denied. Enable it from App Settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final address = await resolveAddress(
        position.latitude,
        position.longitude,
      );

      return LocationResult(
        status: LocationStatus.success,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
        address: address,
        message: 'GPS location fetched successfully.',
      );
    } catch (e) {
      debugPrint('LocationService error: $e');
      return LocationResult(
        status: LocationStatus.error,
        message: 'Unable to fetch GPS location: $e',
      );
    }
  }

  /// Converts latitude & longitude into a readable address using `geocoding`.
  static Future<String> resolveAddress(double lat, double lng) async {
    final fallback =
        'Lat ${lat.toStringAsFixed(4)}, Lng ${lng.toStringAsFixed(4)}';
    if (kIsWeb) return fallback;

    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return fallback;
      final place = placemarks.first;
      final parts = [
        place.subLocality,
        place.locality,
        place.administrativeArea,
      ].where((s) => s != null && s.trim().isNotEmpty).cast<String>().toList();

      return parts.isEmpty ? fallback : parts.join(', ');
    } catch (_) {
      return fallback;
    }
  }

  /// Opens device GPS/location settings.
  static Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  /// Opens application permission settings.
  static Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  /// Calculates distance between two coordinates in kilometers.
  static double distanceInKm({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    try {
      final meters = Geolocator.distanceBetween(
        startLat,
        startLng,
        endLat,
        endLng,
      );
      return meters / 1000.0;
    } catch (_) {
      return _haversineKm(startLat, startLng, endLat, endLng);
    }
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * (math.pi / 180.0);

  /// Finds available tools, computes distance from user GPS coordinates,
  /// optionally filters by [maxRadiusKm], and sorts nearest first.
  static List<NearbyToolItem> findNearbyTools({
    required List<ToolModel> tools,
    required double userLat,
    required double userLng,
    double? maxRadiusKm,
    bool onlyAvailable = true,
  }) {
    final result = <NearbyToolItem>[];
    for (final tool in tools) {
      if (onlyAvailable && !tool.isAvailable) continue;
      final coords = (tool.latitude != null && tool.longitude != null)
          ? [tool.latitude!, tool.longitude!]
          : ToolModel.defaultCoordinatesForLocation(tool.location);

      final km = distanceInKm(
        startLat: userLat,
        startLng: userLng,
        endLat: coords[0],
        endLng: coords[1],
      );

      if (maxRadiusKm == null || km <= maxRadiusKm) {
        result.add(
          NearbyToolItem(
            tool: tool.copyWith(
              distanceKm: double.parse(km.toStringAsFixed(1)),
              latitude: coords[0],
              longitude: coords[1],
            ),
            distanceKm: km,
          ),
        );
      }
    }

    result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return result;
  }
}
