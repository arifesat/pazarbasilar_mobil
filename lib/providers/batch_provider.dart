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

  // Paged-list state (used by batch_list_screen scroll-driven pagination).
  // _batches is shared with the legacy load* methods so the UI keeps working
  // with either source; _hasMore/_currentPage are only meaningful when the
  // most recent fetch went through loadBatchesPaged.
  int _currentPage = 0;
  final int _pageSize = 20;
  int _totalCount = 0;
  bool _hasMore = false;
  bool _isLoadingMore = false;

  BatchProvider(this._apiService) {
    _batchService = BatchService(_apiService);
  }

  /// All batches currently loaded (already server-side filtered when
  /// [loadBatchesPaged] is the source).
  List<OliveBatch> get batches => _batches;

  /// Backwards-compatible alias for screens that still reference the old
  /// client-side filter getter. After the paged-list refactor the server
  /// applies the filter, so this just returns [batches]; the local where()
  /// loop would have produced inconsistent pagination once the dataset
  /// outgrew a single page.
  List<OliveBatch> get filteredBatches => _batches;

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

  /// True while the next page is being appended (distinct from the initial
  /// load spinner so the UI can show a footer instead of replacing the list).
  bool get isLoadingMore => _isLoadingMore;

  /// More rows exist on the server than the client has fetched so far.
  bool get hasMore => _hasMore;

  /// Total rows that match the active filter on the server side.
  int get totalCount => _totalCount;

  /// Last page index successfully loaded; 0 means nothing fetched yet.
  int get currentPage => _currentPage;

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

  /// Load first page of server-side paginated batch list. Replaces the
  /// current list. Subsequent pages append via [loadMoreBatches]. The
  /// status/search filters from this provider are forwarded to the server.
  Future<void> loadBatchesPaged({bool reset = true}) async {
    if (reset) {
      _isLoading = true;
      _currentPage = 0;
      _hasMore = false;
      _batches = [];
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final page = await _batchService.getBatchesPaged(
        page: 1,
        pageSize: _pageSize,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        status: _statusFilter,
      );
      _batches = page.items;
      _currentPage = page.page;
      _totalCount = page.totalCount;
      _hasMore = page.hasNext;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Append the next page to the current list. No-op if no more rows or
  /// a fetch is already in flight.
  Future<void> loadMoreBatches() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final next = await _batchService.getBatchesPaged(
        page: _currentPage + 1,
        pageSize: _pageSize,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        status: _statusFilter,
      );
      _batches = [..._batches, ...next.items];
      _currentPage = next.page;
      _totalCount = next.totalCount;
      _hasMore = next.hasNext;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoadingMore = false;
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

  /// Set status filter and re-fetch from page 1. Server-side filter keeps
  /// pagination consistent — the previous local-only filter would silently
  /// hide rows once the dataset spanned more than the first page.
  void setStatusFilter(int? status) {
    _statusFilter = status;
    notifyListeners();
    // Fire-and-forget — the load itself calls notifyListeners on completion.
    loadBatchesPaged(reset: true);
  }

  /// Set search query (local only — call [loadBatchesPaged] to apply).
  /// Setter is decoupled from the network reload so the UI can debounce
  /// keystrokes: bind onChanged to setSearchQuery, onSubmitted to a reload.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clear filters
  void clearFilters() {
    _statusFilter = null;
    _searchQuery = '';
    notifyListeners();
    loadBatchesPaged(reset: true);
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
