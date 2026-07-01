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

  factory UserDto.from(UserDto other, Map<String, dynamic> updates) {
    return UserDto._(
      id: other.id,
      profilePhoto: updates['profile_photo'] as String? ?? other.profilePhoto,
      name: updates['name'] as String? ?? other.name,
      email: updates['email'] as String? ?? other.email,
      phone: updates['phone'] as String? ?? other.phone,
      isEmailValid: updates['is_email_valid'] as bool? ?? other.isEmailValid,
      isPhoneValid: updates['is_phone_valid'] as bool? ?? other.isPhoneValid,
    );
  }
}
