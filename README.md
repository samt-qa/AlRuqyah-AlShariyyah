<div align="center">

<img src="assets/icon/app_icon.png" width="112" alt="أيقونة التطبيق" />

# موسوعة الرقية الشرعية

**آيات الرقية والأذكار والأدعية من القرآن والسنة — في تطبيق هادئ، مجاني، بلا إعلانات، ويعمل بدون إنترنت.**

[![تحميل APK](https://img.shields.io/badge/%D8%AA%D8%AD%D9%85%D9%8A%D9%84-APK-1E6B57?style=for-the-badge&logo=android&logoColor=white)](https://github.com/samt-qa/AlRuqyah-AlShariyyah/releases/latest/download/AlRuqyah-AlShariyyah.apk)
[![ادعم المشروع](https://img.shields.io/badge/PayPal-%D8%A7%D8%AF%D8%B9%D9%85%20%D8%A7%D9%84%D9%85%D8%B4%D8%B1%D9%88%D8%B9-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/SamtSoftware)

[![CI](https://github.com/samt-qa/AlRuqyah-AlShariyyah/actions/workflows/ci.yml/badge.svg)](https://github.com/samt-qa/AlRuqyah-AlShariyyah/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/samt-qa/AlRuqyah-AlShariyyah?label=%D8%A7%D9%84%D8%A5%D8%B5%D8%AF%D8%A7%D8%B1)](https://github.com/samt-qa/AlRuqyah-AlShariyyah/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)

</div>

<p align="center">
  <img src="screenshots/home.jpg" width="170" alt="الرئيسية" />
  <img src="screenshots/reader.jpg" width="170" alt="القراءة والتلاوة" />
  <img src="screenshots/tafsir.jpg" width="170" alt="التفسير" />
  <img src="screenshots/share.jpg" width="170" alt="المشاركة كصورة" />
  <img src="screenshots/settings.jpg" width="170" alt="الإعدادات" />
</p>

---

## ⬇️ التحميل السريع

| المنصّة | الرابط |
|---|---|
| أندرويد (APK) | **[تحميل أحدث نسخة](https://github.com/samt-qa/AlRuqyah-AlShariyyah/releases/latest/download/AlRuqyah-AlShariyyah.apk)** |
| كل الإصدارات | [صفحة الإصدارات](https://github.com/samt-qa/AlRuqyah-AlShariyyah/releases) |

> عند التثبيت لأول مرة قد يطلب أندرويد السماح بـ«التثبيت من مصادر غير معروفة» للمتصفح أو مدير الملفات.

## ✨ المزايا

**المحتوى**
- **٣٣ قسمًا** في خمس مجموعات: الرقية الأساسية، الحفظ والتحصين، العلاج، السكينة والطمأنينة، الإيمان والثبات — مع ذكر مصدر كل حديث ودرجته.
- **التفسير الميسر وتفسير السعدي** لكل مقطع، و**ترجمة المعاني** (English · اردو · Indonesia · Français).
- **أسئلة شائعة** في أحكام الرقية بإجابات موجزة موثّقة المصادر.

**القراءة**
- المس المقطع لتعليمه كمقروء — مع اهتزاز وتغيّر لون وزر «تراجع».
- **عدّاد للأذكار المكرّرة** (٣، ٧، ١٠٠ مرة) يعلّم الذكر تلقائيًا عند اكتماله.
- شريط تقدّم القراءة، وزر الرجوع للأعلى، و**وضع التركيز** مع تمرير تلقائي وإبقاء الشاشة مضاءة.
- **المفضلة** للأقسام والنصوص (ضغطة مطوّلة على القسم للتفضيل السريع)، و**بحث ذكي** يتجاهل التشكيل والهمزات ويبحث بالموضوع (مثل: «آيات الخوف»).
- **مشاركة المقطع كصورة** مزخرفة أو كنص.

**الاستماع**
- تلاوة كل مقطع أو القسم كاملًا بأصوات ٩ قرّاء، مع **التكرار** (١، ٣، ٧، ∞) و**التشغيل في الخلفية** وأزرار التحكّم من شاشة القفل.
- **تنزيل التلاوات** للاستماع دون اتصال.

**العادة اليومية**
- **تذكيرات** بأذكار الصباح والمساء والنوم والرقية اليومية، وتذكيرات مخصّصة.
- **خطتي اليومية** مع متابعة الاستمرارية بهدوء ودون أي «تلعيب».
- **ودجات للشاشة الرئيسية**: «آية/ذكر اليوم» و«تابع القراءة».

**المظهر والخصوصية**
- فاتح، داكن، وضع قراءة بلون الورق، و**جدولة الوضع الليلي** تلقائيًا.
- حجم خط النصوص وحجم خط التطبيق كلٌّ على حدة، و**تباعد الأسطر**، واختيار **خط المصحف**.
- **نسخ احتياطي واستعادة** لكل بياناتك في ملف واحد.
- **لا إعلانات، لا حسابات، لا جمع لأي بيانات** — كل شيء على جهازك. ([سياسة الخصوصية](store/PRIVACY.md))

## 🧱 البنية التقنية

```
lib/
├── core/        السمات (فاتح/داكن/قراءة) · الثوابت · أدوات النص العربي
├── data/        النماذج · المستودع · البحث · فهرس السور · التخزين
├── features/    كل ميزة في مجلدها: reader · audio · tafsir · reminders · streaks
│                athkar_counter · share · focus_mode · favorites · search · faq
│                home_widgets · display · backup · support · settings · about
└── shared/      عناصر واجهة مشتركة (AppToast، شريط التقدّم، …)
tool/            convert_docs.py (من ملفات Word إلى JSON) · fetch_tafsir.py
docs/            المصدر التحريري للمحتوى (ملفات Word)
store/           نصوص المتجر وسياسة الخصوصية وملاحظات الإصدار
```

- **Flutter 3.50** مع `material_ui`، وإدارة الحالة بـ `provider` + `shared_preferences`.
- المحتوى يُولَّد من `docs/*.docx` عبر `tool/convert_docs.py`؛ النص القرآني **منسوخ حرفيًا** ولا يُكتب يدويًا.
- أكثر من **١٢٠ اختبارًا** للوحدات، وتحليل وفحص آلي على كل دفعة (GitHub Actions).

## 🛠️ البناء من المصدر

```bash
flutter pub get
flutter test
flutter build apk --release
```

تحديث المحتوى بعد تعديل ملفات Word:

```bash
python tool/convert_docs.py     # يتطلب python-docx
python tool/fetch_tafsir.py     # عند إضافة آيات جديدة
```

للتوقيع بمفتاح النشر: انسخ `android/key.properties.example` إلى `android/key.properties` واملأ القيم (لا يُرفع إلى المستودع)، وإلا يُوقَّع الإصدار بمفتاح التطوير.

## 🤲 ادعم المشروع

التطبيق مجاني وبلا إعلانات، ودعمك يعين على استمراره وتطويره.

[![PayPal](https://img.shields.io/badge/PayPal-Support-00457C?logo=paypal&logoColor=white)](https://paypal.me/SamtSoftware)

ويسعدنا كذلك: ⭐ نجمة للمستودع، أو مشاركة التطبيق، أو [اقتراح/إبلاغ عن خطأ](https://github.com/samt-qa/AlRuqyah-AlShariyyah/issues).

## 📜 الترخيص والمصادر

الشفرة البرمجية مرخّصة بـ **[MIT](LICENSE)**. أما المحتوى المضمَّن من جهات أخرى فيبقى على شروط أصحابه:

| المحتوى | المصدر | الشروط |
|---|---|---|
| النص القرآني (الرسم العثماني) | [Quran.com](https://quran.com) | نصّ موقوف لا يُعدَّل |
| التفسير الميسر | مجمع الملك فهد لطباعة المصحف الشريف (عبر Quran.com API) | مع الإسناد |
| تفسير السعدي | عبر Quran.com API | مع الإسناد |
| ترجمات المعاني | [موسوعة القرآن الكريم QuranEnc.com](https://quranenc.com) | دون تعديل ومع ذكر الإصدار |
| التلاوات | [EveryAyah.com](https://everyayah.com) | تُبثّ أو تُنزَّل عند طلب المستخدم |
| الخطوط | Amiri / Amiri Quran، Scheherazade New، Tajawal | SIL Open Font License |

> **تنبيه:** الرقية سبب من أسباب الشفاء بإذن الله ولا تغني عن الطبيب. المحتوى مجموع من مصادر موثوقة مع ذكر المرجع، ويُرحَّب بأي ملاحظة علمية عبر [Issues](https://github.com/samt-qa/AlRuqyah-AlShariyyah/issues).

<div align="center">

صُنع بعناية في قطر 🇶🇦 — [Samt Software Solutions](https://samt.qa)

</div>
