import '../errors.dart';
import 'project_summary_dto.dart';

/// DTO for a project contribution item in income composition.
class IncomeProjectCompositionDto {
  final ProjectSummaryDto project;
  final double profit;
  final double percentage;

  const IncomeProjectCompositionDto._({
    required this.project,
    required this.profit,
    required this.percentage,
  });

  factory IncomeProjectCompositionDto.fromMap(Map<String, dynamic> map) {
    final projectMap = map['project'];
    if (projectMap is! Map<String, dynamic>) {
      throw AppError('O campo "project" da composição de renda é obrigatório.');
    }

    return IncomeProjectCompositionDto._(
      project: ProjectSummaryDto.fromMap(projectMap),
      profit: _normalizeDouble(map['profit'], 'profit'),
      percentage: _normalizeDouble(map['percentage'], 'percentage'),
    );
  }
}

/// DTO for income composition data returned by the dashboard.
class IncomeProjectsCompositionResDto {
  final List<IncomeProjectCompositionDto> composition;
  final double totalProfitability;

  const IncomeProjectsCompositionResDto._({
    required this.composition,
    required this.totalProfitability,
  });

  factory IncomeProjectsCompositionResDto.fromMap(Map<String, dynamic> map) {
    return IncomeProjectsCompositionResDto._(
      composition: _parseCompositionList(map['composition']),
      totalProfitability: _normalizeDouble(
        map['total_profitability'],
        'total_profitability',
      ),
    );
  }
}

List<IncomeProjectCompositionDto> _parseCompositionList(Object? value) {
  if (value is! List) {
    throw AppError(
      'O campo "composition" da composição de renda é inválido ou está ausente.',
    );
  }

  return value.map((item) {
    if (item is Map<String, dynamic>) {
      return IncomeProjectCompositionDto.fromMap(item);
    }
    throw AppError('O campo "composition" deve conter uma lista de objetos.');
  }).toList();
}

double _normalizeDouble(Object? value, String fieldName) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String && value.isNotEmpty) {
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed != null) return parsed;
  }
  throw AppError(
    'O campo "$fieldName" da composição de renda é inválido ou está ausente.',
  );
}
