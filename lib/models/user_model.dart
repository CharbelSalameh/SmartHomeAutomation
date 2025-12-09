// models/user_model.dart
/// Represents a physical address associated with a user profile.
class Address {
  /// Unique identifier for the address.
  final String id;

  /// User-defined nickname (e.g., "Home", "Work").
  final String nickname;

  /// Street name and number.
  final String? street;

  /// Apartment or unit number.
  final String? apartment;

  /// City name.
  final String city;

  /// State or province name.
  final String state;

  /// Country name.
  final String country;

  /// Zip or postal code.
  final String? zipCode;

  Address({
    required this.id,
    required this.nickname,
    this.street,
    this.apartment,
    required this.city,
    required this.state,
    required this.country,
    this.zipCode,
  });

  /// Returns the full address string combining all components.
  String get fullAddress {
    final parts = <String>[];
    if (apartment != null && apartment!.isNotEmpty) {
      parts.add('Apt $apartment');
    }
    if (street != null && street!.isNotEmpty) {
      parts.add(street!);
    }
    parts.add(city);
    parts.add(state);
    if (zipCode != null && zipCode!.isNotEmpty) {
      parts.add(zipCode!);
    }
    parts.add(country);
    return parts.join(', ');
  }

  /// Converts the [Address] instance to a JSON map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nickname': nickname,
      'street': street,
      'apartment': apartment,
      'city': city,
      'state': state,
      'country': country,
      'zipCode': zipCode,
      // Keep fullAddress for backward compatibility
      'fullAddress': fullAddress,
    };
  }

  /// Creates an [Address] instance from a JSON map.
  factory Address.fromMap(Map<String, dynamic> map) {
    // Backward compatibility: if new fields don't exist, parse fullAddress
    if (map['city'] == null || map['state'] == null || map['country'] == null) {
      // Legacy address format - use fullAddress and set defaults
      return Address(
        id: map['id'] ?? '',
        nickname: map['nickname'] ?? 'Home',
        city: 'Unknown',
        state: 'Unknown',
        country: 'Unknown',
        street: map['fullAddress'] ?? '',
      );
    }

    return Address(
      id: map['id'] ?? '',
      nickname: map['nickname'] ?? '',
      street: map['street'],
      apartment: map['apartment'],
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      country: map['country'] ?? '',
      zipCode: map['zipCode'],
    );
  }

  /// Creates a copy of this instance with updated fields.
  Address copyWith({
    String? nickname,
    String? street,
    String? apartment,
    String? city,
    String? state,
    String? country,
    String? zipCode,
  }) {
    return Address(
      id: id,
      nickname: nickname ?? this.nickname,
      street: street ?? this.street,
      apartment: apartment ?? this.apartment,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zipCode: zipCode ?? this.zipCode,
    );
  }
}

/// Represents a registered user in the application.
class AppUser {
  /// Unique user identifier (matches Firebase Auth UID).
  final String id;

  /// User's email address.
  final String email;

  /// User's unique username.
  String username;

  /// User's first name.
  final String firstname;

  /// User's last name.
  final String lastname;

  /// Contact phone number.
  String? phoneNumber;

  /// International calling code.
  final String? countryCode;

  /// List of addresses saved by the user.
  final List<Address> addresses; // Changed from single address string

  /// ID of the currently selected/active address.
  String? currentAddressId; // ID of the currently selected address

  /// URL to the user's profile picture in storage.
  String? profilePictureUrl;

  /// User's date of birth.
  final DateTime? dateOfBirth;

  /// User's gender.
  final String? gender;

  /// Deprecated: Password hash should not be stored in client model.
  String? passwordHash; // Mutable to allow setting after creation

  /// Account creation timestamp.
  final DateTime createdAt;

  /// Last profile update timestamp.
  DateTime updatedAt;

  AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.firstname,
    required this.lastname,
    this.phoneNumber,
    this.countryCode,
    this.addresses = const [],
    this.currentAddressId,
    this.profilePictureUrl,
    this.dateOfBirth,
    this.gender,
    this.passwordHash,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts the [AppUser] instance to a JSON map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'firstname': firstname,
      'lastname': lastname,
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'addresses': addresses.map((x) => x.toMap()).toList(),
      'currentAddressId': currentAddressId,
      'profilePictureUrl': profilePictureUrl,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Creates an [AppUser] instance from a JSON map.
  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'],
      email: map['email'],
      username: map['username'],
      firstname: map['firstname'],
      lastname: map['lastname'],
      phoneNumber: map['phoneNumber'],
      countryCode: map['countryCode'],
      addresses: map['addresses'] != null
          ? List<Address>.from(
              (map['addresses'] as List).map((x) => Address.fromMap(x)))
          : (map['address'] != null
              ? [
                  Address(
                      id: 'default',
                      nickname: 'Home',
                      city: 'Unknown',
                      state: 'Unknown',
                      country: 'Unknown',
                      street: map['address'])
                ] // Backward compatibility
              : []),
      currentAddressId: map['currentAddressId'],
      profilePictureUrl: map['profilePictureUrl'],
      dateOfBirth: map['dateOfBirth'] != null
          ? DateTime.parse(map['dateOfBirth'])
          : null,
      gender: map['gender'],
      passwordHash: map['passwordHash'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  /// Creates a copy of this instance with updated fields.
  AppUser copyWith({
    String? username,
    String? firstname,
    String? lastname,
    String? phoneNumber,
    String? countryCode,
    List<Address>? addresses,
    String? currentAddressId,
    String? profilePictureUrl,
    DateTime? dateOfBirth,
    String? gender,
    required String id,
  }) {
    return AppUser(
      id: id,
      email: email,
      username: username ?? this.username,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      addresses: addresses ?? this.addresses,
      currentAddressId: currentAddressId ?? this.currentAddressId,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
