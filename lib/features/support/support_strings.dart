/// Copy for the «عن التطبيق» settings section and the privacy policy screen.
abstract final class SupportStrings {
  static const section = 'عن التطبيق';

  static const donate = 'ادعم المطوّر';
  static const donateHint = 'التطبيق مجاني وبلا إعلانات، ودعمك يعين على استمراره وتطويره';
  static const shareApp = 'مشاركة التطبيق';
  static const shareAppHint = 'الدالّ على الخير كفاعله';
  static const shareMessage = 'موسوعة الرقية الشرعية: آيات وأذكار الرقية من القرآن والسنة، '
      'تعمل بلا إنترنت ومجانية بلا إعلانات.\nحمّلها من هنا:';
  static const sourceCode = 'الشفرة المصدرية';
  static const sourceCodeHint = 'مفتوحة المصدر على GitHub';
  static const reportIssue = 'اقتراح أو إبلاغ عن خطأ';
  static const privacy = 'سياسة الخصوصية';
  static const privacyHint = 'لا نجمع أي بيانات';
  static const version = 'الإصدار';
  static const openFailed = 'تعذّر فتح الرابط';

  // Privacy policy (concise Arabic version of store/PRIVACY.md).
  static const privacyIntro = 'نحترم خصوصيتك. صُمِّم هذا التطبيق ليعمل على جهازك دون أن يجمع أي معلومات عنك.';
  static const privacyPoints = [
    (
      title: 'لا نجمع أي بيانات',
      body: 'لا يطلب التطبيق تسجيل دخول، ولا يجمع بيانات شخصية أو إحصاءات استخدام، '
          'ولا يحتوي على إعلانات أو أدوات تتبّع.',
    ),
    (
      title: 'بياناتك على جهازك',
      body: 'التقدّم في القراءة والمفضلة والإعدادات تُحفظ على جهازك فقط، '
          'وتُحذف بحذف التطبيق. النسخة الاحتياطية ملف تنشئه أنت وتتحكم في مكان حفظه.',
    ),
    (
      title: 'الإشعارات محلية',
      body: 'التذكيرات تُجدول على جهازك، ولا تمرّ عبر أي خادم.',
    ),
    (
      title: 'استخدام الشبكة',
      body: 'يعمل المحتوى كاملًا بلا إنترنت. يُستخدم الاتصال فقط عند اختيارك الاستماع إلى '
          'التلاوات أو تنزيلها من موقع everyayah.com، ولا يُرسل معها أي معلومات عنك.',
    ),
    (
      title: 'الروابط الخارجية',
      body: 'روابط الدعم والشفرة المصدرية تُفتح في متصفحك، وتخضع لسياسات تلك المواقع.',
    ),
  ];
  static const privacyContact = 'للاستفسار: ';
}
