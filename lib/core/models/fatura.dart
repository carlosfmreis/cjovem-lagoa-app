class Fatura {
  final int partnerNif;
  final int userNif;
  final double amount;
  final String actud;
  final int date;

  Fatura({
    required this.partnerNif,
    required this.userNif,
    required this.amount,
    required this.actud,
    required this.date,
  });

  factory Fatura.fromString(String input) {
    Map<String, String> parsedMap = _parseStringToMap(input);

    return Fatura(
      partnerNif: int.tryParse(parsedMap['A'] ?? '0') ?? 0,
      userNif: int.tryParse(parsedMap['B'] ?? '0') ?? 0,
      amount: double.tryParse(parsedMap['O'] ?? '0.0') ?? 0.0,
      actud: parsedMap['H'] ?? '',
      date: int.tryParse(parsedMap['F'] ?? '0') ?? 0,
    );
  }

  static Map<String, String> _parseStringToMap(String input) {
    Map<String, String> map = {};
    List<String> pairs = input.split('*');
    for (String pair in pairs) {
      List<String> keyValue = pair.split(':');
      if (keyValue.length == 2) {
        map[keyValue[0]] = keyValue[1];
      }
    }
    return map;
  }
}
