import '../../core/utils/arabic_numbers.dart';

/// User-facing text of the commitment log.
abstract final class StreaksStrings {
  static const title = 'سجلّ المداومة';
  static const currentStreak = 'المداومة الحالية';
  static const longestStreak = 'أطول مداومة';
  static const lastWeek = 'آخر سبعة أيام';
  static const noActivityYet = 'ابدأ اليوم بقراءة مقطعٍ واحد، فأحبّ الأعمال إلى الله أدومها وإن قلّ.';
  static const keepGoing = '«أحبُّ الأعمالِ إلى الله أدومُها وإن قلَّ»';
  static const activeDay = 'قرأت في هذا اليوم';
  static const inactiveDay = 'لم تُسجَّل قراءة';

  /// Sunday-first single-letter weekday labels, indexed by [DateTime.weekday] % 7.
  static const _weekdayLetters = ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س'];

  static String weekdayLetter(int weekday) => _weekdayLetters[weekday % 7];

  static String days(int n) => countLabel(n, one: 'يوم واحد', two: 'يومان', few: 'أيام', many: 'يومًا');

  static String items(int n) => countLabel(n, one: 'مقطع واحد', two: 'مقطعان', few: 'مقاطع', many: 'مقطعًا');

  /// Arabic counted noun: ١ → [one], ٢ → [two], ٣–١٠ → «n [few]», otherwise «n [many]».
  static String countLabel(int n, {required String one, required String two, required String few, required String many}) {
    final mod100 = n % 100;
    return switch (n) {
      1 => one,
      2 => two,
      _ when mod100 >= 3 && mod100 <= 10 => '${n.toArabicDigits} $few',
      _ => '${n.toArabicDigits} $many',
    };
  }
}
