
import 'dart:convert';
import 'package:flutter/services.dart';
import 'adhkar_item.dart';

import 'adhkar_source.dart';

/// تصنيف من تصنيفات الأذكار والأدعية.
class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory AdhkarCategory.fromJson(Map<String, dynamic> json) {
    return AdhkarCategory(
      id: json['id'] as String,
      title: json['title'] as String,
    );
  }
}

/// محتوى الأذكار والأدعية المحلي.
class AdhkarContent {
  const AdhkarContent({
    required this.version,
    required this.categories,
    required this.items,
  });

  final int version;
  final List<AdhkarCategory> categories;
  final List<AdhkarItem> items;

  static const String assetPath = 'assets/adhkar/adhkar.json';

  /// تحميل النسخة المضمنة في التطبيق.
  static Future<AdhkarContent> load({
    required Map<String, AdhkarSourceType> sources,
  }) async {
    final raw = await rootBundle.loadString(assetPath);
    return parse(raw, sources: sources);
  }

  /// تحليل والتحقق من محتوى JSON سواء كان من الأصول أو التخزين المحلي.
  static AdhkarContent parse(
    String raw, {
    required Map<String, AdhkarSourceType> sources,
  }) {
    final decoded = jsonDecode(raw);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'ملف الأذكار يجب أن يحتوي على كائن JSON.',
      );
    }

    final version = decoded['version'];
    final rawCategories = decoded['categories'];
    final rawItems = decoded['items'];

    if (version is! int ||
        version < 1 ||
        rawCategories is! List ||
        rawItems is! List) {
      throw const FormatException(
        'بنية ملف الأذكار أو رقم الإصدار غير صحيح.',
      );
    }

    final categories = rawCategories.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'بيانات أحد تصنيفات الأذكار غير صحيحة.',
        );
      }

      return AdhkarCategory.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList(growable: false);

    final categoryIds = <String>{};

    for (final category in categories) {
      if (category.id.trim().isEmpty ||
          category.title.trim().isEmpty ||
          !categoryIds.add(category.id)) {
        throw FormatException(
          'تصنيف مكرر أو بيانات تصنيف ناقصة: ${category.id}',
        );
      }
    }

    final items = rawItems.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'بيانات أحد الأذكار غير صحيحة.',
        );
      }

      final adhkarItem = AdhkarItem.fromJson(
        Map<String, dynamic>.from(item),
      );

      _validateItem(adhkarItem, categoryIds, sources);

      return adhkarItem;
    }).toList(growable: false);

    final itemIds = <String>{};

    for (final item in items) {
      if (!itemIds.add(item.id)) {
        throw FormatException(
          'معرّف ذكر مكرر: ${item.id}',
        );
      }
    }

    return AdhkarContent(
      version: version,
      categories: categories,
      items: items,
    );
  }

  static void _validateItem(
    AdhkarItem item,
    Set<String> categoryIds,
    Map<String, AdhkarSourceType> sources,
  ) {
    if (item.id.trim().isEmpty || item.text.trim().isEmpty) {
      throw const FormatException(
        'يوجد ذكر دون معرّف أو نص.',
      );
    }

    if (!categoryIds.contains(item.categoryId)) {
      throw FormatException(
        'التصنيف غير موجود للذكر: ${item.id}',
      );
    }

    if (item.repeatCount != null && item.repeatCount! < 1) {
      throw FormatException(
        'عدد التكرار غير صحيح للذكر: ${item.id}',
      );
    }

    if (item.references.isEmpty) {
      throw FormatException(
        'الذكر لا يحتوي على مرجع موثق: ${item.id}',
      );
    }

    for (final reference in item.references) {
      final sourceType = sources[reference.sourceId];

      if (reference.type.trim().isEmpty ||
          reference.sourceId.trim().isEmpty ||
          sourceType == null) {
        throw FormatException(
          'المصدر الأصلي مفقود أو غير مسجل للذكر: ${item.id}',
        );
      }

      if (reference.type == 'hadith') {
        if (sourceType != AdhkarSourceType.hadithCollection &&
            sourceType != AdhkarSourceType.adhkarBook) {
          throw FormatException(
            'نوع المصدر الأصلي غير صحيح للحديث: ${item.id}',
          );
        }

        final gradingSourceId = reference.gradingSourceId;
        final gradingSourceType = gradingSourceId == null
            ? null
            : sources[gradingSourceId];

        if (_isEmpty(reference.book) ||
            _isEmpty(reference.hadithNumber) ||
            _isEmpty(reference.companion) ||
            _isEmpty(reference.grading) ||
            _isEmpty(reference.grader) ||
            _isEmpty(reference.gradingSource) ||
            gradingSourceType != AdhkarSourceType.hadithGrading) {
          throw FormatException(
            'تخريج الحديث أو مصدر حكمه ناقص أو غير صحيح: ${item.id}',
          );
        }
      } else if (reference.type == 'quran') {
        if (sourceType != AdhkarSourceType.quran ||
            _isEmpty(reference.surah) ||
            reference.surahNumber == null ||
            reference.surahNumber! < 1 ||
            reference.surahNumber! > 114 ||
            reference.ayahStart == null ||
            reference.ayahEnd == null ||
            reference.ayahStart! < 1 ||
            reference.ayahEnd! < reference.ayahStart!) {
          throw FormatException(
            'مصدر القرآن أو بيانات الآية غير صحيحة: ${item.id}',
          );
        }
      } else {
        throw FormatException(
          'نوع مرجع غير معروف للذكر: ${item.id}',
        );
      }
    }

    for (final virtue in item.virtues) {
      if (virtue.text.trim().isEmpty ||
          virtue.referenceIndex < 0 ||
          virtue.referenceIndex >= item.references.length) {
        throw FormatException(
          'فضل غير موثق أو مرجعه غير صحيح للذكر: ${item.id}',
        );
      }
    }
  }

  static bool _isEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  AdhkarCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }

    return null;
  }

  List<AdhkarItem> itemsByCategory(String categoryId) {
    return items.where((item) {
      return item.categoryId == categoryId;
    }).toList(growable: false);
  }
}
