# النشر على App Store

| الحقل | القيمة |
|---|---|
| معرّف الحزمة | `com.samt.ruqya` |
| معرّف التطبيق عند Apple | `6851137662` |
| الاسم | الرقية الشرعية: أذكار وتحصين («موسوعة الرقية الشرعية» محجوز لتطبيق آخر) |
| التصنيف العمري | 12+ (محتوى صحي خفيف) |
| التوفر | 147 بلداً، بلا الاتحاد الأوروبي والصين (السبب في `tool/asc/setup_app.py`) |
| الفئة | المراجع (Reference)، والثانوية: الكتب (Books) |
| اللغة الأساسية | العربية (`ar-SA`)، ومعها `en-US` |
| السعر | مجاني |
| خصوصية التطبيق | Data Not Collected |
| سياسة الخصوصية | https://samt-qa.github.io/AlRuqyah-AlShariyyah/privacy.html |
| التشفير | `ITSAppUsesNonExemptEncryption = false` في `Info.plist` |

## الملفات
- `store_meta.json`: الاسم والعنوان الفرعي والكلمات المفتاحية والنص الترويجي.
- `description_ar.txt` و`description_en.txt`: الوصف (بلا ذكر الودجات، فهي لأندرويد فقط، وبلا رموز تعبيرية لأن Apple ترفضها).
- `review_notes.txt`: ملاحظات المراجعة.
- `whats_new/<الإصدار>.json`: «ما الجديد» بالشكل `{"ar-SA": "...", "en-US": "..."}`. Apple لا تقبله في أول إصدار.
- `screenshots/iphone_6.9` (1320×2868) و`screenshots/ipad_13` (2064×2752): صور PNG بلا شفافية.

## البناء والرفع
1. انسخ `ios/asc_api.env.example` إلى `ios/asc_api.env` واملأه بمفتاح صلاحيته Admin (الملف خارج git).
2. ارفع رقم البناء في `pubspec.yaml`، وطابق `AppInfo.version` مع رقم الإصدار.
3. `flutter analyze` ثم `flutter test`.
4. `ios/build-appstore.sh --upload` (أو بلا `--upload` لملف ipa فقط).
5. `python tool/asc/status.py` حتى تصير حالة البناء `VALID`.
6. `python tool/asc/release.py <الإصدار> <رقم البناء> --screenshots`، وبعد المراجعة أعد الأمر مع `--submit`.

`tool/asc/setup_app.py` ضبط الفئة والتصنيف العمري والسعر والتوفر مرة واحدة. قسم الخصوصية يُعبّأ من الموقع فقط.

سكربتات `tool/asc` تعمل ببيئة `~/.appstoreconnect/venv/bin/python`. بيانات تواصل المراجعة تُمرَّر أول مرة بالمتغيرات `ASC_CONTACT_FIRST/LAST/PHONE/EMAIL`، فالمستودع عام.

## فروق iOS عن أندرويد
- رابط التبرع (PayPal) مخفي: القاعدة 3.1.1 تمنع التبرع للمطوّر خارج الشراء داخل التطبيق.
- «مشاركة التطبيق» ترسل رابط موقع المشروع بدل ملف APK.
- لا توجد ودجات للشاشة الرئيسية.
- مجلد التلاوات المنزّلة مستثنى من نسخ iCloud الاحتياطي.
