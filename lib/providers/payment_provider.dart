import 'package:flutter/foundation.dart';
import '../data/models/payment.dart';
import '../data/services/api_service.dart';
import '../data/services/payment_service.dart';

/// Payment state provider
class PaymentProvider extends ChangeNotifier {
  final ApiService _apiService;
  late final PaymentService _paymentService;

  bool _isLoading = false;
  String? _errorMessage;
  Payment? _lastCreated;

  PaymentProvider(this._apiService) {
    _paymentService = PaymentService(_apiService);
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Payment? get lastCreated => _lastCreated;

  /// Create a cash payment
  Future<Payment?> createCashPayment({
    required int oliveBatchId,
    required double pricePerKg,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastCreated = await _paymentService.createCashPayment(
        oliveBatchId: oliveBatchId,
        pricePerKg: pricePerKg,
        notes: notes,
      );
      _isLoading = false;
      notifyListeners();
      return _lastCreated;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Create an oil-share payment
  Future<Payment?> createOilSharePayment({
    required int oliveBatchId,
    required double oilSharePercentage,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastCreated = await _paymentService.createOilSharePayment(
        oliveBatchId: oliveBatchId,
        oilSharePercentage: oilSharePercentage,
        notes: notes,
      );
      _isLoading = false;
      notifyListeners();
      return _lastCreated;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
