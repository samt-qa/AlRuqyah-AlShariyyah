import 'package:flutter/foundation.dart';

/// A reciter whose per-ayah recordings are served by everyayah.com under [folder].
@immutable
class Reciter {
  const Reciter({required this.folder, required this.name});

  /// Folder name on everyayah.com; also the stable id used in preferences and on disk.
  final String folder;
  final String name;

  /// Every folder below was verified to exist on everyayah.com.
  static const all = [
    Reciter(folder: 'Alafasy_128kbps', name: 'مشاري راشد العفاسي'),
    Reciter(folder: 'Ghamadi_40kbps', name: 'سعد الغامدي'),
    Reciter(folder: 'MaherAlMuaiqly128kbps', name: 'ماهر المعيقلي'),
    Reciter(folder: 'Abdurrahmaan_As-Sudais_192kbps', name: 'عبد الرحمن السديس'),
    Reciter(folder: 'Saood_ash-Shuraym_128kbps', name: 'سعود الشريم'),
    Reciter(folder: 'Yasser_Ad-Dussary_128kbps', name: 'ياسر الدوسري'),
    Reciter(folder: 'Abdul_Basit_Murattal_192kbps', name: 'عبد الباسط عبد الصمد (مرتل)'),
    Reciter(folder: 'Husary_128kbps', name: 'محمود خليل الحصري'),
    Reciter(folder: 'Minshawy_Murattal_128kbps', name: 'محمد صديق المنشاوي (مرتل)'),
  ];

  static Reciter get fallback => all.first;

  /// The reciter stored under [folder], or [fallback] when unknown.
  static Reciter byFolder(String? folder) =>
      all.firstWhere((r) => r.folder == folder, orElse: () => fallback);

  @override
  bool operator ==(Object other) => other is Reciter && other.folder == folder;

  @override
  int get hashCode => folder.hashCode;
}
