import 'package:flutter/foundation.dart' show kIsWeb;
import "package:dio/dio.dart";
import 'package:cookie_jar/cookie_jar.dart';

import "../api_client.dart" as api_client;
import "../errors.dart";

class AuthService {
  late final Dio _apiClient;
  late final Future<void> Function(String) _writeAccessToken;
  late final Future<void> Function(String) _writeRefreshToken;
  late final CookieJar? _cookieJar;

  AuthService({
    Dio? apiClient,
    Future<void> Function(String)? accessTokenWriter,
    Future<void> Function(String)? refreshTokenWriter,
    CookieJar? cookieJar,
  }) {
    _apiClient =
        apiClient ??
        api_client.ApiClient(headers: {"Content-Type": "application/json"});
    _writeAccessToken = accessTokenWriter ?? api_client.writeAccessToken;
    _writeRefreshToken = refreshTokenWriter ?? api_client.writeRefreshToken;
    _cookieJar = cookieJar ?? api_client.cookieJar;
  }

  Future<void> login({required String email, required String password}) async {
    const String path = '/users/auth/login';
    final response = await _apiClient.post(
      path,
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 400) {
      throw InvalidCredentialsError(
        "Email ou senha informados estão incorretos.",
      );
    }

    if (response.statusCode != 200) {
      throw AppError(
        'O login falhou devido à um erro inesperado, tente de novo.',
      );
    }

    final reqBase = response.requestOptions.baseUrl.isNotEmpty
        ? response.requestOptions.baseUrl
        : api_client.baseUrl;
    final baseUri = Uri.parse(reqBase);
    final fullUri = baseUri
        .replace(path: '${baseUri.path}$path')
        .normalizePath();

    final String accessToken = response.data['access'] as String? ?? '';
    if (accessToken.isEmpty) {
      throw AuthTokensNotFoundError(
        'Login falhou: O servidor não retornou as credenciais de acesso.',
      );
    }
    await _writeAccessToken(accessToken);

    if (!kIsWeb && _cookieJar != null) {
      final List<Cookie> cookies = await _cookieJar.loadForRequest(fullUri);
      final String refreshToken = cookies
          .firstWhere(
            (cookie) => cookie.name == 'refresh_token',
            orElse: () => Cookie('refresh_token', ''),
          )
          .value;

      if (refreshToken.isNotEmpty) {
        await _writeRefreshToken(refreshToken);
      }
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    final response = await _apiClient.post(
      "/users/auth/register",
      data: {
        "name": name,
        "email": email,
        "password": password,
        "phone_number": phoneNumber,
      },
    );

    if (response.statusCode == 400) {
      throw UserAlreadyCreatedError(
        "Já existe um usuário registrado com este email ou telefone.",
      );
    }

    if (response.statusCode != 201) {
      throw AppError(
        'O registro falhou devido à um erro inesperado, tente de novo.',
      );
    }
  }

  Future<void> logout() async {
    if (!kIsWeb && _cookieJar != null) {
      await _cookieJar.deleteAll();
    }
    await _writeAccessToken("");
    await _writeRefreshToken("");
  }
}
