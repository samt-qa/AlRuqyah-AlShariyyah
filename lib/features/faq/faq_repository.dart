import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A reference backing an FAQ answer: a hadith/book citation, optionally with a fatwa link.
@immutable
class FaqSource {
  const FaqSource({required this.label, this.url});

  factory FaqSource.fromJson(Map<String, dynamic> json) =>
      FaqSource(label: json['label'] as String, url: json['url'] as String?);

  final String label;
  final String? url;
}

@immutable
class FaqItem {
  const FaqItem({required this.question, required this.answer, required this.sources});

  factory FaqItem.fromJson(Map<String, dynamic> json) => FaqItem(
        question: json['q'] as String,
        answer: json['a'] as String,
        sources: (json['sources'] as List)
            .map((s) => FaqSource.fromJson(s as Map<String, dynamic>))
            .toList(growable: false),
      );

  final String question;
  final String answer;
  final List<FaqSource> sources;
}

@immutable
class Faq {
  const Faq({required this.intro, required this.items});

  factory Faq.fromJson(Map<String, dynamic> json) => Faq(
        intro: json['intro'] as String,
        items: (json['items'] as List)
            .map((i) => FaqItem.fromJson(i as Map<String, dynamic>))
            .toList(growable: false),
      );

  final String intro;
  final List<FaqItem> items;
}

/// Loads the bundled FAQ (`assets/data/faq.json`) once and caches it.
class FaqRepository {
  FaqRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/data/faq.json';

  final AssetBundle _bundle;
  Future<Faq>? _faq;

  Future<Faq> load() => _faq ??= _bundle
      .loadString(assetPath)
      .then((raw) => Faq.fromJson(jsonDecode(raw) as Map<String, dynamic>));
}
