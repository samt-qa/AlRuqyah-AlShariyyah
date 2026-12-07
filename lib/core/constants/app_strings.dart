/// All user-facing copy in one place.
abstract final class AppStrings {
  static const appName = 'الرقية الشرعية';
  static const storeName = 'موسوعة الرقية الشرعية';

  static const settings = 'الإعدادات';
  static const about = 'عن الموسوعة';
  static const appearance = 'المظهر';
  static const fontSizes = 'حجم الخط';
  static const reading = 'القراءة';
  static const appearanceAndFont = 'المظهر والخط';
  static const personalize = 'التخصيص';
  static const appSection = 'التطبيق';
  static const readingHint = 'الاهتزاز وترجمة المعاني';
  static const backupHint = 'احفظ تقدّمك ومفضلتك أو استعدها';
  static const remindersOff = 'لا توجد تذكيرات مفعّلة';
  static String remindersOn(String count) => 'التذكيرات المفعّلة: $count';
  static const themeSystem = 'تلقائي';
  static const themeLight = 'فاتح';
  static const themeDark = 'داكن';
  static const themeReading = 'قراءة';
  static const quranFont = 'نص الآيات والأذكار';
  static const appFont = 'خط التطبيق (العناوين والقوائم)';
  static const preview = 'معاينة';
  static const resetDefaults = 'استعادة الافتراضي';
  static const haptics = 'الاهتزاز عند تعليم المقروء';
  static const tapToMarkHint = 'المس قالب الآيات أو الذكر لتعليمه كمقروء، والمس مجددًا لإلغاء التعليم.';

  static const markedRead = 'عُلِّمت كمقروءة';
  static const unmarked = 'أُلغي التعليم';
  static const undo = 'تراجع';
  static const resetProgress = 'إعادة ضبط التقدّم';
  static const resetProgressConfirm = 'سيُلغى تعليم جميع النصوص المقروءة في هذا القسم.';
  static const cancel = 'إلغاء';
  static const confirm = 'تأكيد';
  static String readProgress(String done, String total) => 'قرأت $done من $total';
  static const readComplete = 'أتممت القسم';
  static const progressCleared = 'أُعيد ضبط التقدّم';
  static const copied = 'نُسخ النص';
  static const completed = 'أتممت قراءة هذا القسم، تقبّل الله منك';

  static const ayah = 'آية';
  static const athkar = 'ذكر ودعاء';
  static const source = 'المصدر';
  static const continueReading = 'تابع القراءة';
  static const listView = 'عرض كقائمة';
  static const gridView = 'عرض كمربعات';
  static const backToTop = 'العودة للأعلى';
  static const loadError = 'تعذّر تحميل المحتوى';

  // Search
  static const search = 'بحث';
  static const searchHint = 'ابحث في الآيات والأذكار…';
  static const searchStartHint = 'اكتب حرفين على الأقل للبحث في الآيات والأحاديث والأدعية';
  static const searchNoResults = 'لا توجد نتائج';
  static const searchSections = 'الأقسام';
  static const searchTexts = 'النصوص';
  static const clear = 'مسح';

  // Favorites
  static const tabHome = 'الرئيسية';
  static const tabFavorites = 'المفضلة';
  static const favoritesTitle = 'المفضلة';
  static const favoritesEmpty = 'لا توجد عناصر في المفضلة';
  static const favoritesEmptyHint = 'اضغط مطولًا على أي قسم أو آية أو ذكر لإضافته إلى المفضلة';
  static const savedVolumes = 'الأقسام المحفوظة';
  static const savedItems = 'النصوص المحفوظة';
  static const removedFromFavorites = 'أُزيل من المفضلة';
  static const addToFavorites = 'إضافة إلى المفضلة';
  static const addedToFavorites = 'أُضيف إلى المفضلة';
  static const copy = 'نسخ النص';
  static const removeFromFavorites = 'إزالة من المفضلة';
}
