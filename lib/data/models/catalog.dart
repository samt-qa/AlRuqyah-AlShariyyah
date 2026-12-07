import 'package:flutter/foundation.dart';

@immutable
class VolumeSummary {
  const VolumeSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.ayatCount,
    required this.passageCount,
    required this.athkarCount,
  });

  factory VolumeSummary.fromJson(Map<String, dynamic> json) => VolumeSummary(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String,
        ayatCount: json['ayatCount'] as int,
        passageCount: json['passageCount'] as int,
        athkarCount: json['athkarCount'] as int,
      );

  final int id;
  final String title;
  final String description;
  final int ayatCount;

  /// Number of Quran passages (each one is marked as read as a whole).
  final int passageCount;
  final int athkarCount;

  /// Every markable item in the volume: Quran passages + athkar.
  int get totalItems => passageCount + athkarCount;
}

@immutable
class VolumeGroup {
  const VolumeGroup({required this.id, required this.title, required this.icon, required this.volumes});

  factory VolumeGroup.fromJson(Map<String, dynamic> json) => VolumeGroup(
        id: json['id'] as String,
        title: json['title'] as String,
        icon: json['icon'] as String,
        volumes: (json['volumes'] as List)
            .map((v) => VolumeSummary.fromJson(v as Map<String, dynamic>))
            .toList(growable: false),
      );

  final String id;
  final String title;
  final String icon;
  final List<VolumeSummary> volumes;
}

@immutable
class Catalog {
  const Catalog({
    required this.groups,
  });

  factory Catalog.fromJson(Map<String, dynamic> json) => Catalog(
        groups: (json['groups'] as List)
            .map((g) => VolumeGroup.fromJson(g as Map<String, dynamic>))
            .toList(growable: false),
      );

  final List<VolumeGroup> groups;

  VolumeSummary? volumeById(int id) {
    for (final group in groups) {
      for (final volume in group.volumes) {
        if (volume.id == id) return volume;
      }
    }
    return null;
  }
}
