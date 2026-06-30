class UserDto {
  final String id;
  final String? profilePhoto;
  final String name;
  final String email;
  final String? phone;
  final bool isEmailValid;
  final bool isPhoneValid;

  const UserDto._({
    required this.id,
    required this.profilePhoto,
    required this.name,
    required this.email,
    this.phone,
    required this.isEmailValid,
    required this.isPhoneValid,
  });

  factory UserDto.fromMap(Map<String, dynamic> map) {
    return UserDto._(
      id: map['id'] as String? ?? "<missing_id>",
      profilePhoto: map['profile_photo'] as String? ?? "",
      name: map['name'] as String? ?? "<missing_name>",
      email: map['email'] as String? ?? "<missing_email>",
      phone: map['phone'] as String? ?? "",
      isEmailValid: map['is_email_valid'] as bool? ?? false,
      isPhoneValid: map['is_phone_valid'] as bool? ?? false,
    );
  }
}
