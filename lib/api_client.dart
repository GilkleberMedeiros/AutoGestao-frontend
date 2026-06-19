import 'package:flutter_dotenv/flutter_dotenv.dart';
import "package:dio/dio.dart";
import "package:dio_cookie_manager/dio_cookie_manager.dart";
import "package:cookie_jar/cookie_jar.dart";
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final String baseUrl = dotenv.env['API_URL']!;
final CookieJar cookieJar = CookieJar();

// Secure storage instance for tokens
final FlutterSecureStorage _secureStorage = FlutterSecureStorage();

// Helper functions to read/write tokens
Future<String?> _readAccessToken() async =>
    await _secureStorage.read(key: 'access_token');
Future<String?> _readRefreshToken() async =>
    await _secureStorage.read(key: 'refresh_token');
Future<void> writeAccessToken(String token) async =>
    await _secureStorage.write(key: 'access_token', value: token);
Future<void> writeRefreshToken(String token) async =>
    await _secureStorage.write(key: 'refresh_token', value: token);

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
    // Send refresh token via Cookie header
    final response = await refreshDio.get(
      '/users/auth/refresh',
      options: Options(headers: {'Cookie': 'refresh_token=$refreshToken'}),
    );
    // Access token typically in response body
    final newAccess = response.data['access'] as String?;
    if (newAccess != null) {
      await writeAccessToken(newAccess);
    }
  }
}

late final Dio? _clientInstance;

Dio ApiClient({Map<String, dynamic>? headers}) {
  if (_clientInstance != null) return _clientInstance!;

  final dio = Dio(BaseOptions(baseUrl: baseUrl, headers: headers));
  // Add Cookies manager interceptor
  dio.interceptors.add(CookieManager(cookieJar));
  // Add authentication interceptor
  dio.interceptors.add(AuthInterceptor(dio));
  // Logging interceptor
  dio.interceptors.add(
    LogInterceptor(requestHeader: true, requestBody: true, responseBody: true),
  );
  _clientInstance = dio;

  return dio;
}
