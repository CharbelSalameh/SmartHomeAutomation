// models/user_model.dart
class AppUser {
  final String id;
  final String email;
  String username;
  final String firstname;
  final String lastname;
  String? phoneNumber;
  final String? countryCode;
  final String? address;
  String? profilePictureUrl;
  final DateTime? dateOfBirth;
  final String? gender;
  String? passwordHash; // Mutable to allow setting after creation
  final DateTime createdAt;
  DateTime updatedAt;

  AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.firstname,
    required this.lastname,
    this.phoneNumber,
    this.countryCode,
    this.address,
    this.profilePictureUrl,
    this.dateOfBirth,
    this.gender,
    this.passwordHash,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'firstname': firstname,
      'lastname': lastname,
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'address': address,
      'profilePictureUrl': profilePictureUrl,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'],
      email: map['email'],
      username: map['username'],
      firstname: map['firstname'],
      lastname: map['lastname'],
      phoneNumber: map['phoneNumber'],
      countryCode: map['countryCode'],
      address: map['address'],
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

  AppUser copyWith({
    String? username,
    String? firstname,
    String? lastname,
    String? phoneNumber,
    String? countryCode,
    String? address,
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
      address: address ?? this.address,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
