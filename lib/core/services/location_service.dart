import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../constants/map_constants.dart';

/// Service for handling device location, permissions, and related operations.
class LocationService {
  /// Checks if location services are enabled on the device.
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Retrieves the current location permission status.
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Requests location permission from the user.
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Retrieves the current device location with error handling.
  Future<LatLng?> getCurrentLocation() async {
    try {
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      return null;
    }
  }

  /// Retrieves the current location or falls back to a default location.
  Future<LatLng> getCurrentLocationOrDefault() async {
    final location = await getCurrentLocation();
    return location ?? MapConstants.defaultLocation;
  }

  /// Opens the device's location settings.
  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  /// Opens the app's settings for permission management.
  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }

  /// Calculates the distance between two points in meters.
  double calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  /// Checks if a location is within the delivery radius from the default location.
  bool isWithinDeliveryRadius(LatLng location) {
    final distance = calculateDistance(location, MapConstants.defaultLocation);
    final distanceKm = distance / 1000;
    return distanceKm <= MapConstants.deliveryRadiusKm;
  }
}