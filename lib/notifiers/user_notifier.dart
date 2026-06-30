import "package:flutter/material.dart";

import "../dtos/user_dto.dart";
import "../errors.dart";
import "../services/auth.dart";
import "../services/user.dart";
import "../raw_credentials.dart";

// Singleton class that store logged user data across app
// and notify listeners when the user data changes.
class BaseUserNotifier extends ValueNotifier<UserDto?> {
  static BaseUserNotifier? _instance;

  BaseUserNotifier._internal() : super(null);

  factory BaseUserNotifier() {
    return _instance ??= BaseUserNotifier._internal();
  }
}

/// Singleton class that stores logged user in-memmory.
/// When client code tries to get [value]:
/// 1. returns the in-memmory user if avaiable, if not then.
/// 2. fetchs /me endpoint to get user data, if not then.
/// 3. recover user raw credentials from secure storage
/// and use them to try login and get user from /me
/// endpoint again, if not then.
/// 4. returns [null].
class UserNotifier extends BaseUserNotifier {
  static UserNotifier? _instance;

  final AuthService _authService;
  final UserService _userService;
  final RawCredentialsManager _credentialsStorage;

  UserNotifier._internal({
    AuthService? authService,
    UserService? userService,
    RawCredentialsManager? credentialsStorage,
  }) : _authService = authService ?? AuthService(),
       _userService = userService ?? UserService(),
       _credentialsStorage = credentialsStorage ?? RawCredentialsManager(),
       super._internal();

  factory UserNotifier({
    AuthService? authService,
    UserService? userService,
    RawCredentialsManager? credentialsStorage,
  }) {
    return _instance ??= UserNotifier._internal(
      authService: authService,
      userService: userService,
      credentialsStorage: credentialsStorage,
    );
  }

  Future<UserDto?>? _loadingUser;

  @override
  UserDto? get value {
    final UserDto? current = super.value;
    if (current != null) {
      return current;
    }

    _loadAndCacheUser();
    return null;
  }

  Future<void> _loadAndCacheUser() async {
    if (_loadingUser != null) {
      await _loadingUser;
      return;
    }

    _loadingUser = _loadUserData().whenComplete(() {
      _loadingUser = null;
    });

    final UserDto? user = await _loadingUser;
    if (user != null) {
      super.value = user;
      notifyListeners();
    }
  }

  Future<UserDto?> _loadUserData() async {
    final UserDto? userFromMe = await _getUserData();
    if (userFromMe != null) {
      return userFromMe;
    }

    return await _loginUserWithRawCredentials();
  }

  Future<UserDto?> _getUserData() async {
    try {
      return await _userService.me();
    } on AppError {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<UserDto?> _loginUserWithRawCredentials() async {
    try {
      final credentials = await _credentialsStorage.getCredentials();
      final String? email = credentials['email']?.trim();
      final String? password = credentials['password'];

      if (email == null ||
          email.isEmpty ||
          password == null ||
          password.isEmpty) {
        return null;
      }

      await _authService.login(email: email, password: password);
      return await _getUserData();
    } on AppError {
      return null;
    } catch (_) {
      return null;
    }
  }
}
