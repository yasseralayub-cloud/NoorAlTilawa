
/// نوع المحتوى الديني.
enum AdhkarKind {
  quran,
  propheticDhikr,
  propheticDua,
  generalDua,
}

/// مرجع توثيق الذكر أو الدعاء.
class AdhkarReference {
  const AdhkarReference({
    required this.type,
    required this.sourceId,
    this.book,
    this.chapter,
    this.hadithNumber,
    this.companion,
    this.grading,
    this.grader,
    this.gradingSource,
    this.gradingSourceId,
    this.surah,
    this.surahNumber,
    this.ayahStart,
    this.ayahEnd,
  });

  final String type;

  /// المعرّف الثابت للمصدر في sources.json.
  final String sourceId;

  final String? book;
  final String? chapter;
  final String? hadithNumber;
  final String? companion;
  final String? grading;
  final String? grader;
  final String? gradingSource;
    /// معرّف مصدر الحكم على الحديث في sources.json.
  final String? gradingSourceId;
  final String? surah;
  final int? surahNumber;
  final int? ayahStart;
  final int? ayahEnd;

  factory AdhkarReference.fromJson(Map<String, dynamic> json) {
    return AdhkarReference(
      type: json['type'] as String,
      sourceId: json['sourceId'] as String,
      book: json['book'] as String?,
      chapter: json['chapter'] as String?,
      hadithNumber: json['hadithNumber'] as String?,
      companion: json['companion'] as String?,
      grading: json['grading'] as String?,
      grader: json['grader'] as String?,
      gradingSource: json['gradingSource'] as String?,
      gradingSourceId: json['gradingSourceId'] as String?,
      surah: json['surah'] as String?,
      surahNumber: json['surahNumber'] as int?,
      ayahStart: json['ayahStart'] as int?,
      ayahEnd: json['ayahEnd'] as int?,
    );
  }
}

/// فضل ثابت ورد في مصدر موثق.
class AdhkarVirtue {
  const AdhkarVirtue({
    required this.text,
    required this.referenceIndex,
  });

  final String text;
  final int referenceIndex;

  factory AdhkarVirtue.fromJson(Map<String, dynamic> json) {
    return AdhkarVirtue(
      text: json['text'] as String,
      referenceIndex: json['referenceIndex'] as int,
    );
  }
}

/// ذكر أو دعاء واحد في قاعدة المحتوى المحلية.
class AdhkarItem {
  const AdhkarItem({
    required this.id,
    required this.categoryId,
    required this.kind,
    required this.text,
    required this.references,
    this.repeatCount,
    this.virtues = const [],
    this.notes,
  });

  final String id;
  final String categoryId;
  final AdhkarKind kind;
  final String text;

  /// null يعني أن عدد التكرار غير محدد في المحتوى الموثق.
  final int? repeatCount;

  final List<AdhkarReference> references;
  final List<AdhkarVirtue> virtues;
  final String? notes;

  factory AdhkarItem.fromJson(Map<String, dynamic> json) {
    final rawKind = json['kind'] as String;

    final kind = AdhkarKind.values.firstWhere(
      (value) => value.name == rawKind,
      orElse: () {
        throw FormatException(
          'نوع محتوى غير معروف: $rawKind',
        );
      },
    );

    final rawReferences = json['references'] as List;
    final rawVirtues = json['virtues'] as List? ?? const [];

    return AdhkarItem(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      kind: kind,
      text: json['text'] as String,
      repeatCount: json['repeatCount'] as int?,
      references: rawReferences.map((item) {
        return AdhkarReference.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList(growable: false),
      virtues: rawVirtues.map((item) {
        return AdhkarVirtue.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList(growable: false),
      notes: json['notes'] as String?,
    );
  }
}
