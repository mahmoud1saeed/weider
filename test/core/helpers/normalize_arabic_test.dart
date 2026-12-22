import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/helpers/normalize_arabic.dart';

void main() {
  group('normalizeArabic', () {
    test('normalizes alef variants (أ, إ, آ) to ا', () {
      expect(normalizeArabic('أحمد إبراهيم آدم'), 'احمد ابراهيم ادم');
    });

    test('normalizes alef maqsura (ى) to ي', () {
      expect(normalizeArabic('مصطفى على'), 'مصطفي علي');
    });

    test('strips Arabic diacritics (tashkeel)', () {
      expect(normalizeArabic('مُحَمَّدٌ سَعِيدْ'), 'محمد سعيد');
    });

    test('trims outer whitespace and lowercases Latin text', () {
      expect(normalizeArabic('  John DOE  '), 'john doe');
    });

    test('handles empty and whitespace-only strings', () {
      expect(normalizeArabic(''), '');
      expect(normalizeArabic('   '), '');
    });
  });
}
