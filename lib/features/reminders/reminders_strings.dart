/// User-facing text of the daily plan and reminders.
abstract final class RemindersStrings {
  static const dailyPlan = 'خطتي اليومية';
  static const reminders = 'التذكيرات';
  static const todayPlan = 'ورد اليوم';
  static const planEmpty = 'فعّل تذكيرًا واحدًا على الأقل ليظهر وردك اليومي هنا.';
  static const startToday = 'ابدأ وردك اليوم بإذن الله';
  static const readToday = 'قرأت اليوم';
  static const addReminder = 'إضافة تذكير';
  static const chooseVolume = 'اختر المجلد';
  static const deleteReminder = 'حذف التذكير';
  static const reminderDeleted = 'حُذف التذكير';
  static const changeTime = 'تغيير الوقت';
  static const reminderOn = 'سيصلك التذكير يوميًا بإذن الله';
  static const permissionDenied = 'لم يُسمح بالإشعارات، يمكنك تفعيلها من إعدادات الجهاز';
  static const openSettings = 'الإعدادات';
  static const restartWird = 'بدء الورد من جديد';
  static const restartWirdBody = 'ستُزال علامات القراءة في هذا المجلد لتبدأ ورد اليوم من أوله. هل تريد المتابعة؟';
  static const restart = 'ابدأ من جديد';
  static const cancel = 'إلغاء';

  // Notification channel (shown in the system notification settings).
  static const channelName = 'التذكيرات اليومية';
  static const channelDescription = 'تذكير لطيف بأذكار اليوم والرقية الشرعية';

  // Preset reminders.
  static const morningTitle = 'أذكار الصباح';
  static const morningBody = 'أصبحنا وأصبح الملك لله، حان وقت أذكار الصباح، حصّن يومك بذكر الله.';
  static const eveningTitle = 'أذكار المساء';
  static const eveningBody = 'أمسينا وأمسى الملك لله، دقائق مع أذكار المساء تحفظك بإذن الله.';
  static const sleepTitle = 'رقية قبل النوم';
  static const sleepBody = 'قبل أن تنام: آيات وأدعية النوم، لنومٍ هادئ في حفظ الله.';
  static const dailyRuqyaTitle = 'الرقية الشرعية اليومية';
  static const dailyRuqyaBody = 'وردك من الرقية الشرعية ينتظرك، ﴿وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ﴾';

  static String customBody(String title) => 'حان وقت وردك: $title';
}
