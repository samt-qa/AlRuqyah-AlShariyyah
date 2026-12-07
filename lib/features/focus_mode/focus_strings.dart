/// User-facing copy of the focus (continuous reading) mode.
abstract final class FocusStrings {
  static const enter = 'وضع التركيز';
  static const exit = 'الخروج من وضع التركيز';
  static const play = 'تمرير تلقائي';
  static const pause = 'إيقاف التمرير';
  static const slower = 'أبطأ';
  static const faster = 'أسرع';

  /// Speed badge, e.g. «السرعة ٣».
  static String speed(String level) => 'السرعة $level';
}
