import 'package:geolocator/geolocator.dart';

import 'snack_bar_util.dart';

Future<Position?> getCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  final LocationSettings locationSettings = const LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 100,
  );

  // Check if location services are enabled
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    showCustomSnackBar(message: 'Location services are disabled.');
    return null;
  }

  // Check for permission
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      showCustomSnackBar(message: 'Location permissions are denied');
      return null;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    showCustomSnackBar(
      message:
          'Location permissions are permanently denied, we cannot request permissions.',
    );
    return null;
  }

  // Get current position
  return await Geolocator.getCurrentPosition(
    locationSettings: locationSettings,
  );
}
