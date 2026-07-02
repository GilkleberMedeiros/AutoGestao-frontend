import '../errors.dart';
import 'project_summary_dto.dart';

/// DTO for a project ranking item returned by the dashboard.
class ProjectRankingDto {
  final ProjectSummaryDto project;
  final double value;

  const ProjectRankingDto._({required this.project, required this.value});

  factory ProjectRankingDto.fromMap(Map<String, dynamic> map) {
    final projectMap = map['project'];
    if (projectMap is! Map<String, dynamic>) {
      throw AppError('O campo "project" do ranking é obrigatório.');
    }

    return ProjectRankingDto._(
      project: ProjectSummaryDto.fromMap(projectMap),
      value: _normalizeDouble(map['value'], 'value'),
    );
  }
}

/// DTO that groups the project ranking categories returned by the dashboard.
class ProjectsRankingsResDto {
  final List<ProjectRankingDto> totalGain;
  final List<ProjectRankingDto> totalCost;
  final List<ProjectRankingDto> profitability;
  final List<ProjectRankingDto> hourProfitability;

  const ProjectsRankingsResDto._({
    required this.totalGain,
    required this.totalCost,
    required this.profitability,
    required this.hourProfitability,
  });

  factory ProjectsRankingsResDto.fromMap(Map<String, dynamic> map) {
    return ProjectsRankingsResDto._(
      totalGain: _parseRankingList(map['total_gain'], 'total_gain'),
      totalCost: _parseRankingList(map['total_cost'], 'total_cost'),
      profitability: _parseRankingList(map['profitability'], 'profitability'),
      hourProfitability: _parseRankingList(
        map['hour_profitability'],
        'hour_profitability',
      ),
    );
  }
}

List<ProjectRankingDto> _parseRankingList(Object? value, String fieldName) {
  if (value is! List) {
    throw AppError(
      'O campo "$fieldName" do ranking é inválido ou está ausente.',
    );
  }

  return value.map((item) {
    if (item is Map<String, dynamic>) {
      return ProjectRankingDto.fromMap(item);
    }
    throw AppError('O campo "$fieldName" deve conter uma lista de objetos.');
  }).toList();
}

double _normalizeDouble(Object? value, String fieldName) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String && value.isNotEmpty) {
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed != null) return parsed;
  }
  throw AppError('O campo "$fieldName" do ranking é inválido ou está ausente.');
}
