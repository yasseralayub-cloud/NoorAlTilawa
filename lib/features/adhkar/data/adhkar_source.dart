
import 'dart:convert';

import 'package:flutter/services.dart';

/// نوع المصدر المستخدم في توثيق الأذكار والأدعية.
enum AdhkarSourceType {
  quran,
  hadithCollection,
  adhkarBook,
  hadithGrading,
  externalDatabase,
}

/// بيانات مصدر موثق في قاعدة الأذكار.
class AdhkarSource {
  const AdhkarSource({
    required this.id,
    required this.name,
    required this.type,
    this.author,
    this.editor,
    this.edition,
    this.publisher,
    this.publicationYear,
    this.url,
    this.license,
    this.notes,
  });

  final String id;
  final String name;
  final AdhkarSourceType type;
  final String? author;
  final String? editor;
  final String? edition;
  final String? publisher;
  final String? publicationYear;
  final String? url;
  final String? license;
  final String? notes;

  factory AdhkarSource.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String;

    final type = AdhkarSourceType.values.firstWhere(
      (value) => value.name == rawType,
      orElse: () {
        throw FormatException('نوع مصدر غير معروف: $rawType');
      },
    );

    return AdhkarSource(
      id: json['id'] as String,
      name: json['name'] as String,
      type: type,
      author: json['author'] as String?,
      editor: json['editor'] as String?,
      edition: json['edition'] as String?,
      publisher: json['publisher'] as String?,
      publicationYear: json['publicationYear'] as String?,
      url: json['url'] as String?,
      license: json['license'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

/// فهرس المصادر المسجلة في ملف الأذكار.
class AdhkarSourceCatalog {
  const AdhkarSourceCatalog({
    required this.version,
    required this.sources,
  });

  final int version;
  final List<AdhkarSource> sources;

  static const String assetPath = 'assets/adhkar/sources.json';

  /// تحميل المصادر المضمنة في التطبيق.
  static Future<AdhkarSourceCatalog> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return parse(raw);
  }

  /// تحليل والتحقق من ملف المصادر من أي مصدر نصي.
  static AdhkarSourceCatalog parse(String raw) {
    final decoded = jsonDecode(raw);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'ملف المصادر يجب أن يحتوي على كائن JSON.',
      );
    }

    final version = decoded['version'];
    final rawSources = decoded['sources'];

    if (version is! int ||
        version < 1 ||
        rawSources is! List) {
      throw const FormatException(
        'بنية ملف المصادر غير صحيحة.',
      );
    }

    final sources = rawSources.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'بيانات أحد المصادر غير صحيحة.',
        );
      }

      return AdhkarSource.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList(growable: false);

    final ids = <String>{};

    for (final source in sources) {
      if (source.id.trim().isEmpty ||
          source.name.trim().isEmpty ||
          !ids.add(source.id)) {
        throw FormatException(
          'معرّف مصدر مكرر أو بيانات مصدر ناقصة: ${source.id}',
        );
      }
    }

    return AdhkarSourceCatalog(
      version: version,
      sources: sources,
    );
  }

  AdhkarSource? sourceById(String id) {
    for (final source in sources) {
      if (source.id == id) return source;
    }

    return null;
  }
}
