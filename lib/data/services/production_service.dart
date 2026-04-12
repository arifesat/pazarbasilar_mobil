import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/production_batch.dart';
import '../models/dashboard.dart';
import 'api_service.dart';

/// Production service for API operations
class ProductionService {
  final ApiService _apiService;

  ProductionService(this._apiService);

  /// Get all production batches
  Future<List<ProductionBatch>> getProductions() async {
    try {
      final response = await _apiService.get(ApiConstants.production);

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => ProductionBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get production by ID
  Future<ProductionBatch?> getProduction(int id) async {
    try {
      final response = await _apiService.get('${ApiConstants.production}/$id');

      if (response.statusCode == 200 && response.data != null) {
        return ProductionBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get production detail with items
  Future<ProductionBatchDetail?> getProductionDetail(int id) async {
    try {
      final response = await _apiService.get(ApiConstants.productionDetail(id));

      if (response.statusCode == 200 && response.data != null) {
        return ProductionBatchDetail.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get today's productions
  Future<List<ProductionBatch>> getTodayProductions() async {
    try {
      final response = await _apiService.get(ApiConstants.productionToday);

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => ProductionBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get productions by date
  Future<List<ProductionBatch>> getProductionsByDate(DateTime date) async {
    try {
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final response =
          await _apiService.get(ApiConstants.productionByDate(dateStr));

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => ProductionBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get daily production report
  Future<DailyProductionReport?> getDailyReport(DateTime date) async {
    try {
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final response =
          await _apiService.get(ApiConstants.dailyProductionReport(dateStr));

      if (response.statusCode == 200 && response.data != null) {
        return DailyProductionReport.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Create a new production batch (start production)
  Future<ProductionBatch?> createProduction({
    required List<int> oliveBatchIds,
    DateTime? productionDate,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.production,
        data: {
          'OliveBatchIds': oliveBatchIds,
          'ProductionDate': productionDate?.toIso8601String(),
          'Notes': notes,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return ProductionBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Complete a production batch (enter total oil produced)
  Future<ProductionBatch?> completeProduction(
    int id, {
    required double totalOilLiters,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.productionComplete(id),
        data: {
          'TotalOilLiters': totalOilLiters,
          'Notes': notes,
          'ItemResults': [],
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return ProductionBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get dashboard data
  Future<Dashboard?> getDashboard() async {
    try {
      final response = await _apiService.get(ApiConstants.dashboard);

      if (response.statusCode == 200 && response.data != null) {
        return Dashboard.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
