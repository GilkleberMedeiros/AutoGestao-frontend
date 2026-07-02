import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:autogestao_frontend/services/dashboard.dart';
import 'package:autogestao_frontend/errors.dart';

class MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  group('DashboardService', () {
    late MockDio mockDio;
    late DashboardService dashboardService;

    setUp(() {
      mockDio = MockDio();
      dashboardService = DashboardService(apiClient: mockDio);
    });

    test('getDashboard parses route response successfully', () async {
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: '/finances/dashboard'),
        statusCode: 200,
        data: {
          'projects_fast_views': {
            'total_gains': 1000,
            'total_costs': 400,
            'profitability': 600,
          },
          'projects_rankings': {
            'total_gain': [
              {
                'project': {'id': 'p1', 'name': 'Projeto 1'},
                'value': 250,
              },
            ],
            'total_cost': [],
            'profitability': [],
            'hour_profitability': [],
          },
          'income_projects_composition': {
            'composition': [],
            'total_profitability': 600,
          },
          'income_history': [
            {'date': '2026-07-01', 'profit': 100},
          ],
        },
      );

      when(
        () => mockDio.get('/finances/dashboard', queryParameters: null),
      ).thenAnswer((_) async => response);

      final result = await dashboardService.getDashboard();

      expect(result.projectsFastViews, isNotNull);
      expect(result.projectsFastViews!.totalGains, 1000);
      expect(result.projectsRankings, isNotNull);
      expect(result.incomeHistory, isNotNull);
      expect(result.incomeHistory!.first.profit, 100);
      verify(
        () => mockDio.get('/finances/dashboard', queryParameters: null),
      ).called(1);
    });

    test('getFastViews throws UnauthenticatedError on 401', () async {
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: '/finances/dashboard/fast-views'),
        statusCode: 401,
        data: {},
      );

      when(
        () => mockDio.get(
          '/finances/dashboard/fast-views',
          queryParameters: null,
        ),
      ).thenAnswer((_) async => response);

      await expectLater(
        () => dashboardService.getFastViews(),
        throwsA(isA<UnauthenticatedError>()),
      );
    });

    test(
      'getIncomeHistory throws AppError for invalid response type',
      () async {
        final response = Response<dynamic>(
          requestOptions: RequestOptions(
            path: '/finances/dashboard/income-history',
          ),
          statusCode: 200,
          data: {'invalid': 'payload'},
        );

        when(
          () => mockDio.get(
            '/finances/dashboard/income-history',
            queryParameters: null,
          ),
        ).thenAnswer((_) async => response);

        await expectLater(
          () => dashboardService.getIncomeHistory(),
          throwsA(isA<AppError>()),
        );
      },
    );
  });
}
