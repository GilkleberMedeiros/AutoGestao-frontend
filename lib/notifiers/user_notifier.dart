import "package:flutter/material.dart";

import "../dtos/user_dto.dart";

class UserNotifier extends ValueNotifier<UserDto?> {
  static final UserNotifier _instance = UserNotifier._privateConstructor();

  UserNotifier._privateConstructor() : super(null);

  factory UserNotifier() {
    return _instance;
  }
}
