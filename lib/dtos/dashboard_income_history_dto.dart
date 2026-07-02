import '../errors.dart';

/// DTO for a single point in the dashboard income history timeline.
class IncomeHistoryPointDto {
  final String date;
  final double profit;

  const IncomeHistoryPointDto._({required this.date, required this.profit});

  factory IncomeHistoryPointDto.fromMap(Map<String, dynamic> map) {
    final rawDate = map['date'];
    if (rawDate is! String || rawDate.isEmpty) {
      throw AppError('O campo "date" do histórico de renda é obrigatório.');
    }

    return IncomeHistoryPointDto._(
      date: rawDate,
      profit: _normalizeDouble(map['profit'], 'profit'),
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
    'O campo "$fieldName" do histórico de renda é inválido ou está ausente.',
  );
}
