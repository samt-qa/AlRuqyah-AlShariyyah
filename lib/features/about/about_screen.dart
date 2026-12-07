import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_numbers.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/section_header.dart';
import '../faq/faq_entry_tile.dart';
import '../tafsir/tafsir_strings.dart';

/// Store-ready "About" copy, kept short and sourced.
abstract final class _AboutContent {
  static const intro =
      'موسوعة جامعة لآيات الرقية الشرعية والأذكار والأدعية المأثورة من القرآن الكريم '
      'والسنة النبوية، مرتّبة في موضوعات متعددة، بخط واضح وتصميم مريح للقراءة.';

  static const hadith = 'اعْرِضُوا عَلَيَّ رُقَاكُمْ، لَا بَأْسَ بِالرُّقَى مَا لَمْ يَكُنْ فِيهِ شِرْكٌ';
  static const hadithSource = 'رواه مسلم (٢٢٠٠)';

  static const rulesIntro = 'أجمع العلماء على جواز الرقى عند اجتماع ثلاثة شروط:';
  static const rules = [
    'أن تكون بكلام الله تعالى أو بأسمائه وصفاته، أو بالأدعية المأثورة.',
    'أن تكون باللسان العربي أو بما يُفهم معناه.',
    'أن يُعتقد أن الرقية لا تؤثّر بذاتها، بل بتقدير الله تعالى.',
  ];
  static const rulesSource = 'ابن حجر، فتح الباري (١٠/١٩٥)';

  static const notes = [
    'الرقية سببٌ من أسباب الشفاء، ولا تُغني عن مراجعة الطبيب.',
    'لا يُحكم بالمسّ أو السحر أو العين بمجرد الأعراض.',
  ];

  static const sources =
      'النص القرآني بالرسم العثماني برواية حفص عن عاصم، والأحاديث من الصحيحين والسنن ومسند أحمد مع ذكر المصدر عند كل نص.';
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.8);
    final bold = body?.copyWith(fontWeight: FontWeight.w700);
    final caption = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.about)),
      body: ListView(
        padding: ContentWidth.padding(context, top: 8, bottom: 32),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset('assets/icon/app_icon_small.png', width: 96, height: 96),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.storeName,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(_AboutContent.intro, textAlign: TextAlign.center, style: body),

          const SectionHeader(title: 'ضوابط الرقية الشرعية', icon: Icons.verified_outlined),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '«${_AboutContent.hadith}»',
                    style: TextStyle(fontFamily: AppFonts.naskh, fontSize: 20, height: 1.8, color: palette.readerText),
                  ),
                  Text(_AboutContent.hadithSource, style: caption),
                  const Divider(height: 28),
                  Text(_AboutContent.rulesIntro, style: bold),
                  const SizedBox(height: 8),
                  for (final (i, rule) in _AboutContent.rules.indexed)
                    _Point(number: i + 1, text: rule, style: bold),
                  Text(_AboutContent.rulesSource, style: caption),
                  const Divider(height: 28),
                  for (final note in _AboutContent.notes) _Point(text: note, style: bold),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const FaqEntryTile(),

          const SectionHeader(title: 'المصادر', icon: Icons.library_books_outlined),
          Text(_AboutContent.sources, style: body),
          Text(TafsirStrings.attribution, style: caption),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.text, required this.style, this.number});

  final String text;
  final TextStyle? style;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final accent = context.palette.gold;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: number == null
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Icon(Icons.circle, size: 8, color: accent),
                  )
                : Text('${number!.toArabicDigits}.', style: style?.copyWith(color: accent)),
          ),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
