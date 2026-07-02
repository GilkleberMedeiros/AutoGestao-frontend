import 'package:flutter_test/flutter_test.dart';
import 'package:autogestao_frontend/dtos/dashboard_fast_views_dto.dart';
import 'package:autogestao_frontend/dtos/dashboard_income_composition_dto.dart';
import 'package:autogestao_frontend/dtos/dashboard_income_history_dto.dart';
import 'package:autogestao_frontend/dtos/dashboard_project_ranking_dto.dart';
import 'package:autogestao_frontend/dtos/project_summary_dto.dart';
import 'package:autogestao_frontend/errors.dart';

void main() {
  group('DashboardFastViewsDto', () {
    test('parses valid payload', () {
      final dto = DashboardFastViewsDto.fromMap({
        'total_gains': 1200,
        'total_costs': '400.5',
        'profitability': 799.5,
      });

      expect(dto.totalGains, 1200);
      expect(dto.totalCosts, 400.5);
      expect(dto.profitability, 799.5);
    });

    test('throws when required field is missing', () {
      expect(
        () => DashboardFastViewsDto.fromMap({
          'total_costs': 20,
          'profitability': 10,
        }),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('ProjectSummaryDto', () {
    test('parses required fields and optional numeric values', () {
      final dto = ProjectSummaryDto.fromMap({
        'id': 'project-1',
        'name': 'Meu Projeto',
        'colortag': '#FFAA00',
        'estimated_cost': '2000.75',
        'actual_cost': 1800,
        'profitability': '300.5',
        'hour_profitability': 25,
      });

      expect(dto.id, 'project-1');
      expect(dto.name, 'Meu Projeto');
      expect(dto.colortag, '#FFAA00');
      expect(dto.estimatedCost, 2000.75);
      expect(dto.actualCost, 1800);
      expect(dto.profitability, 300.5);
      expect(dto.hourProfitability, 25);
    });

    test('throws when id or name is missing', () {
      expect(
        () => ProjectSummaryDto.fromMap({'id': 'project-2'}),
        throwsA(isA<AppError>()),
      );
      expect(
        () => ProjectSummaryDto.fromMap({'name': 'Sem ID'}),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('ProjectRankingDto', () {
    test('parses ranking item', () {
      final dto = ProjectRankingDto.fromMap({
        'project': {'id': 'p1', 'name': 'Projeto 1'},
        'value': '150.0',
      });

      expect(dto.project.id, 'p1');
      expect(dto.project.name, 'Projeto 1');
      expect(dto.value, 150.0);
    });

    test('throws when project object is invalid', () {
      expect(
        () => ProjectRankingDto.fromMap({'project': 'invalid', 'value': 10}),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('IncomeProjectsCompositionResDto', () {
    test('parses composition response', () {
      final dto = IncomeProjectsCompositionResDto.fromMap({
        'composition': [
          {
            'project': {'id': 'p1', 'name': 'Projeto A'},
            'profit': 160,
            'percentage': 40,
          },
          {
            'project': {'id': 'p2', 'name': 'Projeto B'},
            'profit': '240.5',
            'percentage': '60',
          },
        ],
        'total_profitability': 400.5,
      });

      expect(dto.composition.length, 2);
      expect(dto.composition[0].project.name, 'Projeto A');
      expect(dto.composition[1].profit, 240.5);
      expect(dto.totalProfitability, 400.5);
    });

    test('throws when composition list is missing', () {
      expect(
        () => IncomeProjectsCompositionResDto.fromMap({
          'total_profitability': 100,
        }),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('IncomeHistoryPointDto', () {
    test('parses valid history point', () {
      final dto = IncomeHistoryPointDto.fromMap({
        'date': '2026-07-01',
        'profit': '85.75',
      });

      expect(dto.date, '2026-07-01');
      expect(dto.profit, 85.75);
    });

    test('throws when date is missing', () {
      expect(
        () => IncomeHistoryPointDto.fromMap({'profit': 10}),
        throwsA(isA<AppError>()),
      );
    });
  });
}
