// screens/auth/signup_page.dart
// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';

import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
// import '../../providers/theme_notifier.dart';
// import '../../providers/locale_notifier.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/phone_number_field.dart';
import '../../widgets/language_selector.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';

/// A comprehensive sign-up form for new users.
///
/// Collects personal information, address details, and profile picture.
/// Registers the user with Firebase Auth and stores details in Firestore.
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();

  // Address Controllers
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _apartmentController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();

  String _gender = 'male';
  String _countryCode = '+1';
  DateTime? _selectedDate;
  XFile? _profileImage;
  bool _agreeTerms = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    // Initialize any default values if needed
  }

  /// Opens the image picker gallery to select a profile picture.
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (!mounted) return;

      if (image != null) {
        setState(() {
          _profileImage = image;
        });
      }
    } catch (e) {
      Helpers.showSnackBar(context, 'Error picking image: $e', isError: true);
    }
  }

  /// Shows a date picker dialog for Date of Birth selection.
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendar,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black, // Force black text on white background
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted) return;

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateOfBirthController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Validates the form and submits the sign-up request.
  ///
  /// 1. Validates all fields.
  /// 2. Checks term acceptance.
  /// 3. Creates `AppUser` object.
  /// 4. Calls `AuthProvider.signup`.
  /// 5. Adds welcome notification on success.
  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeTerms) {
      Helpers.showSnackBar(
        context,
        'You must agree to the terms and conditions',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Create user object
      final user = AppUser(
        id: '', // Will be set by auth provider
        email: _emailController.text.trim(),
        username: _usernameController.text.trim().toLowerCase(),
        firstname: _firstnameController.text.trim(),
        lastname: _lastnameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        countryCode: _countryCode,
        addresses: [
          Address(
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
          )
        ],
        dateOfBirth: _selectedDate,
        gender: _gender,
        profilePictureUrl: null, // Will be set after upload
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final success = await authProvider.signup(
        user,
        _passwordController.text,
        profileImage: _profileImage,
      );

      if (success && mounted) {
        // Add welcome notification
        final firestoreService =
            Provider.of<FirestoreService>(context, listen: false);
        try {
          await firestoreService.addNotification(
            user.email.toLowerCase(),
            'Welcome!',
            'Welcome to your Smart Home Automation App! If you want any support please reach out.',
          );
        } catch (e) {
          debugPrint('Error adding welcome notification: $e');
        }

        Helpers.showSnackBar(context, 'Account created successfully!');
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, 'Error creating account: $e',
            isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  /// Shows a simplified Terms and Conditions dialog.
  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms and Conditions'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please read and accept our terms and conditions to continue:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                '1. You agree to use this app responsibly and legally.\n'
                '2. Your data will be stored securely and used only for app functionality.\n'
                '3. You are responsible for maintaining the confidentiality of your account.\n'
                '4. We reserve the right to modify these terms at any time.\n'
                '5. By creating an account, you confirm you are at least 13 years old.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  // Open full terms and conditions
                },
                child: const Text('View Full Terms and Conditions'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Section
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      AppLocalizations.of(context)!.createAccount,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 24,
                              ),
                    ),
                    CompactLanguageSelector(
                      iconColor: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.fillDetails,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Profile Picture Section
                Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: _profileImage != null
                              ? FileImage(File(_profileImage!.path))
                              : null,
                          child: _profileImage == null
                              ? Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey.shade400,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt,
                                  color: Colors.white, size: 20),
                              onPressed: _pickImage,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Profile Picture',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Personal Information Section
                Text(
                  AppLocalizations.of(context)!.personalInfo,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),

                // First Name
                CustomTextField(
                  controller: _firstnameController,
                  labelText: AppLocalizations.of(context)!.firstName,
                  hintText: AppLocalizations.of(context)!.firstName,
                  prefixIcon: const Icon(Icons.person_outline),
                  validator: (value) => Validators.validateName(
                      value, AppLocalizations.of(context)!.firstName),
                  isRequired: true,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),

                // Last Name
                CustomTextField(
                  controller: _lastnameController,
                  labelText: AppLocalizations.of(context)!.lastName,
                  hintText: AppLocalizations.of(context)!.lastName,
                  prefixIcon: const Icon(Icons.person_outline),
                  validator: (value) => Validators.validateName(
                      value, AppLocalizations.of(context)!.lastName),
                  isRequired: true,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),

                // Date of Birth
                CustomTextField(
                  controller: _dateOfBirthController,
                  labelText: AppLocalizations.of(context)!.dateOfBirth,
                  hintText: AppLocalizations.of(context)!.dateOfBirth,
                  prefixIcon: const Icon(Icons.calendar_today),
                  readOnly: true,
                  onTap: () => _selectDate(context),
                  validator: Validators.validateDateOfBirth,
                ),
                const SizedBox(height: 16),

                // Gender
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.gender,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 8),
                    // Radio buttons for gender selection
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text(AppLocalizations.of(context)!.male),
                            value: 'male',
                            groupValue: _gender,
                            onChanged: (value) =>
                                setState(() => _gender = value!),
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text(AppLocalizations.of(context)!.female),
                            value: 'female',
                            groupValue: _gender,
                            onChanged: (value) =>
                                setState(() => _gender = value!),
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Account Information Section
                Text(
                  AppLocalizations.of(context)!.accountInfo,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),

                // Username
                CustomTextField(
                  controller: _usernameController,
                  labelText: AppLocalizations.of(context)!.username,
                  hintText: AppLocalizations.of(context)!.username,
                  prefixIcon: const Icon(Icons.alternate_email),
                  validator: Validators.validateUsername,
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // Email
                CustomTextField(
                  controller: _emailController,
                  labelText: AppLocalizations.of(context)!.email,
                  hintText: AppLocalizations.of(context)!.email,
                  prefixIcon: const Icon(Icons.email),
                  validator: Validators.validateEmail,
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // Password
                CustomTextField(
                  controller: _passwordController,
                  labelText: AppLocalizations.of(context)!.password,
                  hintText: AppLocalizations.of(context)!.password,
                  obscureText: _obscurePassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: Validators.validatePassword,
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // Confirm Password
                CustomTextField(
                  controller: _confirmPasswordController,
                  labelText: AppLocalizations.of(context)!.confirmPassword,
                  hintText: AppLocalizations.of(context)!.confirmPassword,
                  obscureText: _obscureConfirmPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () => setState(() =>
                        _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                  validator: (value) => Validators.confirmPassword(
                      value, _passwordController.text),
                  isRequired: true,
                ),
                const SizedBox(height: 24),

                // Contact Information Section
                Text(
                  'Contact Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),

                // Phone Number
                PhoneNumberField(
                  controller: _phoneController,
                  onCountryCodeChanged: (code) => _countryCode = code,
                ),
                const SizedBox(height: 16),

                // Address
                // Address Section
                Text(
                  'Address Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),

                // Nickname (Required)
                CustomTextField(
                  controller: _nicknameController,
                  labelText: 'Address Nickname *',
                  hintText: 'e.g., Home, Office',
                  prefixIcon: const Icon(Icons.label),
                  validator: (value) =>
                      Validators.requiredField(value, 'nickname'),
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // Street (Optional)
                CustomTextField(
                  controller: _streetController,
                  labelText: 'Street Address',
                  hintText: 'e.g., 123 Main Street',
                  prefixIcon: const Icon(Icons.home),
                ),
                const SizedBox(height: 16),

                // Apartment (Optional)
                CustomTextField(
                  controller: _apartmentController,
                  labelText: 'Apartment/Unit',
                  hintText: 'e.g., Apt 4B',
                  prefixIcon: const Icon(Icons.apartment),
                ),
                const SizedBox(height: 16),

                // City (Required)
                CustomTextField(
                  controller: _cityController,
                  labelText: 'City *',
                  hintText: 'e.g., New York',
                  prefixIcon: const Icon(Icons.location_city),
                  validator: (value) => Validators.requiredField(value, 'city'),
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // State (Required)
                CustomTextField(
                  controller: _stateController,
                  labelText: 'State/Province *',
                  hintText: 'e.g., NY',
                  prefixIcon: const Icon(Icons.map),
                  validator: (value) =>
                      Validators.requiredField(value, 'state'),
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // Country (Required)
                CustomTextField(
                  controller: _countryController,
                  labelText: 'Country *',
                  hintText: 'e.g., United States',
                  prefixIcon: const Icon(Icons.public),
                  validator: (value) =>
                      Validators.requiredField(value, 'country'),
                  isRequired: true,
                ),
                const SizedBox(height: 16),

                // Zip Code (Optional)
                CustomTextField(
                  controller: _zipCodeController,
                  labelText: 'Zip/Postal Code',
                  hintText: 'e.g., 10001',
                  prefixIcon: const Icon(Icons.markunread_mailbox),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),

                // Terms and Conditions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _agreeTerms,
                      onChanged: (value) =>
                          setState(() => _agreeTerms = value!),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _agreeTerms = !_agreeTerms),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('I agree to the terms and conditions'),
                            TextButton(
                              onPressed: _showTermsDialog,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Read Terms',
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Submit Button
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _onSubmit,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.createAccount,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                const SizedBox(height: 16),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _navigateToLogin,
                      child: Text(
                        AppLocalizations.of(context)!.login,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();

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
