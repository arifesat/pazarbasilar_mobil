import 'payment.dart';

/// Olive batch status enum values
enum OliveBatchStatus {
  waiting, // 0
  inProduction, // 1
  completed, // 2
  readyForDelivery, // 3
  delivered, // 4
  cancelled, // 5
}

extension OliveBatchStatusExtension on OliveBatchStatus {
  int get value => index;

  String get displayName {
    switch (this) {
      case OliveBatchStatus.waiting:
        return 'Bekliyor';
      case OliveBatchStatus.inProduction:
        return 'Üretimde';
      case OliveBatchStatus.completed:
        return 'Tamamlandı';
      case OliveBatchStatus.readyForDelivery:
        return 'Teslime Hazır';
      case OliveBatchStatus.delivered:
        return 'Teslim Edildi';
      case OliveBatchStatus.cancelled:
        return 'İptal Edildi';
    }
  }

  static OliveBatchStatus fromValue(int value) {
    if (value >= 0 && value < OliveBatchStatus.values.length) {
      return OliveBatchStatus.values[value];
    }
    return OliveBatchStatus.waiting;
  }
}

/// Olive batch model
class OliveBatch {
  final int id;
  final int customerId;
  final String customerName;
  final String batchNumber;
  final double oliveWeightKg;
  final DateTime deliveryDate;
  final int status;
  final String statusDisplayName;
  final String barcodeData;
  final String? notes;
  final DateTime createdAt;
  final bool hasPayment;
  final double? oilProducedLiters;

  OliveBatch({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.batchNumber,
    required this.oliveWeightKg,
    required this.deliveryDate,
    required this.status,
    required this.statusDisplayName,
    required this.barcodeData,
    this.notes,
    required this.createdAt,
    this.hasPayment = false,
    this.oilProducedLiters,
  });

  factory OliveBatch.fromJson(Map<String, dynamic> json) {
    return OliveBatch(
      id: json['Id'] ?? json['id'] ?? 0,
      customerId: json['CustomerId'] ?? json['customerId'] ?? 0,
      customerName: json['CustomerName'] ?? json['customerName'] ?? '',
      batchNumber: json['BatchNumber'] ?? json['batchNumber'] ?? '',
      oliveWeightKg:
          (json['OliveWeightKg'] ?? json['oliveWeightKg'] ?? 0).toDouble(),
      deliveryDate: DateTime.tryParse(
              json['DeliveryDate'] ?? json['deliveryDate'] ?? '') ??
          DateTime.now(),
      status: json['Status'] ?? json['status'] ?? 0,
      statusDisplayName:
          json['StatusDisplayName'] ?? json['statusDisplayName'] ?? '',
      barcodeData: json['BarcodeData'] ?? json['barcodeData'] ?? '',
      notes: json['Notes'] ?? json['notes'],
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      hasPayment: json['HasPayment'] ?? json['hasPayment'] ?? false,
      oilProducedLiters: json['OilProducedLiters'] != null
          ? (json['OilProducedLiters'] as num).toDouble()
          : json['oilProducedLiters'] != null
              ? (json['oilProducedLiters'] as num).toDouble()
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'CustomerId': customerId,
      'CustomerName': customerName,
      'BatchNumber': batchNumber,
      'OliveWeightKg': oliveWeightKg,
      'DeliveryDate': deliveryDate.toIso8601String(),
      'Status': status,
      'StatusDisplayName': statusDisplayName,
      'BarcodeData': barcodeData,
      'Notes': notes,
      'CreatedAt': createdAt.toIso8601String(),
      'HasPayment': hasPayment,
      'OilProducedLiters': oilProducedLiters,
    };
  }

  /// Get status as enum
  OliveBatchStatus get statusEnum => OliveBatchStatusExtension.fromValue(status);

  /// Calculate yield percentage if oil was produced
  double? get yieldPercentage {
    if (oilProducedLiters != null && oliveWeightKg > 0) {
      return (oilProducedLiters! / oliveWeightKg) * 100;
    }
    return null;
  }

  @override
  String toString() => 'OliveBatch(id: $id, number: $batchNumber)';
}

/// Olive batch detail with history
class OliveBatchDetail extends OliveBatch {
  final Payment? payment;
  final List<BatchStatusHistory> statusHistory;
  final List<ProductionBatchItem> productionItems;

  OliveBatchDetail({
    required super.id,
    required super.customerId,
    required super.customerName,
    required super.batchNumber,
    required super.oliveWeightKg,
    required super.deliveryDate,
    required super.status,
    required super.statusDisplayName,
    required super.barcodeData,
    super.notes,
    required super.createdAt,
    super.hasPayment,
    super.oilProducedLiters,
    this.payment,
    this.statusHistory = const [],
    this.productionItems = const [],
  });

