import 'package:flutter/foundation.dart';
import '../data/models/olive_batch.dart';
import '../data/services/api_service.dart';
import '../data/services/batch_service.dart';

/// Batch state provider
class BatchProvider extends ChangeNotifier {
  final ApiService _apiService;
  late final BatchService _batchService;

  List<OliveBatch> _batches = [];
  OliveBatchDetail? _selectedBatch;
  bool _isLoading = false;
  String? _errorMessage;
  int? _statusFilter;
  String _searchQuery = '';

  BatchProvider(this._apiService) {
    _batchService = BatchService(_apiService);
  }

  /// All batches
  List<OliveBatch> get batches => _batches;

  /// Filtered batches
  List<OliveBatch> get filteredBatches {
    var result = _batches;

    // Filter by status
    if (_statusFilter != null) {
      result = result.where((b) => b.status == _statusFilter).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((b) {
        return b.batchNumber.toLowerCase().contains(query) ||
            b.customerName.toLowerCase().contains(query) ||
            b.barcodeData.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  /// Selected batch detail
  OliveBatchDetail? get selectedBatch => _selectedBatch;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Current status filter
  int? get statusFilter => _statusFilter;

  /// Search query
  String get searchQuery => _searchQuery;

  /// Load all batches
  Future<void> loadBatches() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _batches = await _batchService.getBatches();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load waiting batches only
  Future<void> loadWaitingBatches() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _batches = await _batchService.getWaitingBatches();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load today's batches
  Future<void> loadTodayBatches() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _batches = await _batchService.getTodayBatches();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load batches by customer
  Future<void> loadBatchesByCustomer(int customerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _batches = await _batchService.getBatchesByCustomer(customerId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load batch detail
  Future<void> loadBatchDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedBatch = await _batchService.getBatchDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get batch by barcode
  Future<OliveBatchDetail?> getBatchByBarcode(String barcode) async {
    try {
      return await _batchService.getBatchByBarcode(barcode);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Set status filter
  void setStatusFilter(int? status) {
    _statusFilter = status;
    notifyListeners();
  }

  /// Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clear filters
  void clearFilters() {
    _statusFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  /// Create new batch
  Future<OliveBatch?> createBatch(OliveBatchCreate batch) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newBatch = await _batchService.createBatch(batch);
      if (newBatch != null) {
        _batches.insert(0, newBatch);
      }
      _isLoading = false;
      notifyListeners();
      return newBatch;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Update batch status
  Future<bool> updateBatchStatus(int id, int status, {String? notes}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final update = BatchStatusUpdate(status: status, notes: notes);
      final updatedBatch = await _batchService.updateBatchStatus(id, update);

      if (updatedBatch != null) {
        // Update in list
        final index = _batches.indexWhere((b) => b.id == id);
        if (index >= 0) {
          _batches[index] = updatedBatch;
        }

        // Reload detail if it's the selected batch
        if (_selectedBatch?.id == id) {
          await loadBatchDetail(id);
        }
      }

      _isLoading = false;
      notifyListeners();
      return updatedBatch != null;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update batch weight (only allowed when status is Waiting)
  Future<bool> updateBatchWeight(int id, double newWeightKg) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _batchService.updateBatch(
        id,
        {'OliveWeightKg': newWeightKg},
      );

      if (updated != null) {
        final index = _batches.indexWhere((b) => b.id == id);
        if (index >= 0) {
          _batches[index] = updated;
        }
        if (_selectedBatch?.id == id) {
          await loadBatchDetail(id);
        }
      }

      _isLoading = false;
      notifyListeners();
      return updated != null;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear selected batch
  void clearSelectedBatch() {
    _selectedBatch = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
