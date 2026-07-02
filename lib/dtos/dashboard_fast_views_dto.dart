import '../errors.dart';

/// DTO for dashboard summary totals such as gains, costs, and profitability.
class DashboardFastViewsDto {
  final double totalGains;
  final double totalCosts;
  final double profitability;

  const DashboardFastViewsDto._({
    required this.totalGains,
    required this.totalCosts,
    required this.profitability,
  });

  factory DashboardFastViewsDto.fromMap(Map<String, dynamic> map) {
    return DashboardFastViewsDto._(
      totalGains: _normalizeDouble(map['total_gains'], 'total_gains'),
      totalCosts: _normalizeDouble(map['total_costs'], 'total_costs'),
      profitability: _normalizeDouble(map['profitability'], 'profitability'),
    );
  }
}

double _normalizeDouble(Object? value, String fieldName) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String && value.isNotEmpty) {
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed != null) return parsed;
  }
  throw AppError(
    'O campo "$fieldName" do dashboard é inválido ou está ausente.',
  );
}
