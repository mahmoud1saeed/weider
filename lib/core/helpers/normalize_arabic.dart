String normalizeArabic(String text) {
  return text
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp(r'[ًٌٍَُِّْ]'), '');
}
