import 'package:dalleni/core/utils_documents.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('splits on the Arabic comma', () {
    expect(parseDocuments('شهادة الميلاد، إثبات محل الإقامة'), [
      'شهادة الميلاد',
      'إثبات محل الإقامة',
    ]);
  });

  test('handles numbered lines and keeps parentheses together', () {
    expect(parseDocuments('1. ID (front, back)\n2) Two photos.'), [
      'ID (front, back)',
      'Two photos',
    ]);
  });

  test('is empty for missing text', () {
    expect(parseDocuments(null), <String>[]);
  });
}
