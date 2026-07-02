import 'package:dio/dio.dart';

import "../api_client/api_client.dart" show ApiClient;
import '../dtos/dashboard_fast_views_dto.dart';
import '../dtos/dashboard_income_composition_dto.dart';
import '../dtos/dashboard_income_history_dto.dart';
import '../dtos/dashboard_project_ranking_dto.dart';
import '../errors.dart';

class DashboardService {
  late final Dio _apiClient;

  DashboardService({Dio? apiClient}) {
    _apiClient =
        apiClient ??
        ApiClient(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        );
  }

  Future<DashboardRouteDto> getDashboard({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _get('/finances/dashboard', queryParameters);
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw AppError('Resposta de dashboard inválida.');
    }
    return DashboardRouteDto.fromMap(data);
  }

  Future<DashboardFastViewsDto> getFastViews({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _get(
      '/finances/dashboard/fast-views',
      queryParameters,
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw AppError('Resposta de fast views inválida.');
    }
    return DashboardFastViewsDto.fromMap(data);
  }

  Future<ProjectsRankingsResDto> getProjectsRankings({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _get(
      '/finances/dashboard/projects-rankings',
      queryParameters,
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw AppError('Resposta de rankings de projetos inválida.');
    }
    return ProjectsRankingsResDto.fromMap(data);
  }

  Future<IncomeProjectsCompositionResDto> getIncomeProjectsComposition({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _get(
      '/finances/dashboard/income-projects-composition',
      queryParameters,
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw AppError('Resposta de composição de renda inválida.');
    }
    return IncomeProjectsCompositionResDto.fromMap(data);
  }

  Future<List<IncomeHistoryPointDto>> getIncomeHistory({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _get(
      '/finances/dashboard/income-history',
      queryParameters,
    );
    final data = response.data;
    if (data is! List) {
      throw AppError('Resposta de histórico de renda inválida.');
    }
    return data.map((item) {
      if (item is Map<String, dynamic>) {
        return IncomeHistoryPointDto.fromMap(item);
      }
      throw AppError('Cada item do histórico de renda deve ser um objeto.');
    }).toList();
  }

  Future<Response<dynamic>> _get(
    String path,
    Map<String, dynamic>? queryParameters,
  ) async {
    final response = await _apiClient.get(
      path,
      queryParameters: queryParameters,
    );
    if (response.statusCode == 401) {
      throw UnauthenticatedError(
        'Usuário não autenticado, tente fazer login novamente.',
      );
    }
    if (response.statusCode != 200) {
      throw AppError('Não foi possível carregar os dados do dashboard.');
    }
    return response;
  }
}

class DashboardRouteDto {
  final DashboardFastViewsDto? projectsFastViews;
  final ProjectsRankingsResDto? projectsRankings;
  final IncomeProjectsCompositionResDto? incomeProjectsComposition;
  final List<IncomeHistoryPointDto>? incomeHistory;

  const DashboardRouteDto({
    this.projectsFastViews,
    this.projectsRankings,
    this.incomeProjectsComposition,
    this.incomeHistory,
  });

  factory DashboardRouteDto.fromMap(Map<String, dynamic> map) {
    return DashboardRouteDto(
      projectsFastViews: map['projects_fast_views'] is Map<String, dynamic>
          ? DashboardFastViewsDto.fromMap(
              map['projects_fast_views'] as Map<String, dynamic>,
            )
          : null,
      projectsRankings: map['projects_rankings'] is Map<String, dynamic>
          ? ProjectsRankingsResDto.fromMap(
              map['projects_rankings'] as Map<String, dynamic>,
            )
          : null,
      incomeProjectsComposition:
          map['income_projects_composition'] is Map<String, dynamic>
          ? IncomeProjectsCompositionResDto.fromMap(
              map['income_projects_composition'] as Map<String, dynamic>,
            )
          : null,
      incomeHistory: map['income_history'] is List
          ? (map['income_history'] as List).map((item) {
              if (item is Map<String, dynamic>) {
                return IncomeHistoryPointDto.fromMap(item);
              }
              throw AppError(
                'Cada item do histórico de renda deve ser um objeto.',
              );
            }).toList()
          : null,
    );
  }
}
