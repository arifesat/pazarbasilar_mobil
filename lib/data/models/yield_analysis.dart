/// Backend YieldAnalysisDto + YieldByDateDto mirror.
/// Endpoint: GET /api/reports/yield-analysis?startDate=&endDate=
class YieldAnalysis {
  final DateTime? startDate;
  final DateTime? endDate;
  final double averageYield;
  final double minYield;
  final double maxYield;
  final double totalOliveKg;
  final double totalOilLiters;
  final int totalProductions;
  final List<YieldByDate> yieldByDate;

  const YieldAnalysis({
    required this.startDate,
    required this.endDate,
    required this.averageYield,
    required this.minYield,
    required this.maxYield,
    required this.totalOliveKg,
    required this.totalOilLiters,
    required this.totalProductions,
    required this.yieldByDate,
  });

  factory YieldAnalysis.fromJson(Map<String, dynamic> json) {
    final list = (json['YieldByDate'] ?? json['yieldByDate'] ?? const []) as List;
    return YieldAnalysis(
      startDate: _parseDate(json['StartDate'] ?? json['startDate']),
      endDate: _parseDate(json['EndDate'] ?? json['endDate']),
      averageYield: _toDouble(json['AverageYield'] ?? json['averageYield']),
      minYield: _toDouble(json['MinYield'] ?? json['minYield']),
      maxYield: _toDouble(json['MaxYield'] ?? json['maxYield']),
      totalOliveKg: _toDouble(json['TotalOliveKg'] ?? json['totalOliveKg']),
      totalOilLiters: _toDouble(json['TotalOilLiters'] ?? json['totalOilLiters']),
      totalProductions: (json['TotalProductions'] ?? json['totalProductions'] ?? 0) as int,
      yieldByDate: list.map((j) => YieldByDate.fromJson(j as Map<String, dynamic>)).toList(),
    );
  }

  static DateTime? _parseDate(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());

  static double _toDouble(dynamic v) =>
      v == null ? 0.0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0);
}

class YieldByDate {
  final DateTime date;
  final double oliveKg;
  final double oilLiters;
  final double yieldPct;

  const YieldByDate({
    required this.date,
    required this.oliveKg,
    required this.oilLiters,
    required this.yieldPct,
  });

  factory YieldByDate.fromJson(Map<String, dynamic> json) => YieldByDate(
        date: DateTime.parse((json['Date'] ?? json['date']).toString()),
        oliveKg: YieldAnalysis._toDouble(json['OliveKg'] ?? json['oliveKg']),
        oilLiters: YieldAnalysis._toDouble(json['OilLiters'] ?? json['oilLiters']),
        yieldPct: YieldAnalysis._toDouble(json['Yield'] ?? json['yield']),
      );
}
