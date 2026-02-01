/// Payment type enum values
enum PaymentType {
  cash, // 0
  oilShare, // 1
}

extension PaymentTypeExtension on PaymentType {
  int get value => index;

  String get displayName {
    switch (this) {
      case PaymentType.cash:
        return 'Nakit';
      case PaymentType.oilShare:
        return 'Yağ Payı';
    }
  }

  static PaymentType fromValue(int value) {
    if (value >= 0 && value < PaymentType.values.length) {
      return PaymentType.values[value];
    }
    return PaymentType.cash;
  }
}

/// Payment model
class Payment {
  final int id;
  final int oliveBatchId;
  final String oliveBatchNumber;
  final String customerName;
  final int paymentType;
  final String paymentTypeDisplayName;
  final double cashAmount;
  final double pricePerKg;
  final double oilAmountLiters;
  final double facilityShareLiters;
  final double oilSharePercentage;
  final DateTime paymentDate;
  final String? notes;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.oliveBatchId,
    required this.oliveBatchNumber,
    required this.customerName,
    required this.paymentType,
    required this.paymentTypeDisplayName,
    required this.cashAmount,
    required this.pricePerKg,
    required this.oilAmountLiters,
    required this.facilityShareLiters,
    required this.oilSharePercentage,
    required this.paymentDate,
    this.notes,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['Id'] ?? json['id'] ?? 0,
      oliveBatchId: json['OliveBatchId'] ?? json['oliveBatchId'] ?? 0,
      oliveBatchNumber:
          json['OliveBatchNumber'] ?? json['oliveBatchNumber'] ?? '',
      customerName: json['CustomerName'] ?? json['customerName'] ?? '',
      paymentType: json['PaymentType'] ?? json['paymentType'] ?? 0,
      paymentTypeDisplayName:
          json['PaymentTypeDisplayName'] ?? json['paymentTypeDisplayName'] ?? '',
      cashAmount: (json['CashAmount'] ?? json['cashAmount'] ?? 0).toDouble(),
      pricePerKg: (json['PricePerKg'] ?? json['pricePerKg'] ?? 0).toDouble(),
      oilAmountLiters:
          (json['OilAmountLiters'] ?? json['oilAmountLiters'] ?? 0).toDouble(),
      facilityShareLiters:
          (json['FacilityShareLiters'] ?? json['facilityShareLiters'] ?? 0)
              .toDouble(),
      oilSharePercentage:
          (json['OilSharePercentage'] ?? json['oilSharePercentage'] ?? 0)
              .toDouble(),
      paymentDate: DateTime.tryParse(
              json['PaymentDate'] ?? json['paymentDate'] ?? '') ??
          DateTime.now(),
      notes: json['Notes'] ?? json['notes'],
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'OliveBatchId': oliveBatchId,
      'OliveBatchNumber': oliveBatchNumber,
      'CustomerName': customerName,
      'PaymentType': paymentType,
      'PaymentTypeDisplayName': paymentTypeDisplayName,
      'CashAmount': cashAmount,
      'PricePerKg': pricePerKg,
      'OilAmountLiters': oilAmountLiters,
      'FacilityShareLiters': facilityShareLiters,
      'OilSharePercentage': oilSharePercentage,
      'PaymentDate': paymentDate.toIso8601String(),
      'Notes': notes,
      'CreatedAt': createdAt.toIso8601String(),
    };
  }

  /// Get payment type as enum
  PaymentType get typeEnum => PaymentTypeExtension.fromValue(paymentType);

  /// Check if this is a cash payment
  bool get isCash => paymentType == 0;

  /// Check if this is an oil share payment
  bool get isOilShare => paymentType == 1;

  @override
  String toString() =>
      'Payment(id: $id, type: $paymentTypeDisplayName, batch: $oliveBatchNumber)';
}

/// Payment summary
class PaymentSummary {
  final DateTime? startDate;
  final DateTime? endDate;
  final int totalPayments;
  final int cashPayments;
  final int oilSharePayments;
  final double totalCashAmount;
  final double totalFacilityOilLiters;
  final double totalCustomerOilLiters;

  PaymentSummary({
    this.startDate,
    this.endDate,
    required this.totalPayments,
    required this.cashPayments,
    required this.oilSharePayments,
    required this.totalCashAmount,
    required this.totalFacilityOilLiters,
    required this.totalCustomerOilLiters,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      startDate: json['StartDate'] != null || json['startDate'] != null
          ? DateTime.tryParse(json['StartDate'] ?? json['startDate'])
          : null,
      endDate: json['EndDate'] != null || json['endDate'] != null
          ? DateTime.tryParse(json['EndDate'] ?? json['endDate'])
          : null,
      totalPayments: json['TotalPayments'] ?? json['totalPayments'] ?? 0,
      cashPayments: json['CashPayments'] ?? json['cashPayments'] ?? 0,
      oilSharePayments:
          json['OilSharePayments'] ?? json['oilSharePayments'] ?? 0,
      totalCashAmount:
          (json['TotalCashAmount'] ?? json['totalCashAmount'] ?? 0).toDouble(),
      totalFacilityOilLiters:
          (json['TotalFacilityOilLiters'] ?? json['totalFacilityOilLiters'] ?? 0)
              .toDouble(),
      totalCustomerOilLiters:
          (json['TotalCustomerOilLiters'] ?? json['totalCustomerOilLiters'] ?? 0)
              .toDouble(),
    );
  }
}
