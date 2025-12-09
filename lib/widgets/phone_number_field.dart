// widgets/phone_number_field.dart (enhanced)
import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// A specialized input field for phone numbers with country code dropdown.
///
/// Combines a dropdown for country codes (e.g., +1, +44) with a validated
/// numeric text field.
class PhoneNumberField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onCountryCodeChanged;
  final String? initialCountryCode;
  final bool readOnly;

  /// A specialized input field for phone numbers with country code dropdown.
  ///
  /// [controller]: Controller for the number part.
  /// [onCountryCodeChanged]: Callback when country code changes.
  const PhoneNumberField({
    super.key,
    required this.controller,
    required this.onCountryCodeChanged,
    this.initialCountryCode,
    this.readOnly = false,
  });

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  String _selectedCountryCode = '+1';

  @override
  void initState() {
    super.initState();
    if (widget.initialCountryCode != null) {
      _selectedCountryCode = widget.initialCountryCode!;
    }
  }

  @override
  void didUpdateWidget(PhoneNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCountryCode != oldWidget.initialCountryCode &&
        widget.initialCountryCode != null) {
      setState(() {
        _selectedCountryCode = widget.initialCountryCode!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Country Code Dropdown
        Container(
          width: 120,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCountryCode,
              isExpanded: true,
              items: AppConstants.countryCodes.entries.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${entry.key} ${entry.value}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                );
              }).toList(),
              onChanged: widget.readOnly
                  ? null
                  : (value) {
                      setState(() {
                        _selectedCountryCode = value!;
                        widget.onCountryCodeChanged(value);
                      });
                    },
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Phone Number Field
        Expanded(
          child: TextFormField(
            controller: widget.controller,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: 'Enter your phone number',
            ),
            keyboardType: TextInputType.phone,
            readOnly: widget.readOnly,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter phone number';
              }
              final phoneRegex = RegExp(r'^[0-9]{7,15}$');
              if (!phoneRegex.hasMatch(value)) {
                return 'Please enter a valid phone number';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
