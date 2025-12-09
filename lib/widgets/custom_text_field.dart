// widgets/custom_text_field.dart
import 'package:flutter/material.dart';
import '../utils/validators.dart';

/// A highly customizable text field widget with built-in validation support.
///
/// Supports:
/// - Validation logic
/// - Custom styling
/// - Prefix/Suffix icons
/// - Password visibility toggle
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool enabled;
  final int maxLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final TextInputAction textInputAction;
  final bool autoFocus;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? initialValue;
  final bool showCounter;
  final TextCapitalization textCapitalization;
  final EdgeInsetsGeometry? contentPadding;
  final bool isRequired;

  /// A highly customizable text field widget with built-in validation support.
  ///
  /// [controller]: The controller for the text field.
  /// [labelText]: The label text displayed above the field.
  /// [hintText]: The hint text displayed inside the field.
  /// [validator]: Function that returns an error string or null if valid.
  /// [isRequired]: If true, adds a red asterisk to the label.
  const CustomTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
    this.autoFocus = false,
    this.readOnly = false,
    this.onTap,
    this.initialValue,
    this.showCounter = false,
    this.textCapitalization = TextCapitalization.none,
    this.contentPadding,
    this.isRequired = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
    if (widget.initialValue != null) {
      widget.controller.text = widget.initialValue!;
    }
  }

  String? _defaultValidator(String? value) {
    if (widget.isRequired && (value == null || value.trim().isEmpty)) {
      return '${widget.labelText} is required';
    }
    return null;
  }

  void _onChanged(String value) {
    if (widget.validator != null) {
      setState(() {
        _hasError = widget.validator!(value) != null;
      });
    }
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label with required indicator
        if (widget.labelText.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: RichText(
              text: TextSpan(
                text: widget.labelText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: _hasError
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                children: [
                  if (widget.isRequired)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        // Text Field
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText ? _obscureText : false,
          enabled: widget.enabled,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          textInputAction: widget.textInputAction,
          autofocus: widget.autoFocus,
          readOnly: widget.readOnly,
          textCapitalization: widget.textCapitalization,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: widget.prefixIcon,
            suffixIcon: _buildSuffixIcon(),
            counterText: widget.showCounter ? null : '',
            contentPadding: widget.contentPadding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _hasError
                    ? Theme.of(context).colorScheme.error
                    : Colors.grey.shade400,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _hasError
                    ? Theme.of(context).colorScheme.error
                    : Colors.grey.shade400,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _hasError
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.error,
                width: 2,
              ),
            ),
            filled: true,
            fillColor: widget.enabled
                ? (Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade900
                    : Colors.grey.shade50)
                : Colors.grey.shade200,
          ),
          validator: (value) {
            final error = widget.validator != null
                ? widget.validator!(value)
                : _defaultValidator(value);
            setState(() {
              _hasError = error != null;
            });
            return error;
          },
          onChanged: _onChanged,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
        ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    // If it's a password field, show toggle visibility icon
    if (widget.obscureText) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey.shade600,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }

    // If there's a custom suffix icon, use it
    if (widget.suffixIcon != null) {
      return widget.suffixIcon;
    }

    // If there's an error, show error icon
    if (_hasError) {
      return Icon(
        Icons.error_outline,
        color: Theme.of(context).colorScheme.error,
      );
    }

    return null;
  }
}

/// A collection of pre-configured text fields for common use cases.
class CustomTextFields {
  /// Creates an email input field with email keyboard and validation.
  static CustomTextField email({
    required TextEditingController controller,
    String label = 'Email',
    bool isRequired = true,
    Function(String)? onChanged,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: label,
      hintText: 'Enter your email address',
      keyboardType: TextInputType.emailAddress,
      prefixIcon: const Icon(Icons.email_outlined),
      validator: Validators.validateEmail,
      isRequired: isRequired,
      onChanged: onChanged,
    );
  }

  /// Creates a password input field with visibility toggle and strength validation.
  static CustomTextField password({
    required TextEditingController controller,
    String label = 'Password',
    bool isRequired = true,
    Function(String)? onChanged,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: label,
      hintText: 'Enter your password',
      obscureText: true,
      prefixIcon: const Icon(Icons.lock_outlined),
      validator: Validators.validatePassword,
      isRequired: isRequired,
      onChanged: onChanged,
    );
  }

  /// Creates a name input field with auto-capitalization.
  static CustomTextField name({
    required TextEditingController controller,
    String label = 'Name',
    bool isRequired = true,
    Function(String)? onChanged,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: label,
      hintText: 'Enter your full name',
      textCapitalization: TextCapitalization.words,
      prefixIcon: const Icon(Icons.person_outlined),
      validator: (value) => Validators.requiredField(value, 'name'),
      isRequired: isRequired,
      onChanged: onChanged,
    );
  }

  /// Creates a phone number input field with numeric keyboard.
  static CustomTextField phone({
    required TextEditingController controller,
    String label = 'Phone Number',
    bool isRequired = true,
    Function(String)? onChanged,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: label,
      hintText: 'Enter your phone number',
      keyboardType: TextInputType.phone,
      prefixIcon: const Icon(Icons.phone_outlined),
      validator: Validators.validatePhoneNumber,
      isRequired: isRequired,
      onChanged: onChanged,
    );
  }

  /// Creates a multi-line text area, suitable for addresses or descriptions.
  static CustomTextField multiline({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool isRequired = false,
    int maxLines = 3,
    Function(String)? onChanged,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: label,
      hintText: hint,
      maxLines: maxLines,
      validator:
          isRequired ? (value) => Validators.requiredField(value, label) : null,
      isRequired: isRequired,
      onChanged: onChanged,
    );
  }

  /// Creates a search bar with search icon and no label.
  static CustomTextField search({
    required TextEditingController controller,
    String hint = 'Search...',
    Function(String)? onChanged,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: '',
      hintText: hint,
      prefixIcon: const Icon(Icons.search),
      onChanged: onChanged,
    );
  }
}
