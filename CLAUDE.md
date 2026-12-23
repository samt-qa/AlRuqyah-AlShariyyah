# موسوعة الرقية الشرعية (Flutter، `com.samt.ruqya`)

- قبل أي رفع: `flutter analyze` و`flutter test`. رقم الإصدار في `pubspec.yaml` يجب أن يطابق `AppInfo.version`.
- iOS: `ios/build-appstore.sh [--upload]` يبني أرشيفاً بلا توقيع ثم يوقّعه بمفتاح API من `ios/asc_api.env` (خارج git؛ المثال في `ios/asc_api.env.example`). يلزم مفتاح بصلاحية Admin.
- بيانات المتجر والخطوات: `store/ios/README.md`، والسكربتات في `tool/asc/`.
- المستودع عام: لا مفاتيح ولا بيانات تواصل شخصية فيه.
