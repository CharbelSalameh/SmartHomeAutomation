import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:geolocator/geolocator.dart'; // Removed
// import 'package:geocoding/geocoding.dart'; // Removed
// import 'package:http/http.dart' as http; // Removed
// import 'dart:convert'; // Removed

import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../services/address_service.dart';
import '../../utils/validators.dart';

/// A page for adding new physical addresses to the user's profile.
///
/// Supports automatic location detection to pre-fill address fields.
/// Validates required fields before saving to Firestore.
class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final AddressService _addressService =
      AddressService(); // Instantiate service
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _apartmentController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();

  bool _isLoading = false;
  bool _isLocationLoading = false;

  /// Uses [AddressService] to fetch the current location and pre-fill the form.
  Future<void> _getCurrentLocation() async {
    setState(() => _isLocationLoading = true);

    try {
      final address = await _addressService.getCurrentLocationAddress();

      _fillAddressFields(
        street: address.street,
        city: address.city,
        state: address.state,
        country: address.country,
        zipCode: address.zipCode,
      );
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

  /// Helper method to populate text controllers with address data.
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

  /// Validates the form and adds the new address to the user's profile via [UserProvider].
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
