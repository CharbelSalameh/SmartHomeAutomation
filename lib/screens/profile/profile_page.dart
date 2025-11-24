// screens/profile/profile_page.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:io' show File;

import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/phone_number_field.dart';
import '../../utils/validators.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();

  String _countryCode = '+1';
  String _gender = 'male';
  DateTime? _selectedDate;
  XFile? _profileImage;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    // Load user data after the first frame to ensure providers are ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  void _loadUserData() {
    if (!mounted) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Try UserProvider first, fallback to AuthProvider
    final user = userProvider.currentUser ?? authProvider.currentUser;

    if (user != null) {
      setState(() {
        _usernameController.text = user.username;
        _firstnameController.text = user.firstname;
        _lastnameController.text = user.lastname;
        _emailController.text = user.email;
        _phoneController.text = user.phoneNumber ?? '';
        _countryCode = user.countryCode ?? '+1';
        _addressController.text = user.address ?? '';
        _gender = user.gender ?? 'male';
        _selectedDate = user.dateOfBirth;

        if (user.dateOfBirth != null) {
          _dateOfBirthController.text =
              DateFormat('yyyy-MM-dd').format(user.dateOfBirth!);
        }
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _profileImage = image;
        });

        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.updateProfilePicture(image);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateOfBirthController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Try UserProvider first, fallback to AuthProvider
    final currentUser = userProvider.currentUser ?? authProvider.currentUser;

    if (currentUser == null) return;

    try {
      final updatedUser = currentUser.copyWith(
        username: _usernameController.text.trim(),
        firstname: _firstnameController.text.trim(),
        lastname: _lastnameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        countryCode: _countryCode,
        address: _addressController.text.trim(),
        dateOfBirth: _selectedDate,
        gender: _gender,
        id: currentUser.id,
      );

      await userProvider.updateProfile(updatedUser);

      setState(() {
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _loadUserData(); // Reset form data when canceling edit
      }
    });
  }

  ImageProvider<Object>? _getProfileImage(user) {
    if (user.profilePictureUrl != null) {
      return NetworkImage(user.profilePictureUrl!);
    } else if (_profileImage != null) {
      return FileImage(File(_profileImage!.path));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    // Try UserProvider first, fallback to AuthProvider
    final user = userProvider.currentUser ?? authProvider.currentUser;

    // Load user data when user becomes available and controllers are empty
    if (user != null && _emailController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadUserData();
        }
      });
    }

    // Show loading only if user is null AND we're still loading
    final bool isLoading =
        user == null && (authProvider.isLoading || userProvider.isLoading);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: _toggleEdit,
          ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _updateProfile,
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'No user data available',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          _loadUserData();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Profile Picture
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage: _getProfileImage(user),
                              child: user.profilePictureUrl == null &&
                                      _profileImage == null
                                  ? const Icon(Icons.person, size: 50)
                                  : null,
                            ),
                            if (_isEditing)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  backgroundColor: Colors.deepPurple,
                                  child: IconButton(
                                    icon: const Icon(Icons.camera_alt,
                                        color: Colors.white),
                                    onPressed: _pickImage,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Personal Information
                        TextFormField(
                          controller: _firstnameController,
                          decoration: const InputDecoration(
                            labelText: 'First Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) =>
                              Validators.requiredField(value, 'first name'),
                          readOnly: !_isEditing,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _lastnameController,
                          decoration: const InputDecoration(
                            labelText: 'Last Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) =>
                              Validators.requiredField(value, 'last name'),
                          readOnly: !_isEditing,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                          validator: Validators.validateUsername,
                          readOnly: !_isEditing,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                          ),
                          readOnly: true, // Email shouldn't be editable
                        ),
                        const SizedBox(height: 16),
                        // Phone Number
                        PhoneNumberField(
                          controller: _phoneController,
                          onCountryCodeChanged: (code) => _countryCode = code,
                          readOnly: !_isEditing,
                        ),
                        const SizedBox(height: 16),
                        // Date of Birth
                        TextFormField(
                          controller: _dateOfBirthController,
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          onTap: _isEditing ? () => _selectDate(context) : null,
                          readOnly: true,
                        ),
                        const SizedBox(height: 16),
                        // Gender
                        Row(
                          children: [
                            const Text('Gender:'),
                            const SizedBox(width: 16),
                            Expanded(
                              child: RadioListTile<String>(
                                title: const Text('Male'),
                                value: 'male',
                                groupValue: _gender,
                                onChanged: _isEditing
                                    ? (value) =>
                                        setState(() => _gender = value!)
                                    : null,
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<String>(
                                title: const Text('Female'),
                                value: 'female',
                                groupValue: _gender,
                                onChanged: _isEditing
                                    ? (value) =>
                                        setState(() => _gender = value!)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Address
                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Address',
                            prefixIcon: Icon(Icons.location_on),
                          ),
                          maxLines: 2,
                          readOnly: !_isEditing,
                        ),
                        const SizedBox(height: 32),
                        // Account Created Info
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.calendar_today),
                            title: const Text('Account Created'),
                            subtitle: Text(DateFormat('MMMM dd, yyyy')
                                .format(user.createdAt)),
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
    _usernameController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }
}
