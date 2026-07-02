import 'package:flutter_dotenv/flutter_dotenv.dart';
import "package:dio/dio.dart";
import "package:dio_cookie_manager/dio_cookie_manager.dart";
import "package:cookie_jar/cookie_jar.dart";
import 'package:flutter/foundation.dart' show kIsWeb;

import "interceptors.dart";

final String baseUrl = dotenv.env['BASE_URL']!;

// CookieJar for storing cookies on mobile (not web)
final CookieJar? cookieJar = kIsWeb ? null : CookieJar();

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
  // Add authentication interceptors
  // Calls RawAuthInterceptor last on responses and errors to handle raw auth (login with email, password).
  dio.interceptors.add(RawAuthInterceptor(dio));
  // Calls AuthInterceptor first on responses and errors to handle tokens.
  dio.interceptors.add(AuthInterceptor(dio));
  // Logging interceptor
  dio.interceptors.add(
    LogInterceptor(requestHeader: true, requestBody: true, responseBody: true),
  );

  return dio;
}
