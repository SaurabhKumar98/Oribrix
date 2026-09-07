import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';

class GeoCodingHelper {
  GeoCodingHelper._();

  static Future<LatLngModel?> getLatLng({
    required String address,
    required String landmark,
    required String city,
    required String state,
    required String pinCode,
  }) async {
    try {
      final fullAddress = "$address, $landmark, $city, $state, $pinCode, India";

      debugPrint("Searching Address:");
      debugPrint(fullAddress);

      final List<Location> locations = await locationFromAddress(fullAddress);

      if (locations.isEmpty) {
        debugPrint("No location found");
        return null;
      }

      final location = locations.first;

      return LatLngModel(
        latitude: location.latitude,
        longitude: location.longitude,
      );
    } catch (e) {
      debugPrint("GeoCoding Error : $e");
      return null;
    }
  }
}

class LatLngModel {
  final double latitude;
  final double longitude;

  const LatLngModel({required this.latitude, required this.longitude});
}
