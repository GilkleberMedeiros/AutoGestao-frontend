import 'package:flutter_dotenv/flutter_dotenv.dart';
import "package:dio/dio.dart";
import "package:dio_cookie_manager/dio_cookie_manager.dart";
import "package:cookie_jar/cookie_jar.dart";
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final String baseUrl = dotenv.env['BASE_URL']!;

// CookieJar for storing cookies on mobile (not web)
final CookieJar? cookieJar = kIsWeb ? null : CookieJar();

final FlutterSecureStorage _storage = FlutterSecureStorage();

// Helper functions to read/write on storage
Future<String?> _readFromStorage(String key) async {
  return await _storage.read(key: key);
}

Future<void> _writeToStorage(String key, String value) async {
  await _storage.write(key: key, value: value);
}

// Helper functions to read/write tokens
Future<String?> _readAccessToken() async {
  final token = await _readFromStorage("access_token");
  return token;
}

Future<String?> _readRefreshToken() async {
  final token = await _readFromStorage("refresh_token");
  return token;
}

Future<void> writeAccessToken(String token) async {
  await _writeToStorage("access_token", token);
}

Future<void> writeRefreshToken(String token) async {
  await _writeToStorage("refresh_token", token);
}

// Auth interceptor handling token injection and refresh
class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  bool _isRefreshing = false;
  final List<Map<String, dynamic>> _requestQueue = [];

  AuthInterceptor(this._dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _readAccessToken();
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
        handler.reject(err);
      }
    } else {
      handler.next(err);
    }
  }

  Future<void> _refreshAccessToken() async {
    final refreshToken = await _readRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }
    // Separate Dio instance to avoid interceptor loop
    final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
    if (kIsWeb) {
      refreshDio.options.extra['withCredentials'] = true;
    }
    // Send refresh token via Cookie header
    final response = await refreshDio.get(
      '/users/auth/refresh',
      options: kIsWeb
          ? null
          : Options(headers: {'Cookie': 'refresh_token=$refreshToken'}),
    );
    // Access token typically in response body
    final newAccess = response.data['access'] as String?;
    if (newAccess != null) {
      await writeAccessToken(newAccess);
    }
  }
}

Dio ApiClient({Map<String, dynamic>? headers}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: headers,
      validateStatus: (status) =>
          true, // Handle status codes manually in services
    ),
  );
  if (kIsWeb) {
    dio.options.extra['withCredentials'] = true;
  }
  // Add Cookies manager interceptor if not on Web
  if (!kIsWeb && cookieJar != null) {
    dio.interceptors.add(CookieManager(cookieJar!));
  }
  // Add authentication interceptor
  dio.interceptors.add(AuthInterceptor(dio));
  // Logging interceptor
  dio.interceptors.add(
    LogInterceptor(requestHeader: true, requestBody: true, responseBody: true),
  );

  return dio;
}
