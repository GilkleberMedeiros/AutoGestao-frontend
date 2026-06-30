// test/services/auth_test.dart
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:autogestao_frontend/services/auth.dart';
import 'package:autogestao_frontend/errors.dart';
import 'package:autogestao_frontend/raw_credentials.dart';

// Mock classes for Dio and RawCredentialsManager
class MockDio extends Mock implements Dio {}

class MockRawCredentialsManager extends Mock implements RawCredentialsManager {}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Register fallback values for mocktail to handle 'any()' matchers on custom types.
    registerFallbackValue(RequestOptions(path: ''));
  });

  group('AuthService.login', () {
    late MockDio mockDio;
    late CookieJar cookieJar;
    late MockRawCredentialsManager mockCredentialsManager;
    late AuthService authService;

    late String? wroteAccessTokenValue;
    late String? wroteRefreshTokenValue;

    setUp(() {
      mockDio = MockDio();
      cookieJar = CookieJar();
      mockCredentialsManager = MockRawCredentialsManager();
      wroteAccessTokenValue = null;
      wroteRefreshTokenValue = null;

      when(
        () => mockCredentialsManager.deleteCredentials(),
      ).thenAnswer((_) async {});
      when(
        () => mockCredentialsManager.setCredentials(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      authService = AuthService(
        apiClient: mockDio,
        cookieJar: cookieJar,
        accessTokenWriter: (String token) async {
          wroteAccessTokenValue = token;
        },
        refreshTokenWriter: (String token) async {
          wroteRefreshTokenValue = token;
        },
        credentialsManager: mockCredentialsManager,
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

    test('throws InvalidCredentialsError when status is 400', () async {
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
        throwsA(isA<InvalidCredentialsError>()),
      );
    });

    test('throws AppError when status is non-200 non-400', () async {
      const loginPath = '/users/auth/login';
      final resp = Response<dynamic>(
        requestOptions: RequestOptions(path: loginPath),
        statusCode: 500,
        data: {},
      );
      when(
        () => mockDio.post(loginPath, data: any(named: 'data')),
      ).thenAnswer((_) async => resp);

      await expectLater(
        () => authService.login(email: 'x@y.com', password: 'pwd'),
        throwsA(isA<AppError>()),
      );
    });

    test(
      'throws AuthTokensNotFoundError when access token is missing',
      () async {
        const email = 'user2@example.com';
        const password = 'secret';
        const loginPath = '/users/auth/login';

        final response = Response<dynamic>(
          requestOptions: RequestOptions(
            path: loginPath,
            baseUrl: 'http://localhost',
          ),
          statusCode: 200,
          data: {'access': ''},
        );

        when(
          () => mockDio.post(loginPath, data: any(named: 'data')),
        ).thenAnswer((_) async => response);

        await expectLater(
          () => authService.login(email: email, password: password),
          throwsA(isA<AuthTokensNotFoundError>()),
        );
      },
    );
  });

  group('AuthService.register', () {
    late MockDio mockDio;
    late MockRawCredentialsManager mockCredentialsManager;
    late AuthService authService;

    setUp(() {
      mockDio = MockDio();
      mockCredentialsManager = MockRawCredentialsManager();
      when(
        () => mockCredentialsManager.deleteCredentials(),
      ).thenAnswer((_) async {});
      when(
        () => mockCredentialsManager.setCredentials(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      authService = AuthService(
        apiClient: mockDio,
        credentialsManager: mockCredentialsManager,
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

    test('throws UserAlreadyCreatedError when status is 400', () async {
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
        throwsA(isA<UserAlreadyCreatedError>()),
      );
    });

    test('throws AppError when status is non-201 non-400', () async {
      const registerPath = '/users/auth/register';
      final resp = Response<dynamic>(
        requestOptions: RequestOptions(path: registerPath),
        statusCode: 500,
        data: {'message': 'Server error'},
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
        throwsA(isA<AppError>()),
      );
    });
  });

  group('AuthService.logout', () {
    test(
      'clears cookies, writes empty tokens, and deletes stored credentials',
      () async {
        final mockDio = MockDio();
        final cookieJar = CookieJar();
        final mockCredentialsManager = MockRawCredentialsManager();

        when(
          () => mockCredentialsManager.deleteCredentials(),
        ).thenAnswer((_) async {});

        var accessCleared = false;
        var refreshCleared = false;

        final authService = AuthService(
          apiClient: mockDio,
          cookieJar: cookieJar,
          credentialsManager: mockCredentialsManager,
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
        verify(() => mockCredentialsManager.deleteCredentials()).called(1);
      },
    );
  });

  group('AuthService.requestEmailValidation', () {
    late MockDio mockDio;
    late MockRawCredentialsManager mockCredentialsManager;
    late AuthService authService;

    setUp(() {
      mockDio = MockDio();
      mockCredentialsManager = MockRawCredentialsManager();
      when(
        () => mockCredentialsManager.deleteCredentials(),
      ).thenAnswer((_) async {});
      when(
        () => mockCredentialsManager.setCredentials(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      authService = AuthService(
        apiClient: mockDio,
        credentialsManager: mockCredentialsManager,
        accessTokenWriter: (_) async {},
        refreshTokenWriter: (_) async {},
      );
    });

    test('successful request calls post and completes', () async {
      const path = '/users/validate/request-validation/email';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: {},
      );

      when(() => mockDio.post(path)).thenAnswer((_) async => response);

      await authService.requestEmailValidation();

      verify(() => mockDio.post(path)).called(1);
    });

    test('throws UnauthenticatedError when status is 401', () async {
      const path = '/users/validate/request-validation/email';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 401,
        data: {},
      );

      when(() => mockDio.post(path)).thenAnswer((_) async => response);

      await expectLater(
        () => authService.requestEmailValidation(),
        throwsA(isA<UnauthenticatedError>()),
      );
    });

    test('throws ServerError when status is 500', () async {
      const path = '/users/validate/request-validation/email';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 500,
        data: {},
      );

      when(() => mockDio.post(path)).thenAnswer((_) async => response);

      await expectLater(
        () => authService.requestEmailValidation(),
        throwsA(isA<ServerError>()),
      );
    });

    test('throws AppError when status is non-200 non-401 non-500', () async {
      const path = '/users/validate/request-validation/email';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 403,
        data: {},
      );

      when(() => mockDio.post(path)).thenAnswer((_) async => response);

      await expectLater(
        () => authService.requestEmailValidation(),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('AuthService.validateEmail', () {
    late MockDio mockDio;
    late MockRawCredentialsManager mockCredentialsManager;
    late AuthService authService;

    setUp(() {
      mockDio = MockDio();
      mockCredentialsManager = MockRawCredentialsManager();
      when(
        () => mockCredentialsManager.deleteCredentials(),
      ).thenAnswer((_) async {});
      when(
        () => mockCredentialsManager.setCredentials(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      authService = AuthService(
        apiClient: mockDio,
        credentialsManager: mockCredentialsManager,
        accessTokenWriter: (_) async {},
        refreshTokenWriter: (_) async {},
      );
    });

    test('successful validation calls post with code', () async {
      const code = '123456';
      const path = '/users/validate/email/$code';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: {},
      );

      when(
        () => mockDio.post(path, data: {'code': code}),
      ).thenAnswer((_) async => response);

      await authService.validateEmail(code: code);

      verify(() => mockDio.post(path, data: {'code': code})).called(1);
    });

    test('throws InvalidValidationCodeError when status is 400', () async {
      const code = 'invalid';
      const path = '/users/validate/email/$code';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 400,
        data: {},
      );

      when(
        () => mockDio.post(path, data: {'code': code}),
      ).thenAnswer((_) async => response);

      await expectLater(
        () => authService.validateEmail(code: code),
        throwsA(isA<InvalidValidationCodeError>()),
      );
    });

    test('throws UnauthenticatedError when status is 401', () async {
      const code = '123456';
      const path = '/users/validate/email/$code';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 401,
        data: {},
      );

      when(
        () => mockDio.post(path, data: {'code': code}),
      ).thenAnswer((_) async => response);

      await expectLater(
        () => authService.validateEmail(code: code),
        throwsA(isA<UnauthenticatedError>()),
      );
    });

    test('throws ServerError when status is 500', () async {
      const code = '123456';
      const path = '/users/validate/email/$code';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 500,
        data: {},
      );

      when(
        () => mockDio.post(path, data: {'code': code}),
      ).thenAnswer((_) async => response);

      await expectLater(
        () => authService.validateEmail(code: code),
        throwsA(isA<ServerError>()),
      );
    });

    test(
      'throws AppError when status is non-200 non-error-specific code',
      () async {
        const code = '123456';
        const path = '/users/validate/email/$code';
        final response = Response<dynamic>(
          requestOptions: RequestOptions(path: path),
          statusCode: 422,
          data: {},
        );

        when(
          () => mockDio.post(path, data: {'code': code}),
        ).thenAnswer((_) async => response);

        await expectLater(
          () => authService.validateEmail(code: code),
          throwsA(isA<AppError>()),
        );
      },
    );
  });
}
