const _easternDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

extension ArabicNumbers on int {
  /// 12 -> ١٢
  String get toArabicDigits =>
      toString().split('').map((d) => _easternDigits[int.parse(d)]).join();
}
