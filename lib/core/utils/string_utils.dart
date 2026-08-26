abstract final class StringUtils {
  static String firstAndLastName(String? name) {
    if (name == null) return '';
    final List<String> names = name.split(' ');
    return '${names.first} ${names.last}';
  }
}
