import 'package:geolocator/geolocator.dart';

class SecurityService {
  Future<bool> isMockLocationEnabled() async {
    try {
      // First, check for location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // If permission is still denied, we can't check for mock locations.
          // For security, we might treat this as a potential issue,
          // but for now, we'll assume it's not mocked.
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Can't request permissions.
        return false;
      }

      // If we have permission, get the position and check if it's mocked.
      final position = await Geolocator.getCurrentPosition();
      return position.isMocked;

    } catch (e) {
      // If there's an error getting the location, we can't determine if it's mocked.
      // Depending on the security policy, you might want to handle this differently.
      // For now, we'll assume it's not mocked to avoid blocking legitimate users.
      return false;
    }
  }
}