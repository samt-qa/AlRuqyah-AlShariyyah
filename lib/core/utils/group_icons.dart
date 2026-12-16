import 'package:material_ui/material_ui.dart';

/// Maps catalog icon keys (data) to Material icons (presentation).
/// Icons are kept neutral and respectful: no religious symbols from other traditions
/// (e.g. lotus, meditation poses).
IconData groupIcon(String key) => switch (key) {
      'spa' => Icons.menu_book_rounded, // الرقية الأساسية
      'shield' => Icons.shield_rounded, // الأذكار والتحصين
      'healing' => Icons.health_and_safety_rounded, // العلاج بالرقية
      'self' => Icons.favorite_rounded, // راحة النفس
      'star' => Icons.nights_stay_rounded, // معاني إيمانية
      'topics' => Icons.auto_stories_rounded, // موضوعات قرآنية
      _ => Icons.menu_book_rounded,
    };
