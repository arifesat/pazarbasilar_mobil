import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/yield_analysis.dart';
import 'api_service.dart';

/// Report service — wraps the /api/reports/* endpoints that didn't have a
/// mobile client before. Dashboard + pending batches are still handled by
/// ProductionService (historical layering; not worth churning).
class ReportService {
  final ApiService _apiService;

  ReportService(this._apiService);

  /// GET /api/reports/yield-analysis — yield % over a date range, plus a
  /// per-day breakdown for charting. Both bounds are optional; backend
  /// defaults to the running calendar month when omitted.
  Future<YieldAnalysis?> getYieldAnalysis({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final qp = <String, dynamic>{};
      if (startDate != null) qp['startDate'] = startDate.toIso8601String();
      if (endDate != null) qp['endDate'] = endDate.toIso8601String();

      final response = await _apiService.get(
        '${ApiConstants.reports}/yield-analysis',
        queryParameters: qp.isEmpty ? null : qp,
      );

      if (response.statusCode == 200 && response.data != null) {
        return YieldAnalysis.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// GET /api/reports/customer/{customerId} — per-customer history aggregation.
  /// Returns the raw JSON map so each screen can decide which fields matter
  /// without forcing a strict model (backend may add new aggregations).
  Future<Map<String, dynamic>?> getCustomerReport(
    int customerId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final qp = <String, dynamic>{};
      if (startDate != null) qp['startDate'] = startDate.toIso8601String();
      if (endDate != null) qp['endDate'] = endDate.toIso8601String();

      final response = await _apiService.get(
        '${ApiConstants.reports}/customer/$customerId',
        queryParameters: qp.isEmpty ? null : qp,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Download a binary report. Returns the bytes; caller decides where to
  /// write them (path_provider + share_plus, or just SnackBar).
  Future<List<int>?> downloadBinary(String path) async {
    try {
      final response = await _apiService.dio.get<List<int>>(
        path,
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<int>?> downloadBatchReceiptPdf(int batchId) =>
      downloadBinary('${ApiConstants.reports}/batch/$batchId/pdf');

  Future<List<int>?> downloadMonthlyPdf(int year, int month) =>
      downloadBinary('${ApiConstants.reports}/monthly/$year/$month/pdf');

  Future<List<int>?> downloadDailyExcel(DateTime date) {
    final iso = date.toIso8601String().split('T').first;
    return downloadBinary('${ApiConstants.reports}/daily/$iso/excel');
  }

  Future<List<int>?> downloadPendingBatchesExcel() =>
      downloadBinary('${ApiConstants.reports}/pending-batches/excel');
}
