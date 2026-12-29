/// Splits the backend's free-text `requiredDocuments` into list items.
///
/// Separators are new lines, semicolons, bullets and commas (Latin or Arabic)
/// that are not inside parentheses.
List<String> parseDocuments(String? raw) {
  final items = <String>[];
  final current = StringBuffer();
  var depth = 0;

  void flush() {
    final item = current
        .toString()
        .replaceFirst(RegExp(r'^\s*(?:[-*–]|\d+[.)\-])\s*'), '')
        .replaceFirst(RegExp(r'[.\s]+$'), '')
        .trim();
    if (item.isNotEmpty) items.add(item);
    current.clear();
  }

  for (final char in (raw ?? '').split('')) {
    if (char == '(') depth++;
    if (char == ')' && depth > 0) depth--;
    final isComma = char == ',' || char == '،';
    if (char == '\n') {
      depth = 0;
      flush();
    } else if (depth == 0 && (isComma || ';؛•'.contains(char))) {
      flush();
    } else {
      current.write(char);
    }
  }
  flush();
  return items;
}
