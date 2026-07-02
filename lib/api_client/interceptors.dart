import "package:dio/dio.dart";
import "package:cookie_jar/cookie_jar.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";
import "package:flutter/foundation.dart" show kIsWeb;

import "managers/auth_tokens.dart";
import "managers/raw_credentials.dart";

final String baseUrl = dotenv.env['BASE_URL']!;

/// Perform tokens refresh
Future<Response> _refresh(String refreshToken) async {
  final dio = Dio(BaseOptions(baseUrl: baseUrl));
  if (kIsWeb) {
    dio.options.extra['withCredentials'] = true;
  }
  final response = await dio.get(
    '/users/auth/refresh',
    options: kIsWeb
        ? null
        : Options(headers: {'Cookie': 'refresh_token=$refreshToken'}),
  );

  return response;
}

/// Perform login with raw credentials (email and password)
Future<Response> _login(String email, String password) async {
  final dio = Dio(BaseOptions(baseUrl: baseUrl));
  final response = await dio.post(
    '/users/auth/login',
    data: {'email': email, 'password': password},
  );

  return response;
}

// Auth interceptor handling token injection and refresh
class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  late final AuthTokensManager _tokensManager;
  bool _isRefreshing = false;
  late final List<Map<String, dynamic>> _requestQueue;

  AuthInterceptor(
    this._dio, {
    AuthTokensManager? tokensManager,
    List<Map<String, dynamic>>? requestQueue,
  }) {
    _tokensManager = tokensManager ?? AuthTokensManager();
    _requestQueue = requestQueue ?? [];
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokensManager.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // If already refreshing, queue the request
      if (_isRefreshing) {
        _requestQueue.add({'options': err.requestOptions, 'handler': handler});
        return;
      }

      _isRefreshing = true;
      try {
        await _refreshAccessToken();
        _isRefreshing = false;
        // Retry the original request
        final response = await _dio.fetch(err.requestOptions);
        handler.resolve(response);
        // Retry queued requests
        for (var queued in _requestQueue) {
          final resp = await _dio.fetch(queued['options'] as RequestOptions);
          (queued['handler'] as ErrorInterceptorHandler).resolve(resp);
        }
        _requestQueue.clear();
      } catch (e) {
        _isRefreshing = false;
        _requestQueue.clear();
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }

  Future<void> _refreshAccessToken() async {
    final refreshToken = await _tokensManager.getRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }
    // _refresh uses separated Dio instance to avoid interceptor loop
    final response = await _refresh(refreshToken);
    // Access token typically in response body
    final newAccess = response.data['access'] as String?;
    if (newAccess != null) {
      await _tokensManager.setAccessToken(newAccess);
    }
  }
}

/// Interceptor for handling unauthenticated requests
/// by renewing session with raw credentials (email and password).
class RawAuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  late final RawCredentialsManager _credentialsManager;
  late final AuthTokensManager _tokensManager;
  late final CookieJar _cookieJar;
  bool _isRefreshing = false;
  late final List<Map<String, dynamic>> _requestQueue;

  RawAuthInterceptor(
    this._dio, {
    RawCredentialsManager? credentialsManager,
    AuthTokensManager? tokensManager,
    CookieJar? cookieJar,
    List<Map<String, dynamic>>? requestQueue,
  }) {
    _credentialsManager = credentialsManager ?? RawCredentialsManager();
    _tokensManager = tokensManager ?? AuthTokensManager();
    _cookieJar = cookieJar ?? CookieJar();
    _requestQueue = requestQueue ?? [];
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // If already refreshing, queue the request
      if (_isRefreshing) {
        _requestQueue.add({'options': err.requestOptions, 'handler': handler});
        return;
      }

      _isRefreshing = true;
      try {
        await _refreshSession();
        _isRefreshing = false;
        // Retry the original request
        final response = await _dio.fetch(err.requestOptions);
        handler.resolve(response);
        // Retry queued requests
        for (var queued in _requestQueue) {
          final resp = await _dio.fetch(queued['options'] as RequestOptions);
          (queued['handler'] as ErrorInterceptorHandler).resolve(resp);
        }
        _requestQueue.clear();
      } catch (e) {
        _isRefreshing = false;
        _requestQueue.clear();
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }

  Future<void> _refreshSession() async {
    final credentials = await _credentialsManager.getCredentials();
    final email = credentials['email'];
    final password = credentials['password'];

    if (email == null || password == null) {
      throw Exception('No raw credentials available');
    }

    // _login uses separated Dio instance to avoid interceptor loop
    final response = await _login(email, password);
    // Access token typically in response body
    final newAccess = response.data['access'] as String?;
    if (newAccess != null) {
      await _tokensManager.setAccessToken(newAccess);
    }

    // Get refresh token from response cookies if available
    if (!kIsWeb) {
      final Uri fullUri = _getFullUri(response.requestOptions);
      final List<Cookie> cookies = await _cookieJar.loadForRequest(fullUri);
      final String refreshToken = cookies
          .firstWhere(
            (cookie) => cookie.name == 'refresh_token',
            orElse: () => Cookie('refresh_token', ''),
          )
          .value;

      if (refreshToken.isNotEmpty) {
        await _tokensManager.setRefreshToken(refreshToken);
      }
    }
  }

  Uri _getFullUri(RequestOptions options) {
    final reqBase = options.baseUrl.isNotEmpty ? options.baseUrl : baseUrl;
    final baseUri = Uri.parse(reqBase);
    return baseUri.resolve(options.path);
  }
}
