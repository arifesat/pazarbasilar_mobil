import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/payment.dart';
import 'api_service.dart';

/// Payment service for API operations
class PaymentService {
  final ApiService _apiService;

  PaymentService(this._apiService);

  /// GET /api/payments/summary — aggregate counts + cash/oil totals over a
  /// date window. Both bounds optional; backend defaults to all-time.
  Future<PaymentSummary?> getSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final qp = <String, dynamic>{};
      if (startDate != null) qp['startDate'] = startDate.toIso8601String();
      if (endDate != null) qp['endDate'] = endDate.toIso8601String();

      final response = await _apiService.get(
        '${ApiConstants.payments}/summary',
        queryParameters: qp.isEmpty ? null : qp,
      );
      if (response.statusCode == 200 && response.data != null) {
        return PaymentSummary.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get payment by olive batch ID
  Future<Payment?> getPaymentByBatch(int oliveBatchId) async {
    try {
      final response = await _apiService.get(
        ApiConstants.paymentByBatch(oliveBatchId),
      );
      if (response.statusCode == 200 && response.data != null) {
        return Payment.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw ApiException.fromDioException(e);
    }
  }

  /// Create a cash payment for a batch
  /// [pricePerKg]: price per kg of olives in TL
  Future<Payment?> createCashPayment({
    required int oliveBatchId,
    required double pricePerKg,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.payments}/cash',
        data: {
          'OliveBatchId': oliveBatchId,
          'PricePerKg': pricePerKg,
          'Notes': notes,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        return Payment.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Create an oil-share payment for a batch
  /// [oilSharePercentage]: percentage of produced oil kept by facility (0-10)
  Future<Payment?> createOilSharePayment({
    required int oliveBatchId,
    required double oilSharePercentage,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.payments}/oil-share',
        data: {
          'OliveBatchId': oliveBatchId,
          'OilSharePercentage': oilSharePercentage,
          'Notes': notes,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        return Payment.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