  factory OliveBatchDetail.fromJson(Map<String, dynamic> json) {
    final historyJson = json['StatusHistory'] ?? json['statusHistory'] ?? [];
    final itemsJson = json['ProductionItems'] ?? json['productionItems'] ?? [];

    return OliveBatchDetail(
      id: json['Id'] ?? json['id'] ?? 0,
      customerId: json['CustomerId'] ?? json['customerId'] ?? 0,
      customerName: json['CustomerName'] ?? json['customerName'] ?? '',
      batchNumber: json['BatchNumber'] ?? json['batchNumber'] ?? '',
      oliveWeightKg:
          (json['OliveWeightKg'] ?? json['oliveWeightKg'] ?? 0).toDouble(),
      deliveryDate: DateTime.tryParse(
              json['DeliveryDate'] ?? json['deliveryDate'] ?? '') ??
          DateTime.now(),
      status: json['Status'] ?? json['status'] ?? 0,
      statusDisplayName:
          json['StatusDisplayName'] ?? json['statusDisplayName'] ?? '',
      barcodeData: json['BarcodeData'] ?? json['barcodeData'] ?? '',
      notes: json['Notes'] ?? json['notes'],
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      hasPayment: json['HasPayment'] ?? json['hasPayment'] ?? false,
      oilProducedLiters: json['OilProducedLiters'] != null
          ? (json['OilProducedLiters'] as num).toDouble()
          : json['oilProducedLiters'] != null
              ? (json['oilProducedLiters'] as num).toDouble()
              : null,
      payment: json['Payment'] != null || json['payment'] != null
          ? Payment.fromJson(json['Payment'] ?? json['payment'])
          : null,
      statusHistory: (historyJson as List)
          .map((h) => BatchStatusHistory.fromJson(h))
          .toList(),
      productionItems: (itemsJson as List)
          .map((i) => ProductionBatchItem.fromJson(i))
          .toList(),
    );
  }
}

/// Batch status history entry
class BatchStatusHistory {
  final int id;
  final int? previousStatus;
  final int newStatus;
  final String newStatusDisplayName;
  final String? changedByUserName;
  final String? notes;
  final DateTime createdAt;

  BatchStatusHistory({
    required this.id,
    this.previousStatus,
    required this.newStatus,
    required this.newStatusDisplayName,
    this.changedByUserName,
    this.notes,
    required this.createdAt,
  });

  factory BatchStatusHistory.fromJson(Map<String, dynamic> json) {
    return BatchStatusHistory(
      id: json['Id'] ?? json['id'] ?? 0,
      previousStatus: json['PreviousStatus'] ?? json['previousStatus'],
      newStatus: json['NewStatus'] ?? json['newStatus'] ?? 0,
      newStatusDisplayName:
          json['NewStatusDisplayName'] ?? json['newStatusDisplayName'] ?? '',
      changedByUserName:
          json['ChangedByUserName'] ?? json['changedByUserName'],
      notes: json['Notes'] ?? json['notes'],
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
    );
  }
}

/// Production batch item
class ProductionBatchItem {
  final int id;
  final int productionBatchId;
  final String productionNumber;
  final int oliveBatchId;
  final String oliveBatchNumber;
  final String customerName;
  final double oliveWeightKg;
  final double oilProducedLiters;
  final double yieldPercentage;

  ProductionBatchItem({
    required this.id,
    required this.productionBatchId,
    required this.productionNumber,
    required this.oliveBatchId,
    required this.oliveBatchNumber,
    required this.customerName,
    required this.oliveWeightKg,
    required this.oilProducedLiters,
    required this.yieldPercentage,
  });

  factory ProductionBatchItem.fromJson(Map<String, dynamic> json) {
    return ProductionBatchItem(
      id: json['Id'] ?? json['id'] ?? 0,
      productionBatchId:
          json['ProductionBatchId'] ?? json['productionBatchId'] ?? 0,
      productionNumber:
          json['ProductionNumber'] ?? json['productionNumber'] ?? '',
      oliveBatchId: json['OliveBatchId'] ?? json['oliveBatchId'] ?? 0,
      oliveBatchNumber:
          json['OliveBatchNumber'] ?? json['oliveBatchNumber'] ?? '',
      customerName: json['CustomerName'] ?? json['customerName'] ?? '',
      oliveWeightKg:
          (json['OliveWeightKg'] ?? json['oliveWeightKg'] ?? 0).toDouble(),
      oilProducedLiters:
          (json['OilProducedLiters'] ?? json['oilProducedLiters'] ?? 0)
              .toDouble(),
      yieldPercentage:
          (json['YieldPercentage'] ?? json['yieldPercentage'] ?? 0).toDouble(),
    );
  }
}

/// Olive batch create DTO
class OliveBatchCreate {
  final int customerId;
  final double oliveWeightKg;
  final DateTime? deliveryDate;
  final String? notes;

  OliveBatchCreate({
    required this.customerId,
    required this.oliveWeightKg,
    this.deliveryDate,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'CustomerId': customerId,
      'OliveWeightKg': oliveWeightKg,
      if (deliveryDate != null) 'DeliveryDate': deliveryDate!.toIso8601String(),
      if (notes != null) 'Notes': notes,
    };
  }
}

/// Batch status update DTO
class BatchStatusUpdate {
  final int status;
  final String? notes;

  BatchStatusUpdate({
    required this.status,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'Status': status,
      if (notes != null) 'Notes': notes,
    };
  }
}
