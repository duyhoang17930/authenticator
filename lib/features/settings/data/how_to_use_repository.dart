import 'dart:convert';

import 'package:flutter/services.dart';

class HowToUseRepository {
  static const assetPath = 'assets/how_to_use/how_to_use_content.json';

  Future<HowToUseContentBundle> load() async {
    final rawJson = await rootBundle.loadString(assetPath);
    return HowToUseContentBundle.fromJson(
      jsonDecode(rawJson) as Map<String, dynamic>,
    );
  }
}

class HowToUseContentBundle {
  const HowToUseContentBundle({
    required this.generatedAt,
    required this.collections,
  });

  factory HowToUseContentBundle.fromJson(Map<String, dynamic> json) {
    return HowToUseContentBundle(
      generatedAt: json['generatedAt'] as String? ?? '',
      collections:
          (json['collections'] as List<dynamic>? ?? const [])
              .map(
                (entry) => HowToUseCollection.fromJson(
                  entry as Map<String, dynamic>,
                ),
              )
              .toList(growable: false),
    );
  }

  final String generatedAt;
  final List<HowToUseCollection> collections;

  HowToUseCollection collectionById(String id) {
    return collections.firstWhere((collection) => collection.id == id);
  }
}

class HowToUseCollection {
  const HowToUseCollection({
    required this.id,
    required this.title,
    required this.sourceUrl,
    required this.description,
    required this.sections,
  });

  factory HowToUseCollection.fromJson(Map<String, dynamic> json) {
    return HowToUseCollection(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      sourceUrl: json['sourceUrl'] as String? ?? '',
      description: json['description'] as String? ?? '',
      sections:
          (json['sections'] as List<dynamic>? ?? const [])
              .map(
                (entry) => HowToUseCollectionSection.fromJson(
                  entry as Map<String, dynamic>,
                ),
              )
              .toList(growable: false),
    );
  }

  final String id;
  final String title;
  final String sourceUrl;
  final String description;
  final List<HowToUseCollectionSection> sections;
}

class HowToUseCollectionSection {
  const HowToUseCollectionSection({
    required this.id,
    required this.title,
    required this.articles,
  });

  factory HowToUseCollectionSection.fromJson(Map<String, dynamic> json) {
    return HowToUseCollectionSection(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      articles:
          (json['articles'] as List<dynamic>? ?? const [])
              .map(
                (entry) =>
                    HowToUseArticle.fromJson(entry as Map<String, dynamic>),
              )
              .toList(growable: false),
    );
  }

  final String id;
  final String title;
  final List<HowToUseArticle> articles;
}

class HowToUseArticle {
  const HowToUseArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.publishedAtLabel,
    required this.sourceUrl,
    required this.kind,
    required this.heroImageAssetPath,
    required this.heroImageAlt,
    required this.blocks,
    required this.steps,
  });

  factory HowToUseArticle.fromJson(Map<String, dynamic> json) {
    return HowToUseArticle(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      publishedAtLabel: json['publishedAtLabel'] as String?,
      sourceUrl: json['sourceUrl'] as String? ?? '',
      kind: json['kind'] as String? ?? 'faq',
      heroImageAssetPath: json['heroImageAssetPath'] as String?,
      heroImageAlt: json['heroImageAlt'] as String?,
      blocks:
          (json['blocks'] as List<dynamic>? ?? const [])
              .map(
                (entry) => HowToUseContentBlock.fromJson(
                  entry as Map<String, dynamic>,
                ),
              )
              .toList(growable: false),
      steps:
          (json['steps'] as List<dynamic>? ?? const [])
              .map(
                (entry) => HowToUseArticleStep.fromJson(
                  entry as Map<String, dynamic>,
                ),
              )
              .toList(growable: false),
    );
  }

  final String id;
  final String title;
  final String summary;
  final String? publishedAtLabel;
  final String sourceUrl;
  final String kind;
  final String? heroImageAssetPath;
  final String? heroImageAlt;
  final List<HowToUseContentBlock> blocks;
  final List<HowToUseArticleStep> steps;
}

class HowToUseArticleStep {
  const HowToUseArticleStep({
    required this.badgeLabel,
    required this.title,
    required this.blocks,
  });

  factory HowToUseArticleStep.fromJson(Map<String, dynamic> json) {
    return HowToUseArticleStep(
      badgeLabel: json['badgeLabel'] as String? ?? '',
      title: json['title'] as String? ?? '',
      blocks:
          (json['blocks'] as List<dynamic>? ?? const [])
              .map(
                (entry) => HowToUseContentBlock.fromJson(
                  entry as Map<String, dynamic>,
                ),
              )
              .toList(growable: false),
    );
  }

  final String badgeLabel;
  final String title;
  final List<HowToUseContentBlock> blocks;
}

sealed class HowToUseContentBlock {
  const HowToUseContentBlock();

  factory HowToUseContentBlock.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? '';
    return switch (type) {
      'heading' => HowToUseHeadingBlock.fromJson(json),
      'list' => HowToUseListBlock.fromJson(json),
      'image' => HowToUseImageBlock.fromJson(json),
      _ => HowToUseParagraphBlock.fromJson(json),
    };
  }
}

class HowToUseParagraphBlock extends HowToUseContentBlock {
  const HowToUseParagraphBlock({required this.text});

  factory HowToUseParagraphBlock.fromJson(Map<String, dynamic> json) {
    return HowToUseParagraphBlock(text: json['text'] as String? ?? '');
  }

  final String text;
}

class HowToUseHeadingBlock extends HowToUseContentBlock {
  const HowToUseHeadingBlock({required this.text, required this.level});

  factory HowToUseHeadingBlock.fromJson(Map<String, dynamic> json) {
    return HowToUseHeadingBlock(
      text: json['text'] as String? ?? '',
      level: json['level'] as int? ?? 2,
    );
  }

  final String text;
  final int level;
}

class HowToUseListBlock extends HowToUseContentBlock {
  const HowToUseListBlock({required this.style, required this.items});

  factory HowToUseListBlock.fromJson(Map<String, dynamic> json) {
    return HowToUseListBlock(
      style: json['style'] as String? ?? 'unordered',
      items:
          (json['items'] as List<dynamic>? ?? const [])
              .map((entry) => entry as String)
              .toList(growable: false),
    );
  }

  final String style;
  final List<String> items;
}

class HowToUseImageBlock extends HowToUseContentBlock {
  const HowToUseImageBlock({
    required this.assetPath,
    required this.alt,
    required this.caption,
  });

  factory HowToUseImageBlock.fromJson(Map<String, dynamic> json) {
    return HowToUseImageBlock(
      assetPath: json['assetPath'] as String? ?? '',
      alt: json['alt'] as String? ?? '',
      caption: json['caption'] as String?,
    );
  }

  final String assetPath;
  final String alt;
  final String? caption;
}
