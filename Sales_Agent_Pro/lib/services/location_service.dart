import 'package:geolocator/geolocator.dart';
import '../config/app_config.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Future<bool> checkPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  Future<Position?> getCurrentPosition() async {
    final hasPermission = await checkPermissions();
    if (!hasPermission) return null;
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: AppConfig.locationTimeoutSeconds),
      );
    } catch (e) {
      return null;
    }
  }

  double calculateDistance(double startLat, double startLng, double endLat, double endLng) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  bool isWithinGeofence(Position position, double retailerLat, double retailerLng) {
    final distance = calculateDistance(
      position.latitude, position.longitude, retailerLat, retailerLng,
    );
    return distance <= AppConfig.geofenceRadiusMeters;
  }

  bool isInWarningZone(Position position, double retailerLat, double retailerLng) {
    final distance = calculateDistance(
      position.latitude, position.longitude, retailerLat, retailerLng,
    );
    return distance <= AppConfig.warningRadiusMeters && distance > AppConfig.geofenceRadiusMeters;
  }

  String getDistanceText(double distanceMeters) {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()}m away';
    } else {
      return '${(distanceMeters / 1000).toStringAsFixed(1)}km away';
    }
  }
}
