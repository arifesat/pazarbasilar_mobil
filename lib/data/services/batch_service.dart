import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/olive_batch.dart';
import 'api_service.dart';

/// Batch service for API operations
class BatchService {
  final ApiService _apiService;

  BatchService(this._apiService);

  /// Get all batches
  Future<List<OliveBatch>> getBatches() async {
    try {
      final response = await _apiService.get(ApiConstants.batches);

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => OliveBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get batch by ID
  Future<OliveBatch?> getBatch(int id) async {
    try {
      final response = await _apiService.get('${ApiConstants.batches}/$id');

      if (response.statusCode == 200 && response.data != null) {
        return OliveBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get batch detail with history
  Future<OliveBatchDetail?> getBatchDetail(int id) async {
    try {
      final response = await _apiService.get(ApiConstants.batchDetail(id));

      if (response.statusCode == 200 && response.data != null) {
        return OliveBatchDetail.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get batch by barcode
  Future<OliveBatchDetail?> getBatchByBarcode(String barcodeData) async {
    try {
      final response =
          await _apiService.get(ApiConstants.batchByBarcode(barcodeData));

      if (response.statusCode == 200 && response.data != null) {
        return OliveBatchDetail.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw ApiException.fromDioException(e);
    }
  }

  /// Get batch by batch number
  Future<OliveBatch?> getBatchByNumber(String batchNumber) async {
    try {
      final response =
          await _apiService.get(ApiConstants.batchByNumber(batchNumber));

      if (response.statusCode == 200 && response.data != null) {
        return OliveBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw ApiException.fromDioException(e);
    }
  }

  /// Get batches by customer
  Future<List<OliveBatch>> getBatchesByCustomer(int customerId) async {
    try {
      final response =
          await _apiService.get(ApiConstants.batchesByCustomer(customerId));

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => OliveBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get batches by status
  Future<List<OliveBatch>> getBatchesByStatus(int status) async {
    try {
      final response =
          await _apiService.get(ApiConstants.batchesByStatus(status.toString()));

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => OliveBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get waiting batches
  Future<List<OliveBatch>> getWaitingBatches() async {
    try {
      final response = await _apiService.get(ApiConstants.batchesWaiting);

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => OliveBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get today's batches
  Future<List<OliveBatch>> getTodayBatches() async {
    try {
      final response = await _apiService.get(ApiConstants.batchesToday);

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => OliveBatch.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Create new batch
  Future<OliveBatch?> createBatch(OliveBatchCreate batch) async {
    try {
      final response = await _apiService.post(
        ApiConstants.batches,
        data: batch.toJson(),
      );

      if (response.statusCode == 201 && response.data != null) {
        return OliveBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Update batch
  Future<OliveBatch?> updateBatch(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.batches}/$id',
        data: data,
      );

      if (response.statusCode == 200 && response.data != null) {
        return OliveBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Update batch status
  Future<OliveBatch?> updateBatchStatus(
      int id, BatchStatusUpdate statusUpdate) async {
    try {
      final response = await _apiService.patch(
        ApiConstants.batchStatus(id),
        data: statusUpdate.toJson(),
      );

      if (response.statusCode == 200 && response.data != null) {
        return OliveBatch.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
