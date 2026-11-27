import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles location permissions and geolocation
class LocationService {
  static final _locationServiceEnabledKey = 'location_service_enabled';
  static final _locationPermissionKey = 'has_location_permission';

  /// Initialize location permissions on first app launch
  static Future<void> initializeLocationPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    bool hasCheckedBefore = prefs.getBool(_locationServiceEnabledKey) ?? false;

    if (!hasCheckedBefore) {
      await _checkInitialPermissions();
      await prefs.setBool(_locationServiceEnabledKey, true);
    }
  }

  /// Check if location service is enabled and request permission
  static Future<void> _checkInitialPermissions() async {
    // First check if location service is enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return; // User will see dialog in UI
    }

    // Then check location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_locationPermissionKey, true);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_locationPermissionKey, false);
    }
  }

  /// Get current location if permission is granted
  static Future<Position?> getCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }


}
