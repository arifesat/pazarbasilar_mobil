/// API configuration constants
class ApiConstants {
  ApiConstants._();

  /// Default API base URL.
  /// - Android emulator → use 10.0.2.2 (host machine's loopback gateway)
  /// - iOS simulator    → use 127.0.0.1 or localhost
  /// - Physical device  → use your computer's LAN IP, e.g. 192.168.1.100
  ///   (and make sure Windows Firewall allows TCP 5000 from LAN)
  /// In-app override: AuthProvider.setApiUrl(...) saves to secure storage.
  static const String defaultBaseUrl = 'http://10.0.2.2:5000';

  /// API version prefix
  static const String apiPrefix = '/api';

  /// Auth endpoints
  static const String login = '$apiPrefix/auth/login';
  static const String validateToken = '$apiPrefix/auth/validate';
  static const String refreshToken = '$apiPrefix/auth/refresh';
  static const String revokeToken = '$apiPrefix/auth/revoke';
  static const String logoutAll = '$apiPrefix/auth/logout-all';
  static const String changePassword = '$apiPrefix/auth/change-password';

  /// User endpoints
  static const String users = '$apiPrefix/users';

  /// Customer endpoints
  static const String customers = '$apiPrefix/customers';
  static String customerDetail(int id) => '$customers/$id/detail';
  static String customerSearch(String term) => '$customers/search?term=$term';
  static String customerByTc(String tc) => '$customers/tc/$tc';

  /// Batch endpoints
  static const String batches = '$apiPrefix/batches';
  static const String batchesPaged = '$batches/paged';
  static String batchDetail(int id) => '$batches/$id/detail';
  static String batchByBarcode(String barcode) => '$batches/barcode/$barcode';
  static String batchByNumber(String number) => '$batches/number/$number';
  static String batchesByCustomer(int customerId) =>
      '$batches/customer/$customerId';
  static String batchesByStatus(String status) => '$batches/status/$status';
  static const String batchesWaiting = '$batches/waiting';
  static const String batchesToday = '$batches/today';
  static String batchStatus(int id) => '$batches/$id/status';

  /// Production endpoints
  static const String production = '$apiPrefix/production';
  static String productionDetail(int id) => '$production/$id/detail';
  static String productionByDate(String date) => '$production/date/$date';
  static const String productionToday = '$production/today';
  static String dailyProductionReport(String date) =>
      '$production/daily-report/$date';
  static String productionStatus(int id) => '$production/$id/status';
  static String productionComplete(int id) => '$production/$id/complete';

  /// Payment endpoints
  static const String payments = '$apiPrefix/payments';
  static String paymentDetail(int id) => '$payments/$id';
  static String paymentByBatch(int batchId) => '$payments/batch/$batchId';

  /// Report endpoints
  static const String reports = '$apiPrefix/reports';
  static const String dashboard = '$reports/dashboard';
  static String dailyReport(String date) => '$reports/daily/$date';
  static String weeklyReport(String weekStart) => '$reports/weekly/$weekStart';
  static String monthlyReport(int year, int month) =>
      '$reports/monthly/$year/$month';
  static const String pendingBatches = '$reports/pending-batches';

  /// Timeout settings
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
