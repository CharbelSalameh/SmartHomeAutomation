import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class AddressService {
  // -----------------------------
  // PUBLIC API
  // -----------------------------
  Future<Address> getCurrentLocationAddress() async {
    // 1. Determine device position with permissions
    final position = await _determinePosition();

    // 2. Try Web → Nominatim first
    if (kIsWeb) {
      try {
        return await _getAddressFromNominatim(
          position.latitude,
          position.longitude,
        );
      } catch (e) {
        debugPrint("Nominatim failed on Web: $e");
        rethrow; // On web we rely 100% on Nominatim
      }
    }

    // 3. Mobile → Placemark first, fallback to Nominatim if needed
    try {
      return await _getAddressFromPlacemark(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      debugPrint("Placemark failed on mobile: $e");
      return await _getAddressFromNominatim(
        position.latitude,
        position.longitude,
      );
    }
  }

  // -----------------------------
  // LOCATION PERMISSIONS + POSITION
  // -----------------------------
  Future<Position> _determinePosition() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Location permissions are denied");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        "Location permissions are permanently denied. Cannot request permissions.",
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  // -----------------------------
  // WEB: NOMINATIM REVERSE GEOCODING
  // -----------------------------
  Future<Address> _getAddressFromNominatim(double lat, double lon) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
      '?format=json&lat=$lat&lon=$lon&zoom=18&addressdetails=1',
    );

    final response = await http.get(
      url,
      headers: {'User-Agent': 'SmartHomeAutomationApp/1.0'},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to fetch address from Nominatim");
    }

    final data = json.decode(response.body);
    final address = data['address'];

    if (address == null) {
      throw Exception("OpenStreetMap did not return address details");
    }

    return Address(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nickname: "Current Location",
      street: address['road'] ??
          address['pedestrian'] ??
          address['house_number'] ??
          address['suburb'] ??
          "",
      city: address['city'] ??
          address['town'] ??
          address['village'] ??
          address['neighbourhood'] ??
          "",
      state: address['state'] ?? "",
      country: address['country'] ?? "",
      zipCode: address['postcode'] ?? "",
    );
  }

  // -----------------------------
  // MOBILE: PLACEMARK REVERSE GEOCODING
  // -----------------------------
  Future<Address> _getAddressFromPlacemark(double lat, double lon) async {
    final placemarks = await placemarkFromCoordinates(lat, lon);

    if (placemarks.isEmpty) {
      throw Exception("Placemark returned no results");
    }

    final place = placemarks.first;

    // City selection logic:
    // Prefer subLocality → district → locality fallback
    String city = place.locality ?? "";
    if (place.subLocality != null &&
        place.subLocality!.isNotEmpty &&
        place.subLocality != city) {
      city = place.subLocality!;
    }

    return Address(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nickname: "Current Location",
      street: place.street ?? "",
      city: city,
      state: place.administrativeArea ?? "",
      country: place.country ?? "",
      zipCode: place.postalCode ?? "",
    );
  }
}
