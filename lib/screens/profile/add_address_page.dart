import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../utils/validators.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _apartmentController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();

  bool _isLoading = false;
  bool _isLocationLoading = false;

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocationLoading = true);

    try {
      // 1. Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Location permissions are permanently denied, we cannot request permissions.');
      }

      // 2. Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 3. Get address from coordinates
      // On Web, use OpenStreetMap (Nominatim) as fallback if Google API fails or is not configured
      if (kIsWeb) {
        try {
          await _getAddressFromNominatim(position.latitude, position.longitude);
          return; // Exit if successful
        } catch (e) {
          debugPrint('Nominatim failed: $e');
          // Fallback to geocoding package if Nominatim fails
        }
      }

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        // Prioritize subLocality (e.g. district/town) over locality (city) if available and distinct
        String city = place.locality ?? '';
        if (place.subLocality != null &&
            place.subLocality!.isNotEmpty &&
            place.subLocality != city) {
          city = place.subLocality!;
        }

        _fillAddressFields(
          street: place.street,
          city: city,
          state: place.administrativeArea,
          country: place.country,
          zipCode: place.postalCode,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLocationLoading = false);
      }
    }
  }

  Future<void> _getAddressFromNominatim(double lat, double lon) async {
    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=18&addressdetails=1');

    final response = await http.get(
      url,
      headers: {'User-Agent': 'SmartHomeAutomationApp/1.0'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      debugPrint('Nominatim response: $data');
      final address = data['address'];

      if (address != null) {
        _fillAddressFields(
          street: address['road'] ??
              address['pedestrian'] ??
              address['house_number'],
          city: address['town'] ??
              address['village'] ??
              address['city'] ??
              address['suburb'] ??
              address['neighbourhood'],
          state: address['state'],
          country: address['country'],
          zipCode: address['postcode'],
        );
        return;
      }
    }
    throw Exception('Failed to fetch address from OpenStreetMap');
  }

  void _fillAddressFields({
    String? street,
    String? city,
    String? state,
    String? country,
    String? zipCode,
  }) {
    setState(() {
      _streetController.text = street ?? '';
      _cityController.text = city ?? '';
      _stateController.text = state ?? '';
      _countryController.text = country ?? '';
      _zipCodeController.text = zipCode ?? '';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Address filled from current location!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final newAddress = Address(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nickname: _nicknameController.text.trim(),
        street: _streetController.text.trim().isEmpty
            ? null
            : _streetController.text.trim(),
        apartment: _apartmentController.text.trim().isEmpty
            ? null
            : _apartmentController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        country: _countryController.text.trim(),
        zipCode: _zipCodeController.text.trim().isEmpty
            ? null
            : _zipCodeController.text.trim(),
      );

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.addAddress(newAddress);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding address: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Address'),
        actions: [
          if (!_isLoading)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveAddress,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Text(
                'Add a new address',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Fill in the details below to add a new address to your profile',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
              const SizedBox(height: 24),

              // Use Current Location Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isLocationLoading ? null : _getCurrentLocation,
                  icon: _isLocationLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  label: Text(_isLocationLoading
                      ? 'Detecting Location...'
                      : 'Use Current Location'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Colors.deepPurple),
                    foregroundColor: Colors.deepPurple,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Nickname (Required)
              TextFormField(
                controller: _nicknameController,
                decoration: const InputDecoration(
                  labelText: 'Nickname *',
                  hintText: 'e.g., Home, Office, Vacation House',
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) =>
                    Validators.requiredField(value, 'nickname'),
              ),
              const SizedBox(height: 16),

              // Street (Optional)
              TextFormField(
                controller: _streetController,
                decoration: const InputDecoration(
                  labelText: 'Street Address',
                  hintText: 'e.g., 123 Main Street',
                  prefixIcon: Icon(Icons.home),
                ),
              ),
              const SizedBox(height: 16),

              // Apartment (Optional)
              TextFormField(
                controller: _apartmentController,
                decoration: const InputDecoration(
                  labelText: 'Apartment/Unit',
                  hintText: 'e.g., Apt 4B',
                  prefixIcon: Icon(Icons.apartment),
                ),
              ),
              const SizedBox(height: 16),

              // City (Required)
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City *',
                  hintText: 'e.g., New York',
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) => Validators.requiredField(value, 'city'),
              ),
              const SizedBox(height: 16),

              // State (Required)
              TextFormField(
                controller: _stateController,
                decoration: const InputDecoration(
                  labelText: 'State/Province *',
                  hintText: 'e.g., NY',
                  prefixIcon: Icon(Icons.map),
                ),
                validator: (value) => Validators.requiredField(value, 'state'),
              ),
              const SizedBox(height: 16),

              // Country (Required)
              TextFormField(
                controller: _countryController,
                decoration: const InputDecoration(
                  labelText: 'Country *',
                  hintText: 'e.g., United States',
                  prefixIcon: Icon(Icons.public),
                ),
                validator: (value) =>
                    Validators.requiredField(value, 'country'),
              ),
              const SizedBox(height: 16),

              // Zip Code (Optional)
              TextFormField(
                controller: _zipCodeController,
                decoration: const InputDecoration(
                  labelText: 'Zip/Postal Code',
                  hintText: 'e.g., 10001',
                  prefixIcon: Icon(Icons.markunread_mailbox),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),

              // Save Button
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveAddress,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save Address',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _streetController.dispose();
    _apartmentController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }
}
