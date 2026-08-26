abstract final class Validators {
  static const String emailPattern =
      r'''([-!#-'*+/-9=?A-Z^-~]+(\.[-!#-'*+/-9=?A-Z^-~]+)*|("([]!#-[^-~ \t]|(\\[\t -~]))+"))@([-!#-'*+/-9=?A-Z^-~]+(\.[-!#-'*+/-9=?A-Z^-~]+)*|\[[\t -Z^-~]*])''';

  static String? cardNumber(String? value) {
    if (value != null) {
      final String cardNumber = value.trim();
      return int.tryParse(cardNumber) != null ? null : '';
    }
    return '';
  }

  static String? password(String? value) {
    if (value != null) {
      final String password = value.trim();
      return password.length < 8 ? '' : null;
    }
    return '';
  }

  static String? email(String? value) {
    if (value == null) return '';
    if (value.isEmpty) return '';
    return RegExp(Validators.emailPattern).hasMatch(value) ? null : '';
  }

  static String? code(String? value) {
    if (value == null) return '';
    if (value.trim().isEmpty) return '';
    return value.trim().length == 6 ? null : '';
  }

  static bool isLengthValid({
    required int length,
    String? value,
  }) {
    return (value?.trim().length ?? 0) == length;
  }

  static bool isMinLengthValid({
    required int length,
    String? value,
  }) {
    return (value?.trim().length ?? 0) >= length;
  }

  static bool isMaxLengthValid({
    required int length,
    String? value,
  }) {
    return (value?.trim().length ?? 0) <= length;
  }

  static bool isNumber(String? value) {
    return num.tryParse(value ?? '') != null;
  }
}
