/// Form validation utilities
class Validators {
  Validators._();

  /// Validate required field
  static String? required(String? value, [String fieldName = 'Bu alan']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName zorunludur';
    }
    return null;
  }

  /// Validate username
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kullanıcı adı zorunludur';
    }
    if (value.length < 3) {
      return 'Kullanıcı adı en az 3 karakter olmalıdır';
    }
    if (value.length > 50) {
      return 'Kullanıcı adı en fazla 50 karakter olabilir';
    }
    return null;
  }

  /// Validate password
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre zorunludur';
    }
    if (value.length < 6) {
      return 'Şifre en az 6 karakter olmalıdır';
    }
    return null;
  }

  /// Validate TC Kimlik number
  static String? tcKimlik(String? value) {
    if (value == null || value.isEmpty) {
      return 'T.C. Kimlik No zorunludur';
    }
    if (value.length != 11) {
      return 'T.C. Kimlik No 11 haneli olmalıdır';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'T.C. Kimlik No sadece rakamlardan oluşmalıdır';
    }
    if (value.startsWith('0')) {
      return 'T.C. Kimlik No 0 ile başlayamaz';
    }

    // TC Kimlik algorithm validation
    try {
      final digits = value.split('').map(int.parse).toList();

      // 10th digit check
      final sumOdd = digits[0] + digits[2] + digits[4] + digits[6] + digits[8];
      final sumEven = digits[1] + digits[3] + digits[5] + digits[7];
      final digit10 = ((sumOdd * 7) - sumEven) % 10;
      if (digit10 != digits[9]) {
        return 'Geçersiz T.C. Kimlik No';
      }

      // 11th digit check
      final sum10 = digits.sublist(0, 10).reduce((a, b) => a + b);
      if (sum10 % 10 != digits[10]) {
        return 'Geçersiz T.C. Kimlik No';
      }

      return null;
    } catch (e) {
      return 'Geçersiz T.C. Kimlik No';
    }
  }

  /// Validate phone number
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Telefon numarası zorunludur';
    }
    // Remove spaces, dashes, parentheses
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (!RegExp(r'^[0-9]{10,11}$').hasMatch(cleaned)) {
      return 'Geçerli bir telefon numarası giriniz';
    }
    return null;
  }

  /// Validate positive number
  static String? positiveNumber(String? value, [String fieldName = 'Miktar']) {
    if (value == null || value.isEmpty) {
      return '$fieldName zorunludur';
    }
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) {
      return 'Geçerli bir sayı giriniz';
    }
    if (number <= 0) {
      return '$fieldName sıfırdan büyük olmalıdır';
    }
    return null;
  }

  /// Validate percentage (0-100)
  static String? percentage(String? value, [String fieldName = 'Yüzde']) {
    if (value == null || value.isEmpty) {
      return '$fieldName zorunludur';
    }
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) {
      return 'Geçerli bir sayı giriniz';
    }
    if (number < 0 || number > 100) {
      return '$fieldName 0-100 arasında olmalıdır';
    }
    return null;
  }

  /// Validate oil share percentage (max 10%)
  static String? oilSharePercentage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Yağ payı yüzdesi zorunludur';
    }
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) {
      return 'Geçerli bir sayı giriniz';
    }
    if (number < 0 || number > 10) {
      return 'Yağ payı yüzdesi en fazla %10 olabilir';
    }
    return null;
  }
}
