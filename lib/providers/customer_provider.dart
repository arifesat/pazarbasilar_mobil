import 'package:flutter/foundation.dart';
import '../data/models/customer.dart';
import '../data/services/api_service.dart';
import '../data/services/customer_service.dart';

String _trLower(String value) => value
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .toLowerCase();

/// Customer state provider
class CustomerProvider extends ChangeNotifier {
  final ApiService _apiService;
  late final CustomerService _customerService;

  List<Customer> _customers = [];
  CustomerDetail? _selectedCustomer;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  CustomerProvider(this._apiService) {
    _customerService = CustomerService(_apiService);
  }

  /// All customers
  List<Customer> get customers => _customers;

  /// Filtered customers based on search
  List<Customer> get filteredCustomers {
    if (_searchQuery.isEmpty) return _customers;
    final query = _trLower(_searchQuery);
    return _customers.where((c) {
      return _trLower(c.fullName).contains(query) ||
          _trLower(c.tcKimlik).contains(query) ||
          _trLower(c.phone).contains(query);
    }).toList();
  }

  /// Selected customer detail
  CustomerDetail? get selectedCustomer => _selectedCustomer;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Search query
  String get searchQuery => _searchQuery;

  /// Load all customers
  Future<void> loadCustomers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _customers = await _customerService.getCustomers();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load customer detail
  Future<void> loadCustomerDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedCustomer = await _customerService.getCustomerDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search customers
  Future<List<Customer>> searchCustomers(String term) async {
    try {
      return await _customerService.searchCustomers(term);
    } catch (e) {
      return [];
    }
  }

  /// Set search query for local filtering
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  /// Create new customer
  Future<Customer?> createCustomer(CustomerCreate customer) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newCustomer = await _customerService.createCustomer(customer);
      if (newCustomer != null) {
        _customers.insert(0, newCustomer);
      }
      _isLoading = false;
      notifyListeners();
      return newCustomer;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Clear selected customer
  void clearSelectedCustomer() {
    _selectedCustomer = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
