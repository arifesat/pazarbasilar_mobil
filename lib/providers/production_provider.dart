import 'package:flutter/foundation.dart';
import '../data/models/production_batch.dart';
import '../data/models/dashboard.dart';
import '../data/services/api_service.dart';
import '../data/services/production_service.dart';

/// Production state provider
class ProductionProvider extends ChangeNotifier {
  final ApiService _apiService;
  late final ProductionService _productionService;

  List<ProductionBatch> _productions = [];
  ProductionBatchDetail? _selectedProduction;
  Dashboard? _dashboard;
  bool _isLoading = false;
  String? _errorMessage;

  ProductionProvider(this._apiService) {
    _productionService = ProductionService(_apiService);
  }

  /// All productions
  List<ProductionBatch> get productions => _productions;

  /// Selected production detail
  ProductionBatchDetail? get selectedProduction => _selectedProduction;

  /// Dashboard data
  Dashboard? get dashboard => _dashboard;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Load all productions
  Future<void> loadProductions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _productions = await _productionService.getProductions();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load today's productions
  Future<void> loadTodayProductions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _productions = await _productionService.getTodayProductions();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load production detail
  Future<void> loadProductionDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedProduction = await _productionService.getProductionDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load dashboard data
  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboard = await _productionService.getDashboard();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh dashboard
  Future<void> refreshDashboard() async {
    try {
      _dashboard = await _productionService.getDashboard();
      notifyListeners();
    } catch (e) {
      // Silent fail on refresh
    }
  }

  /// Clear selected production
  void clearSelectedProduction() {
    _selectedProduction = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
