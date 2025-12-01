// widgets/phone_number_field.dart (enhanced)
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class PhoneNumberField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onCountryCodeChanged;
  final String? initialCountryCode;
  final bool readOnly;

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
    // Don't call onCountryCodeChanged here to avoid overwriting parent state if it's already set
    // or if we want to respect the initial value passed from parent.
    // But if we want to ensure parent knows the default, we might need it.
    // However, the issue is that parent passes a value, and we overwrite it with '+1' if we don't use initialCountryCode.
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
