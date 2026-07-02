import '../errors.dart';

/// DTO for basic project information returned by the dashboard endpoints.
class ProjectSummaryDto {
  final String id;
  final String name;
  final String? colortag;
  final double? estimatedCost;
  final double? actualCost;
  final double? profitability;
  final double? hourProfitability;

  const ProjectSummaryDto._({
    required this.id,
    required this.name,
    this.colortag,
    this.estimatedCost,
    this.actualCost,
    this.profitability,
    this.hourProfitability,
  });

  factory ProjectSummaryDto.fromMap(Map<String, dynamic> map) {
    return ProjectSummaryDto._(
      id: _normalizeString(map['id'], 'id'),
      name: _normalizeString(map['name'], 'name'),
      colortag: map['colortag'] as String?,
      estimatedCost: _normalizeDoubleOrNull(map['estimated_cost']),
      actualCost: _normalizeDoubleOrNull(map['actual_cost']),
      profitability: _normalizeDoubleOrNull(map['profitability']),
      hourProfitability: _normalizeDoubleOrNull(map['hour_profitability']),
    );
  }
}

String _normalizeString(Object? value, String fieldName) {
  if (value is String && value.isNotEmpty) {
    return value;
  }
  throw AppError('O campo "$fieldName" do projeto é obrigatório.');
}

double? _normalizeDoubleOrNull(Object? value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String && value.isNotEmpty) {
    return double.tryParse(value.replaceAll(',', '.'));
  }
  return null;
}
