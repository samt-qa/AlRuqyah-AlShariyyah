/// User-facing copy of the athkar repetition counter.
abstract final class AthkarCounterStrings {
  static const resetCounter = 'إعادة العدّ';

  /// Screen-reader label, e.g. «٢ من ٣ مرات».
  static String progress(String count, String target) => '$count من $target مرات';
}
