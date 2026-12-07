import '../../core/utils/arabic_numbers.dart';
import 'data/playlist_layout.dart';

/// User-facing copy of the audio recitation feature.
abstract final class AudioStrings {
  static const sectionTitle = 'التلاوة الصوتية';
  static const reciter = 'القارئ';
  static const chooseReciter = 'اختر القارئ';
  static const defaultRepeat = 'تكرار المقطع';
  static const repeatHint = 'عدد مرات تكرار كل مقطع عند الاستماع';
  static const repeatForeverLabel = 'تكرار دائم';
  static const loopPlaylist = 'تكرار القائمة كاملة';
  static const downloads = 'التنزيلات';
  static const downloadsHint = 'نزّل التلاوات للاستماع دون اتصال بالإنترنت';

  static const playVolume = 'استمع إلى القسم';
  static const resume = 'متابعة';
  static const changeReciter = 'تغيير القارئ';
  static String volumeSummary(String reciter, int ayat) => '$reciter · ${ayat.toArabicDigits} آية';
  static const playPassage = 'استمع للمقطع';
  static const pause = 'إيقاف مؤقت';
  static const play = 'تشغيل';
  static const next = 'المقطع التالي';
  static const previous = 'المقطع السابق';
  static const stop = 'إيقاف التلاوة';
  static const repeat = 'التكرار';
  static const noPassages = 'لا توجد آيات للاستماع في هذا القسم';
  static const playbackError = 'تعذّر تشغيل التلاوة، تحقّق من الاتصال أو نزّل التلاوات مسبقًا';
  static const notificationChannel = 'التلاوة الصوتية';

  /// «مرة واحدة», «٣ مرات», «تكرار دائم».
  static String repeatLabel(int count) => switch (count) {
        repeatForever => repeatForeverLabel,
        1 => 'مرة واحدة',
        _ => '${count.toArabicDigits} مرات',
      };

  /// Compact form for segmented controls: «١», «٣», «∞».
  static String repeatShort(int count) => count == repeatForever ? '∞' : count.toArabicDigits;

  // Downloads screen
  static const downloadAll = 'تنزيل جميع الأقسام';
  static const deleteAll = 'حذف تنزيلات هذا القارئ';
  static const deleteAllConfirm = 'ستُحذف جميع التلاوات المنزّلة لهذا القارئ من الجهاز.';
  static const deleteVolumeConfirm = 'ستُحذف التلاوات المنزّلة لهذا القسم من الجهاز.';
  static const delete = 'حذف';
  static const cancel = 'إلغاء';
  static const download = 'تنزيل';
  static const cancelDownload = 'إلغاء التنزيل';
  static const volumes = 'الأقسام';
  static const usedSpace = 'المساحة المستخدمة';
  static const downloaded = 'تم التنزيل';
  static const downloadDone = 'اكتمل التنزيل';
  static const downloadCancelled = 'أُلغي التنزيل';
  static const downloadFailed = 'تعذّر إكمال التنزيل، تحقّق من الاتصال وحاول مجددًا';
  static const deleted = 'حُذفت التلاوات';
  static const busy = 'يوجد تنزيل جارٍ، انتظر حتى ينتهي أو ألغِه';
  static const megabyte = 'ميغابايت';
  static String ayatProgress(String done, String total) => '$done من $total آية';
}
