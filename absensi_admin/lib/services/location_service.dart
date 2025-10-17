import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<bool> isMockLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return position.isMocked;
    } catch (e) {
      return true; // Assume mock location if there's an error
    }
  }
}