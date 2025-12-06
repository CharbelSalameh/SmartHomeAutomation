// screens/profile/profile_page.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';

import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import '../../widgets/phone_number_field.dart';
import '../../utils/validators.dart';
import './add_address_page.dart';
import './edit_address_page.dart';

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

      if (!mounted) return;

      if (image != null) {
        setState(() {
          _profileImage = image;
        });

        final userProvider = Provider.of<UserProvider>(context, listen: false);

        await userProvider.updateProfilePicture(image);
        if (!mounted) return;

        // Clear the local image since it's now uploaded
        setState(() {
          _profileImage = null;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile picture updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (!mounted) return;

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
        // Addresses are managed separately via add/remove dialogs
        // We keep existing addresses here to avoid overwriting them with empty list
        // if we were to pass addresses: []
        // But copyWith uses existing if null is passed? No, copyWith takes nullable.
        // If we don't pass addresses, it keeps existing.
        // So we just remove the addresses parameter from copyWith call.
        dateOfBirth: _selectedDate,
        gender: _gender,
        id: currentUser.id,
      );

      await userProvider.updateProfile(updatedUser);

      // Send notification
      final firestoreService =
          Provider.of<FirestoreService>(context, listen: false);
      await firestoreService.addNotification(
        currentUser.id,
        'Profile Updated',
        'Your profile information has been successfully updated.',
      );

      if (!mounted) return;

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

  Future<void> _navigateToAddAddress() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAddressPage(),
      ),
    );
  }

  Future<void> _navigateToEditAddress(Address address) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAddressPage(address: address),
      ),
    );
  }

  Widget _buildProfileAvatar(AppUser user) {
    // Debug: Print the profile picture URL
    debugPrint('ProfilePage: Profile Picture URL: ${user.profilePictureUrl}');

    // If we have a URL from Firebase, show it
    if (user.profilePictureUrl != null && user.profilePictureUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: 60,
        backgroundColor: Colors.grey.shade200,
        backgroundImage: NetworkImage(user.profilePictureUrl!),
      );
    }
    // If we have a locally selected image, show it
    else if (_profileImage != null) {
      return FutureBuilder<Uint8List>(
        future: _profileImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: MemoryImage(snapshot.data!),
            );
          }
          return CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey.shade200,
            child: const CircularProgressIndicator(),
          );
        },
      );
    }
    // No image available
    return CircleAvatar(
      radius: 60,
      backgroundColor: Colors.grey.shade200,
      child: const Icon(Icons.person, size: 50),
    );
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
                            _buildProfileAvatar(user),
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
                          initialCountryCode: _countryCode,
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
                        // Address - Single Box Design
                        const Text('Address:',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              // Leading location icon
                              const Icon(Icons.location_on,
                                  color: Colors.deepPurple),
                              const SizedBox(width: 12),
                              // Address name
                              Expanded(
                                child: Text(
                                  user.addresses.isEmpty
                                      ? 'No address selected'
                                      : user.addresses
                                          .firstWhere(
                                            (a) =>
                                                a.id ==
                                                (user.currentAddressId ??
                                                    user.addresses.first.id),
                                            orElse: () => user.addresses.first,
                                          )
                                          .nickname,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              // Trailing buttons (right to left: dropdown, add, edit)
                              if (user.addresses.isNotEmpty) ...[
                                // Edit button
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blue, size: 20),
                                  onPressed: () {
                                    final currentAddress =
                                        user.addresses.firstWhere(
                                      (a) =>
                                          a.id ==
                                          (user.currentAddressId ??
                                              user.addresses.first.id),
                                      orElse: () => user.addresses.first,
                                    );
                                    _navigateToEditAddress(currentAddress);
                                  },
                                  tooltip: 'Edit Address',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                const SizedBox(width: 8),
                              ],
                              // Add button
                              IconButton(
                                icon: const Icon(Icons.add_circle,
                                    color: Colors.deepPurple, size: 20),
                                onPressed: _navigateToAddAddress,
                                tooltip: 'Add Address',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const SizedBox(width: 8),
                              // Dropdown button
                              if (user.addresses.isNotEmpty)
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.arrow_drop_down,
                                      color: Colors.grey),
                                  tooltip: 'Select Address',
                                  padding: EdgeInsets.zero,
                                  onSelected: (String addressId) async {
                                    final userProvider =
                                        Provider.of<UserProvider>(context,
                                            listen: false);
                                    try {
                                      await userProvider
                                          .setCurrentAddress(addressId);
                                      if (mounted) {
                                        // ignore: use_build_context_synchronously
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Current address set to: ${user.addresses.firstWhere((a) => a.id == addressId).nickname}'),
                                            duration:
                                                const Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        // ignore: use_build_context_synchronously
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Error setting address: $e'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  itemBuilder: (BuildContext context) {
                                    return user.addresses
                                        .map((Address address) {
                                      final isCurrent = address.id ==
                                          (user.currentAddressId ??
                                              user.addresses.first.id);
                                      return PopupMenuItem<String>(
                                        value: address.id,
                                        child: Row(
                                          children: [
                                            if (isCurrent)
                                              const Icon(Icons.check,
                                                  color: Colors.deepPurple,
                                                  size: 16),
                                            if (isCurrent)
                                              const SizedBox(width: 8),
                                            Text(
                                              address.nickname,
                                              style: TextStyle(
                                                fontWeight: isCurrent
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: isCurrent
                                                    ? Colors.deepPurple
                                                    : null,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList();
                                  },
                                ),
                            ],
                          ),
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
                        const SizedBox(height: 32),
                        // Delete Account Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _showDeleteConfirmation(),
                            icon: const Icon(Icons.delete_forever,
                                color: Colors.white),
                            label: const Text('Delete Account'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
    );
  }

  Future<void> _showDeleteConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    if (true) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.deleteAccount();

        if (mounted) {
          // Navigate to login/signup screen and remove all previous routes
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting account: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }
}
