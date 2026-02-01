import 'olive_batch.dart';

/// Customer model
class Customer {
  final int id;
  final String tcKimlik;
  final String fullName;
  final String address;
  final String phone;
  final bool isActive;
  final DateTime createdAt;
  final int totalBatches;

  Customer({
    required this.id,
    required this.tcKimlik,
    required this.fullName,
    required this.address,
    required this.phone,
    required this.isActive,
    required this.createdAt,
    this.totalBatches = 0,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['Id'] ?? json['id'] ?? 0,
      tcKimlik: json['TcKimlik'] ?? json['tcKimlik'] ?? '',
      fullName: json['FullName'] ?? json['fullName'] ?? '',
      address: json['Address'] ?? json['address'] ?? '',
      phone: json['Phone'] ?? json['phone'] ?? '',
      isActive: json['IsActive'] ?? json['isActive'] ?? true,
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      totalBatches: json['TotalBatches'] ?? json['totalBatches'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'TcKimlik': tcKimlik,
      'FullName': fullName,
      'Address': address,
      'Phone': phone,
      'IsActive': isActive,
      'CreatedAt': createdAt.toIso8601String(),
      'TotalBatches': totalBatches,
    };
  }

  /// Get masked TC Kimlik (show first 3 and last 2 digits)
  String get maskedTcKimlik {
    if (tcKimlik.length != 11) return tcKimlik;
    return '${tcKimlik.substring(0, 3)}******${tcKimlik.substring(9)}';
  }

  @override
  String toString() => 'Customer(id: $id, name: $fullName)';
}

/// Customer detail model with additional information
class CustomerDetail extends Customer {
  final List<OliveBatch> oliveBatches;
  final double totalOliveKg;
  final double totalOilLiters;
  final double totalCashPaid;
  final double totalOilSharePaid;

  CustomerDetail({
    required super.id,
    required super.tcKimlik,
    required super.fullName,
    required super.address,
    required super.phone,
    required super.isActive,
    required super.createdAt,
    super.totalBatches,
    this.oliveBatches = const [],
    this.totalOliveKg = 0,
    this.totalOilLiters = 0,
    this.totalCashPaid = 0,
    this.totalOilSharePaid = 0,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    final batchesJson = json['OliveBatches'] ?? json['oliveBatches'] ?? [];
    return CustomerDetail(
      id: json['Id'] ?? json['id'] ?? 0,
      tcKimlik: json['TcKimlik'] ?? json['tcKimlik'] ?? '',
      fullName: json['FullName'] ?? json['fullName'] ?? '',
      address: json['Address'] ?? json['address'] ?? '',
      phone: json['Phone'] ?? json['phone'] ?? '',
      isActive: json['IsActive'] ?? json['isActive'] ?? true,
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      totalBatches: json['TotalBatches'] ?? json['totalBatches'] ?? 0,
      oliveBatches: (batchesJson as List)
          .map((b) => OliveBatch.fromJson(b))
          .toList(),
      totalOliveKg:
          (json['TotalOliveKg'] ?? json['totalOliveKg'] ?? 0).toDouble(),
      totalOilLiters:
          (json['TotalOilLiters'] ?? json['totalOilLiters'] ?? 0).toDouble(),
      totalCashPaid:
          (json['TotalCashPaid'] ?? json['totalCashPaid'] ?? 0).toDouble(),
      totalOilSharePaid:
          (json['TotalOilSharePaid'] ?? json['totalOilSharePaid'] ?? 0)
              .toDouble(),
    );
  }
}

/// Customer create DTO
class CustomerCreate {
  final String tcKimlik;
  final String fullName;
  final String address;
  final String phone;

  CustomerCreate({
    required this.tcKimlik,
    required this.fullName,
    required this.address,
    required this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'TcKimlik': tcKimlik,
      'FullName': fullName,
      'Address': address,
      'Phone': phone,
    };
  }
}
