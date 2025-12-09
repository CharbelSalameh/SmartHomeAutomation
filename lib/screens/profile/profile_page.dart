// screens/profile/profile_page.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import '../../widgets/phone_number_field.dart';
import '../../utils/validators.dart';
import './add_address_page.dart';
import './edit_address_page.dart';

/// The user profile management page.
///
/// Displays and edits user information: profile picture, personal details,
/// contact info, and addresses.
/// Allows account deletion.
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
      Provider.of<UserProvider>(context, listen: false).refreshUser();
    });
  }

  /// Fetches the latest user data from providers and updates the state.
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

  /// Opens the image picker to select a profile picture from the gallery.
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

        // Reload user data to get the new URL
        // We do this to ensure the provider has the latest data including the URL
        // stored in Firestore, although userProvider.updateProfilePicture should
        // have updated the local user object too.

        if (!mounted) return;

        // Don't clear local image immediately to avoid flicker
        // But if we want to rely on network image, we should clear it.
        // The issue is likely that the UI rebuilds before the image URL is ready/cached.
        // Or updateProfilePicture didn't actually update the currentUser correctly locally.

        setState(() {
          // Keep the local image until we confirm we have a URL,
          // or just let it stay until next full reload.
          // But typically we want to switch to the remote URL.
          // Let's reload the data first.

          // Actually, if we clear it here, it flickers if the network image isn't loaded yet.
          // Better approach: set _profileImage to null ONLY if we are sure the
          // user.profilePictureUrl is valid and loaded? Hard to know if loaded.

          // A safer bet is to simply NOT clear _profileImage here,
          // and let _buildProfileAvatar prefer the local image if it exists.
          // BUT, we want to show the persistent one.

          // Let's modify _buildProfileAvatar to prefer local ONLY if remote is empty.
          // AND clearing it here causes the flash if remote isn't ready.

          // If I simply remove the setState clearing it, it will show the local image forever
          // until the page is disposed. That is actually a good user experience for "optimistic UI".
          // When they come back, it will load from URL.

          // So, I will remove the clearing of _profileImage.
          // _profileImage = null; // REMOVED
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

  /// Shows a date picker dialog to select the date of birth.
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

  /// Validates the form and updates the user profile in Firestore.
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

  /// Toggles the editing mode.
  ///
  /// Resets the form data to the original user data if editing is cancelled.
  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _loadUserData(); // Reset form data when canceling edit
      }
    });
  }

  /// Navigates to the [AddAddressPage].
  Future<void> _navigateToAddAddress() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAddressPage(),
      ),
    );
  }

  /// Navigates to the [EditAddressPage] with the selected [address].
  Future<void> _navigateToEditAddress(Address address) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAddressPage(address: address),
      ),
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
                        ProfileAvatar(
                          imageUrl: user.profilePictureUrl,
                          localImage: _profileImage,
                          isEditing: _isEditing,
                          onEdit: _pickImage,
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

  /// Shows a confirmation dialog before deleting the user's account.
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

/// A widget that displays the user's profile avatar.
///
/// Prioritizes a locally picked image for immediate feedback,
/// otherwise falls back to the network URL, and then to a default icon.
class ProfileAvatar extends StatefulWidget {
  final String? imageUrl;
  final XFile? localImage;
  final VoidCallback? onEdit;
  final bool isEditing;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.localImage,
    this.onEdit,
    this.isEditing = false,
  });

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  Uint8List? _cachedImageBytes;
  bool _isLoading = false;
  String? _lastUrl;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl ||
        widget.localImage != oldWidget.localImage) {
      _loadImage();
    }
  }

  /// Loads the image from the network or uses the local file if available.
  Future<void> _loadImage() async {
    // If local image is present, it takes precedence (optimistic UI)
    if (widget.localImage != null) {
      // Local image handling (no need to cache bytes here as FutureBuilder is fast for local file read, but we can)
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    if (widget.imageUrl == null || widget.imageUrl!.isEmpty) {
      if (mounted) {
        setState(() {
          _cachedImageBytes = null;
          _isLoading = false;
        });
      }
      return;
    }

    // Don't re-fetch if URL hasn't changed and we have data
    if (_lastUrl == widget.imageUrl && _cachedImageBytes != null) {
      return;
    }

    if (mounted) setState(() => _isLoading = true);

    try {
      debugPrint('ProfileAvatar: Fetching image from ${widget.imageUrl}');
      final response = await http.get(Uri.parse(widget.imageUrl!));

      if (mounted) {
        setState(() {
          if (response.statusCode == 200) {
            _cachedImageBytes = response.bodyBytes;
            _lastUrl = widget.imageUrl;
          } else {
            debugPrint('ProfileAvatar: Failed to load ${response.statusCode}');
            // Keep previous image if any, or null
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('ProfileAvatar: Error fetching image: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (widget.localImage != null) {
      // We can use FutureBuilder for local file read, but better to just use FileImage if it wasn't web.
      // For web XFile, readAsBytes is safer.
      return FutureBuilder<Uint8List>(
        future: widget.localImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return _buildAvatar(MemoryImage(snapshot.data!));
          }
          return _buildLoading();
        },
      );
    } else if (_cachedImageBytes != null) {
      imageProvider = MemoryImage(_cachedImageBytes!);
    } else if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(widget.imageUrl!);
    }

    if (_isLoading && imageProvider == null) {
      return _buildLoading();
    }

    return _buildAvatar(imageProvider);
  }

  /// Builds a loading indicator (spinner).
  Widget _buildLoading() {
    return CircleAvatar(
      radius: 60,
      backgroundColor: Colors.grey.shade200,
      child: const CircularProgressIndicator(),
    );
  }

  /// Builds the avatar with the final [image] provider.
  Widget _buildAvatar(ImageProvider? image) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.grey.shade200,
          backgroundImage: image,
          child: image == null ? const Icon(Icons.person, size: 50) : null,
        ),
        if (widget.isEditing && widget.onEdit != null)
          Positioned(
            bottom: 0,
            right: 0,
            child: CircleAvatar(
              backgroundColor: Colors.deepPurple,
              child: IconButton(
                icon: const Icon(Icons.camera_alt, color: Colors.white),
                onPressed: widget.onEdit,
              ),
            ),
          ),
      ],
    );
  }
}
