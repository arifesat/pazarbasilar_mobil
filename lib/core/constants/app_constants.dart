/// Application-wide constants
class AppConstants {
  AppConstants._();

  /// App name
  static const String appName = 'Pazarbasilar';

  /// Secure storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String apiUrlKey = 'api_url';

  /// Inactivity timeout (minutes)
  static const int inactivityTimeoutMinutes = 5;

  /// Token refresh threshold (minutes before expiry)
  static const int tokenRefreshThresholdMinutes = 2;

  /// Pagination
  static const int defaultPageSize = 20;

  /// Date formats
  static const String dateFormat = 'dd.MM.yyyy';
  static const String dateTimeFormat = 'dd.MM.yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';

  /// Olive batch status values
  static const Map<int, String> batchStatusNames = {
    0: 'Bekliyor',
    1: 'Üretimde',
    2: 'Tamamlandı',
    3: 'Teslime Hazır',
    4: 'Teslim Edildi',
    5: 'İptal Edildi',
  };

  /// Production status values
  static const Map<int, String> productionStatusNames = {
    0: 'Planlandı',
    1: 'Devam Ediyor',
    2: 'Tamamlandı',
    3: 'İptal Edildi',
  };

  /// User role values
  static const Map<int, String> userRoleNames = {
    0: 'Admin',
    1: 'Depo Personeli',
    2: 'Üretim Personeli',
  };

  /// Payment type values
  static const Map<int, String> paymentTypeNames = {
    0: 'Nakit',
    1: 'Yağ Payı',
  };
}
