import 'backup_codec.dart';

/// Copy for the «النسخ الاحتياطي» settings section.
abstract final class BackupStrings {
  static const section = 'النسخ الاحتياطي';

  static const exportTitle = 'تصدير نسخة احتياطية';
  static const exportHint = 'التقدّم والمفضلة والإعدادات في ملف واحد';
  static const importTitle = 'استعادة نسخة احتياطية';
  static const importHint = 'من ملف تصدير سابق';

  static const saveToDevice = 'حفظ في الجهاز';
  static const shareFile = 'مشاركة الملف';
  static const shareSubject = 'نسخة احتياطية — الرقية الشرعية';
  static const exported = 'حُفظت النسخة الاحتياطية';
  static const exportFailed = 'تعذّر تصدير النسخة الاحتياطية';

  static const confirmTitle = 'استعادة النسخة الاحتياطية؟';
  static String confirmBody(String date, String count) =>
      'نسخة بتاريخ $date تحتوي على $count عنصرًا من البيانات.\n'
      'ستحلّ محلّ تقدّمك ومفضلتك وإعداداتك الحالية، ولا يمكن التراجع عن ذلك.';
  static const restore = 'استعادة';
  static const cancel = 'إلغاء';
  static const restored = 'استُعيدت بياناتك بنجاح';
  static const restoredBody = 'سيُعاد تحميل التطبيق الآن لتظهر بياناتك المستعادة.';
  static const ok = 'حسنًا';
  static const readFailed = 'تعذّرت قراءة الملف';

  static String error(BackupError error) => switch (error) {
        BackupError.unreadable => 'الملف ليس نسخة احتياطية صالحة',
        BackupError.foreign => 'هذا الملف ليس نسخة احتياطية من هذا التطبيق',
        BackupError.tooNew => 'هذه النسخة من إصدار أحدث، حدّث التطبيق ثم أعد المحاولة',
        BackupError.corrupted => 'ملف النسخة الاحتياطية تالف',
      };
}
