import "package:flutter/material.dart";

import "../dtos/user_dto.dart";
import "../errors.dart";
import "../services/user.dart";
import "../api_client/managers/auth_tokens.dart";
import "../api_client/managers/raw_credentials.dart";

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

  final UserService _userService;
  final AuthTokensManager _tokensStorage;
  final RawCredentialsManager _credentialsStorage;

  UserNotifier._internal({
    UserService? userService,
    AuthTokensManager? tokensStorage,
    RawCredentialsManager? credentialsStorage,
  }) : _userService = userService ?? UserService(),
       _tokensStorage = tokensStorage ?? AuthTokensManager(),
       _credentialsStorage = credentialsStorage ?? RawCredentialsManager(),
       super._internal();

  factory UserNotifier({
    UserService? userService,
    AuthTokensManager? tokensStorage,
    RawCredentialsManager? credentialsStorage,
  }) {
    return _instance ??= UserNotifier._internal(
      userService: userService,
      tokensStorage: tokensStorage,
      credentialsStorage: credentialsStorage,
    );
  }

  Future<UserDto?>? _loadingUserFuture;
  bool _hasInitialized = false;

  bool get isLoading => _loadingUserFuture != null;

  @override
  UserDto? get value {
    final UserDto? current = super.value;
    if (current != null) {
      return current;
    }

    if (!isLoading && !_hasInitialized) {
      _loadingUserFuture = _loadUserData();

      _loadingUserFuture!.then((user) {
        _loadingUserFuture = null;
        _hasInitialized = true;

        super.value = user;
        notifyListeners();
      });
    }

    return super.value;
  }

  Future<UserDto?> _loadUserData() async {
    try {
      final bool hasCredentials = await hasAuthCredentials();
      if (!hasCredentials) {
        return null;
      }

      return await _userService.me();
    } on AppError {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasAuthCredentials() async {
    final bool hasAccessToken = await _tokensStorage.hasAccessToken();
    final bool hasRefreshToken = await _tokensStorage.hasRefreshToken();
    final bool hasCredentials = await _credentialsStorage.hasCredentials();

    return hasAccessToken || hasRefreshToken || hasCredentials;
  }
}
