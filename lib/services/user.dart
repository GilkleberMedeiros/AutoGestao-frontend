import "package:dio/dio.dart" show Dio;

import "../api_client/api_client.dart" show ApiClient;
import "../errors.dart";
import "../dtos/user_dto.dart";

class UserService {
  late final Dio _apiClient;

  UserService({Dio? apiClient}) {
    _apiClient =
        apiClient ??
        ApiClient(
          headers: {
            "Content-Type": "application/json",
            "Accept": "application/json",
          },
        );
  }

  Future<UserDto> me() async {
    final response = await _apiClient.get('/users/auth/me');

    if (response.statusCode == 401) {
      throw UnauthenticatedError('Usuário não autenticado, tente fazer login.');
    }

    if (response.statusCode != 200) {
      throw AppError(
        'Não foi possível obter os dados do usuário devido à um erro inesperado.',
      );
    }

    return UserDto.fromMap(response.data);
  }
}
