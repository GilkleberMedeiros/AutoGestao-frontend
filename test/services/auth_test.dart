// test/services/auth_test.dart
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:autogestao_frontend/services/auth.dart';

// Mock class for Dio
class MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    // Register fallback values for mocktail to handle 'any()' matchers on custom types.
    registerFallbackValue(RequestOptions(path: ''));
  });

  group('AuthService.login', () {
    late MockDio mockDio;
    late CookieJar cookieJar;
    late AuthService authService;

    late String? wroteAccessTokenValue;
    late String? wroteRefreshTokenValue;

    setUp(() {
      mockDio = MockDio();
      cookieJar = CookieJar();
      wroteAccessTokenValue = null;
      wroteRefreshTokenValue = null;

      authService = AuthService(
        apiClient: mockDio,
        cookieJar: cookieJar,
        accessTokenWriter: (String token) async {
          wroteAccessTokenValue = token;
        },
        refreshTokenWriter: (String token) async {
          wroteRefreshTokenValue = token;
        },
      );
    });

    test('successful login stores access token and calls post', () async {
      // Arrange
      const email = 'user@example.com';
      const password = 'secret';
      const loginPath = '/users/auth/login';

      // Seed the CookieJar with a refresh_token cookie.
      // auth.dart builds the URI from requestOptions.baseUrl (empty in tests) + path,
      // which resolves to "http://localhost/users/auth/login".
      // We match that exact URI when pre-loading cookies.
      await cookieJar.saveFromResponse(
        Uri.parse('http://localhost/users/auth/login'),
        [Cookie('refresh_token', 'refresh-token')],
      );

      final response = Response<dynamic>(
        requestOptions: RequestOptions(
          path: loginPath,
          baseUrl: 'http://localhost',
        ),
        statusCode: 200,
        data: {'access': 'access-token'},
      );

      when(
        () => mockDio.post(loginPath, data: any(named: 'data')),
      ).thenAnswer((_) async => response);

      // Act
      await authService.login(email: email, password: password);

      // Assert tokens were written
      expect(wroteAccessTokenValue, 'access-token');
      expect(wroteRefreshTokenValue, 'refresh-token');

      // Verify post was called with correct args
      verify(
        () => mockDio.post(
          loginPath,
          data: {'email': email, 'password': password},
        ),
      ).called(1);
    });

    test('throws when status is not 200', () async {
      const loginPath = '/users/auth/login';
      final resp = Response<dynamic>(
        requestOptions: RequestOptions(path: loginPath),
        statusCode: 400,
        data: {},
      );
      when(
        () => mockDio.post(loginPath, data: any(named: 'data')),
      ).thenAnswer((_) async => resp);

      await expectLater(
        () => authService.login(email: 'a@b.com', password: 'pwd'),
        throwsException,
      );
    });
  });

  group('AuthService.register', () {
    late MockDio mockDio;
    late AuthService authService;

    setUp(() {
      mockDio = MockDio();
      authService = AuthService(
        apiClient: mockDio,
        // Provide no-op writers so register tests don't touch real storage.
        accessTokenWriter: (_) async {},
        refreshTokenWriter: (_) async {},
      );
    });

    test('successful registration calls post with correct data', () async {
      const name = 'John Doe';
      const email = 'john@example.com';
      const password = 'password123';
      const phone = '555-0100';
      const registerPath = '/users/auth/register';

      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: registerPath),
        statusCode: 201,
        data: {},
      );

      when(
        () => mockDio.post(registerPath, data: any(named: 'data')),
      ).thenAnswer((_) async => response);

      await authService.register(
        name: name,
        email: email,
        password: password,
        phoneNumber: phone,
      );

      verify(
        () => mockDio.post(
          registerPath,
          data: {
            'name': name,
            'email': email,
            'password': password,
            'phone_number': phone,
          },
        ),
      ).called(1);
    });

    test('throws when status is not 201', () async {
      const registerPath = '/users/auth/register';
      final resp = Response<dynamic>(
        requestOptions: RequestOptions(path: registerPath),
        statusCode: 400,
        data: {'message': 'Bad request'},
      );
      when(
        () => mockDio.post(registerPath, data: any(named: 'data')),
      ).thenAnswer((_) async => resp);

      await expectLater(
        () => authService.register(
          name: 'Jane',
          email: 'jane@example.com',
          password: 'pwd',
        ),
        throwsException,
      );
    });
  });

  group('AuthService.logout', () {
    test('clears cookies and writes empty tokens', () async {
      final mockDio = MockDio();
      final cookieJar = CookieJar();

      var accessCleared = false;
      var refreshCleared = false;

      final authService = AuthService(
        apiClient: mockDio,
        cookieJar: cookieJar,
        accessTokenWriter: (String token) async {
          accessCleared = token.isEmpty;
        },
        refreshTokenWriter: (String token) async {
          refreshCleared = token.isEmpty;
        },
      );

      await authService.logout();

      expect(accessCleared, isTrue);
      expect(refreshCleared, isTrue);
    });
  });
}
