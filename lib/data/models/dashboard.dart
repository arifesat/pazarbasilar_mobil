import 'olive_batch.dart';
import 'production_batch.dart';

/// Dashboard data model
class Dashboard {
  // Customer stats
  final int totalCustomers;

  // Batch stats
  final int totalBatchesWaiting;
  final int totalBatchesInProduction;
  final int totalBatchesReadyForDelivery;

  // Today's stats
  final double todayOliveKg;
  final double todayOilLiters;
  final double todayAverageYield;

  // Weekly stats
  final double weekOliveKg;
  final double weekOilLiters;

  // Monthly stats
  final double monthOliveKg;
  final double monthOilLiters;

  // Facility earnings
  final double totalFacilityOilLiters;
  final double totalCashEarned;

  // Recent data
  final List<OliveBatch> recentBatches;
  final List<ProductionBatch> todayProductions;

  Dashboard({
    required this.totalCustomers,
    required this.totalBatchesWaiting,
    required this.totalBatchesInProduction,
    required this.totalBatchesReadyForDelivery,
    required this.todayOliveKg,
    required this.todayOilLiters,
    required this.todayAverageYield,
    required this.weekOliveKg,
    required this.weekOilLiters,
    required this.monthOliveKg,
    required this.monthOilLiters,
    required this.totalFacilityOilLiters,
    required this.totalCashEarned,
    this.recentBatches = const [],
    this.todayProductions = const [],
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    final batchesJson = json['RecentBatches'] ?? json['recentBatches'] ?? [];
    final productionsJson =
        json['TodayProductions'] ?? json['todayProductions'] ?? [];

    return Dashboard(
      totalCustomers: json['TotalCustomers'] ?? json['totalCustomers'] ?? 0,
      totalBatchesWaiting:
          json['TotalBatchesWaiting'] ?? json['totalBatchesWaiting'] ?? 0,
      totalBatchesInProduction: json['TotalBatchesInProduction'] ??
          json['totalBatchesInProduction'] ??
          0,
      totalBatchesReadyForDelivery: json['TotalBatchesReadyForDelivery'] ??
          json['totalBatchesReadyForDelivery'] ??
          0,
      todayOliveKg:
          (json['TodayOliveKg'] ?? json['todayOliveKg'] ?? 0).toDouble(),
      todayOilLiters:
          (json['TodayOilLiters'] ?? json['todayOilLiters'] ?? 0).toDouble(),
      todayAverageYield:
          (json['TodayAverageYield'] ?? json['todayAverageYield'] ?? 0)
              .toDouble(),
      weekOliveKg: (json['WeekOliveKg'] ?? json['weekOliveKg'] ?? 0).toDouble(),
      weekOilLiters:
          (json['WeekOilLiters'] ?? json['weekOilLiters'] ?? 0).toDouble(),
      monthOliveKg:
          (json['MonthOliveKg'] ?? json['monthOliveKg'] ?? 0).toDouble(),
      monthOilLiters:
          (json['MonthOilLiters'] ?? json['monthOilLiters'] ?? 0).toDouble(),
      totalFacilityOilLiters:
          (json['TotalFacilityOilLiters'] ?? json['totalFacilityOilLiters'] ?? 0)
              .toDouble(),
      totalCashEarned:
          (json['TotalCashEarned'] ?? json['totalCashEarned'] ?? 0).toDouble(),
      recentBatches:
          (batchesJson as List).map((b) => OliveBatch.fromJson(b)).toList(),
      todayProductions: (productionsJson as List)
          .map((p) => ProductionBatch.fromJson(p))
          .toList(),
    );
  }

  /// Get total pending batches count
  int get totalPendingBatches =>
      totalBatchesWaiting +
      totalBatchesInProduction +
      totalBatchesReadyForDelivery;

  @override
  String toString() =>
      'Dashboard(waiting: $totalBatchesWaiting, inProduction: $totalBatchesInProduction)';
}
