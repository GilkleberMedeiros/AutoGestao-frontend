// test/services/user_test.dart
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:autogestao_frontend/dtos/user_dto.dart';
import 'package:autogestao_frontend/errors.dart';
import 'package:autogestao_frontend/services/user.dart';

class MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  group('UserService.me', () {
    late MockDio mockDio;
    late UserService userService;

    setUp(() {
      mockDio = MockDio();
      userService = UserService(apiClient: mockDio);
    });

    test('returns UserDto when response is 200', () async {
      const mePath = '/users/auth/me';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: mePath),
        statusCode: 200,
        data: {
          'id': 'user-123',
          'profile_photo': 'https://example.com/avatar.png',
          'name': 'John Doe',
          'email': 'john@example.com',
          'phone': '+5511999999999',
          'is_email_valid': true,
          'is_phone_valid': true,
        },
      );

      when(() => mockDio.get(mePath)).thenAnswer((_) async => response);

      final user = await userService.me();

      expect(user, isA<UserDto>());
      expect(user.id, 'user-123');
      expect(user.profilePhoto, 'https://example.com/avatar.png');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
      expect(user.phone, '+5511999999999');
      expect(user.isEmailValid, true);
      expect(user.isPhoneValid, true);

      verify(() => mockDio.get(mePath)).called(1);
    });

    test('throws UnauthenticatedError when status is 401', () async {
      const mePath = '/users/auth/me';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: mePath),
        statusCode: 401,
        data: {},
      );

      when(() => mockDio.get(mePath)).thenAnswer((_) async => response);

      await expectLater(
        () => userService.me(),
        throwsA(isA<UnauthenticatedError>()),
      );
    });

    test('throws AppError when status is non-200 and non-401', () async {
      const mePath = '/users/auth/me';
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: mePath),
        statusCode: 500,
        data: {},
      );

      when(() => mockDio.get(mePath)).thenAnswer((_) async => response);

      await expectLater(
        () => userService.me(),
        throwsA(isA<AppError>()),
      );
    });
  });
}
