import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/customer.dart';
import 'api_service.dart';

/// Customer service for API operations
class CustomerService {
  final ApiService _apiService;

  CustomerService(this._apiService);

  /// Get all customers
  Future<List<Customer>> getCustomers() async {
    try {
      final response = await _apiService.get(ApiConstants.customers);

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => Customer.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get customer by ID
  Future<Customer?> getCustomer(int id) async {
    try {
      final response = await _apiService.get('${ApiConstants.customers}/$id');

      if (response.statusCode == 200 && response.data != null) {
        return Customer.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get customer detail with batches
  Future<CustomerDetail?> getCustomerDetail(int id) async {
    try {
      final response = await _apiService.get(ApiConstants.customerDetail(id));

      if (response.statusCode == 200 && response.data != null) {
        return CustomerDetail.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Search customers by name or TC
  Future<List<Customer>> searchCustomers(String term) async {
    try {
      final response = await _apiService.get(ApiConstants.customerSearch(term));

      if (response.statusCode == 200 && response.data != null) {
        final list = response.data as List;
        return list.map((json) => Customer.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get customer by TC Kimlik
  Future<Customer?> getCustomerByTc(String tcKimlik) async {
    try {
      final response = await _apiService.get(ApiConstants.customerByTc(tcKimlik));

      if (response.statusCode == 200 && response.data != null) {
        return Customer.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw ApiException.fromDioException(e);
    }
  }

  /// Create new customer
  Future<Customer?> createCustomer(CustomerCreate customer) async {
    try {
      final response = await _apiService.post(
        ApiConstants.customers,
        data: customer.toJson(),
      );

      if (response.statusCode == 201 && response.data != null) {
        return Customer.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Update customer
  Future<Customer?> updateCustomer(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.customers}/$id',
        data: data,
      );

      if (response.statusCode == 200 && response.data != null) {
        return Customer.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
