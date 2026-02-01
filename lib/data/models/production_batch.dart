import 'olive_batch.dart';

/// Production status enum values
enum ProductionStatus {
  planned, // 0
  inProgress, // 1
  completed, // 2
  cancelled, // 3
}

extension ProductionStatusExtension on ProductionStatus {
  int get value => index;

  String get displayName {
    switch (this) {
      case ProductionStatus.planned:
        return 'Planlandı';
      case ProductionStatus.inProgress:
        return 'Devam Ediyor';
      case ProductionStatus.completed:
        return 'Tamamlandı';
      case ProductionStatus.cancelled:
        return 'İptal Edildi';
    }
  }

  static ProductionStatus fromValue(int value) {
    if (value >= 0 && value < ProductionStatus.values.length) {
      return ProductionStatus.values[value];
    }
    return ProductionStatus.planned;
  }
}

/// Production batch model
class ProductionBatch {
  final int id;
  final String productionNumber;
  final DateTime productionDate;
  final double totalOliveKg;
  final double totalOilLiters;
  final double yieldPercentage;
  final int status;
  final String statusDisplayName;
  final String? notes;
  final DateTime createdAt;
  final int itemCount;

  ProductionBatch({
    required this.id,
    required this.productionNumber,
    required this.productionDate,
    required this.totalOliveKg,
    required this.totalOilLiters,
    required this.yieldPercentage,
    required this.status,
    required this.statusDisplayName,
    this.notes,
    required this.createdAt,
    this.itemCount = 0,
  });

  factory ProductionBatch.fromJson(Map<String, dynamic> json) {
    return ProductionBatch(
      id: json['Id'] ?? json['id'] ?? 0,
      productionNumber:
          json['ProductionNumber'] ?? json['productionNumber'] ?? '',
      productionDate: DateTime.tryParse(
              json['ProductionDate'] ?? json['productionDate'] ?? '') ??
          DateTime.now(),
      totalOliveKg:
          (json['TotalOliveKg'] ?? json['totalOliveKg'] ?? 0).toDouble(),
      totalOilLiters:
          (json['TotalOilLiters'] ?? json['totalOilLiters'] ?? 0).toDouble(),
      yieldPercentage:
          (json['YieldPercentage'] ?? json['yieldPercentage'] ?? 0).toDouble(),
      status: json['Status'] ?? json['status'] ?? 0,
      statusDisplayName:
          json['StatusDisplayName'] ?? json['statusDisplayName'] ?? '',
      notes: json['Notes'] ?? json['notes'],
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      itemCount: json['ItemCount'] ?? json['itemCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'ProductionNumber': productionNumber,
      'ProductionDate': productionDate.toIso8601String(),
      'TotalOliveKg': totalOliveKg,
      'TotalOilLiters': totalOilLiters,
      'YieldPercentage': yieldPercentage,
      'Status': status,
      'StatusDisplayName': statusDisplayName,
      'Notes': notes,
      'CreatedAt': createdAt.toIso8601String(),
      'ItemCount': itemCount,
    };
  }

  /// Get status as enum
  ProductionStatus get statusEnum =>
      ProductionStatusExtension.fromValue(status);

  @override
  String toString() => 'ProductionBatch(id: $id, number: $productionNumber)';
}

/// Production batch detail with items
class ProductionBatchDetail extends ProductionBatch {
  final List<ProductionBatchItem> items;

  ProductionBatchDetail({
    required super.id,
    required super.productionNumber,
    required super.productionDate,
    required super.totalOliveKg,
    required super.totalOilLiters,
    required super.yieldPercentage,
    required super.status,
    required super.statusDisplayName,
    super.notes,
    required super.createdAt,
    super.itemCount,
    this.items = const [],
  });

  factory ProductionBatchDetail.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['Items'] ?? json['items'] ?? [];

    return ProductionBatchDetail(
      id: json['Id'] ?? json['id'] ?? 0,
      productionNumber:
          json['ProductionNumber'] ?? json['productionNumber'] ?? '',
      productionDate: DateTime.tryParse(
              json['ProductionDate'] ?? json['productionDate'] ?? '') ??
          DateTime.now(),
      totalOliveKg:
          (json['TotalOliveKg'] ?? json['totalOliveKg'] ?? 0).toDouble(),
      totalOilLiters:
          (json['TotalOilLiters'] ?? json['totalOilLiters'] ?? 0).toDouble(),
      yieldPercentage:
          (json['YieldPercentage'] ?? json['yieldPercentage'] ?? 0).toDouble(),
      status: json['Status'] ?? json['status'] ?? 0,
      statusDisplayName:
          json['StatusDisplayName'] ?? json['statusDisplayName'] ?? '',
      notes: json['Notes'] ?? json['notes'],
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      itemCount: json['ItemCount'] ?? json['itemCount'] ?? 0,
      items: (itemsJson as List)
          .map((i) => ProductionBatchItem.fromJson(i))
          .toList(),
    );
  }
}

/// Daily production report
class DailyProductionReport {
  final DateTime date;
  final int totalProductions;
  final double totalOliveKg;
  final double totalOilLiters;
  final double averageYield;
  final List<ProductionBatch> productions;

  DailyProductionReport({
    required this.date,
    required this.totalProductions,
    required this.totalOliveKg,
    required this.totalOilLiters,
    required this.averageYield,
    this.productions = const [],
  });

  factory DailyProductionReport.fromJson(Map<String, dynamic> json) {
    final productionsJson = json['Productions'] ?? json['productions'] ?? [];

    return DailyProductionReport(
      date: DateTime.tryParse(json['Date'] ?? json['date'] ?? '') ??
          DateTime.now(),
      totalProductions:
          json['TotalProductions'] ?? json['totalProductions'] ?? 0,
      totalOliveKg:
          (json['TotalOliveKg'] ?? json['totalOliveKg'] ?? 0).toDouble(),
      totalOilLiters:
          (json['TotalOilLiters'] ?? json['totalOilLiters'] ?? 0).toDouble(),
      averageYield:
          (json['AverageYield'] ?? json['averageYield'] ?? 0).toDouble(),
      productions: (productionsJson as List)
          .map((p) => ProductionBatch.fromJson(p))
          .toList(),
    );
  }
}
