// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hadith_database.dart';

// ignore_for_file: type=lint
class $HadithBooksTable extends HadithBooks
    with TableInfo<$HadithBooksTable, HadithBookRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HadithBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arabicNameMeta = const VerificationMeta(
    'arabicName',
  );
  @override
  late final GeneratedColumn<String> arabicName = GeneratedColumn<String>(
    'arabic_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishNameMeta = const VerificationMeta(
    'englishName',
  );
  @override
  late final GeneratedColumn<String> englishName = GeneratedColumn<String>(
    'english_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hadithCountMeta = const VerificationMeta(
    'hadithCount',
  );
  @override
  late final GeneratedColumn<int> hadithCount = GeneratedColumn<int>(
    'hadith_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedCountMeta = const VerificationMeta(
    'downloadedCount',
  );
  @override
  late final GeneratedColumn<int> downloadedCount = GeneratedColumn<int>(
    'downloaded_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastDownloadedPageMeta =
      const VerificationMeta('lastDownloadedPage');
  @override
  late final GeneratedColumn<int> lastDownloadedPage = GeneratedColumn<int>(
    'last_downloaded_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downloadStatusMeta = const VerificationMeta(
    'downloadStatus',
  );
  @override
  late final GeneratedColumn<String> downloadStatus = GeneratedColumn<String>(
    'download_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notDownloaded'),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    slug,
    arabicName,
    englishName,
    hadithCount,
    downloadedCount,
    lastDownloadedPage,
    downloadStatus,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadith_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadithBookRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('arabic_name')) {
      context.handle(
        _arabicNameMeta,
        arabicName.isAcceptableOrUnknown(data['arabic_name']!, _arabicNameMeta),
      );
    } else if (isInserting) {
      context.missing(_arabicNameMeta);
    }
    if (data.containsKey('english_name')) {
      context.handle(
        _englishNameMeta,
        englishName.isAcceptableOrUnknown(
          data['english_name']!,
          _englishNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_englishNameMeta);
    }
    if (data.containsKey('hadith_count')) {
      context.handle(
        _hadithCountMeta,
        hadithCount.isAcceptableOrUnknown(
          data['hadith_count']!,
          _hadithCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hadithCountMeta);
    }
    if (data.containsKey('downloaded_count')) {
      context.handle(
        _downloadedCountMeta,
        downloadedCount.isAcceptableOrUnknown(
          data['downloaded_count']!,
          _downloadedCountMeta,
        ),
      );
    }
    if (data.containsKey('last_downloaded_page')) {
      context.handle(
        _lastDownloadedPageMeta,
        lastDownloadedPage.isAcceptableOrUnknown(
          data['last_downloaded_page']!,
          _lastDownloadedPageMeta,
        ),
      );
    }
    if (data.containsKey('download_status')) {
      context.handle(
        _downloadStatusMeta,
        downloadStatus.isAcceptableOrUnknown(
          data['download_status']!,
          _downloadStatusMeta,
        ),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slug};
  @override
  HadithBookRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadithBookRow(
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      arabicName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_name'],
      )!,
      englishName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_name'],
      )!,
      hadithCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_count'],
      )!,
      downloadedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_count'],
      )!,
      lastDownloadedPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_downloaded_page'],
      )!,
      downloadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_status'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      ),
    );
  }

  @override
  $HadithBooksTable createAlias(String alias) {
    return $HadithBooksTable(attachedDatabase, alias);
  }
}

class HadithBookRow extends DataClass implements Insertable<HadithBookRow> {
  final String slug;
  final String arabicName;
  final String englishName;
  final int hadithCount;
  final int downloadedCount;
  final int lastDownloadedPage;
  final String downloadStatus;
  final DateTime? downloadedAt;
  const HadithBookRow({
    required this.slug,
    required this.arabicName,
    required this.englishName,
    required this.hadithCount,
    required this.downloadedCount,
    required this.lastDownloadedPage,
    required this.downloadStatus,
    this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slug'] = Variable<String>(slug);
    map['arabic_name'] = Variable<String>(arabicName);
    map['english_name'] = Variable<String>(englishName);
    map['hadith_count'] = Variable<int>(hadithCount);
    map['downloaded_count'] = Variable<int>(downloadedCount);
    map['last_downloaded_page'] = Variable<int>(lastDownloadedPage);
    map['download_status'] = Variable<String>(downloadStatus);
    if (!nullToAbsent || downloadedAt != null) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    }
    return map;
  }

  HadithBooksCompanion toCompanion(bool nullToAbsent) {
    return HadithBooksCompanion(
      slug: Value(slug),
      arabicName: Value(arabicName),
      englishName: Value(englishName),
      hadithCount: Value(hadithCount),
      downloadedCount: Value(downloadedCount),
      lastDownloadedPage: Value(lastDownloadedPage),
      downloadStatus: Value(downloadStatus),
      downloadedAt: downloadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(downloadedAt),
    );
  }

  factory HadithBookRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadithBookRow(
      slug: serializer.fromJson<String>(json['slug']),
      arabicName: serializer.fromJson<String>(json['arabicName']),
      englishName: serializer.fromJson<String>(json['englishName']),
      hadithCount: serializer.fromJson<int>(json['hadithCount']),
      downloadedCount: serializer.fromJson<int>(json['downloadedCount']),
      lastDownloadedPage: serializer.fromJson<int>(json['lastDownloadedPage']),
      downloadStatus: serializer.fromJson<String>(json['downloadStatus']),
      downloadedAt: serializer.fromJson<DateTime?>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slug': serializer.toJson<String>(slug),
      'arabicName': serializer.toJson<String>(arabicName),
      'englishName': serializer.toJson<String>(englishName),
      'hadithCount': serializer.toJson<int>(hadithCount),
      'downloadedCount': serializer.toJson<int>(downloadedCount),
      'lastDownloadedPage': serializer.toJson<int>(lastDownloadedPage),
      'downloadStatus': serializer.toJson<String>(downloadStatus),
      'downloadedAt': serializer.toJson<DateTime?>(downloadedAt),
    };
  }

  HadithBookRow copyWith({
    String? slug,
    String? arabicName,
    String? englishName,
    int? hadithCount,
    int? downloadedCount,
    int? lastDownloadedPage,
    String? downloadStatus,
    Value<DateTime?> downloadedAt = const Value.absent(),
  }) => HadithBookRow(
    slug: slug ?? this.slug,
    arabicName: arabicName ?? this.arabicName,
    englishName: englishName ?? this.englishName,
    hadithCount: hadithCount ?? this.hadithCount,
    downloadedCount: downloadedCount ?? this.downloadedCount,
    lastDownloadedPage: lastDownloadedPage ?? this.lastDownloadedPage,
    downloadStatus: downloadStatus ?? this.downloadStatus,
    downloadedAt: downloadedAt.present ? downloadedAt.value : this.downloadedAt,
  );
  HadithBookRow copyWithCompanion(HadithBooksCompanion data) {
    return HadithBookRow(
      slug: data.slug.present ? data.slug.value : this.slug,
      arabicName: data.arabicName.present
          ? data.arabicName.value
          : this.arabicName,
      englishName: data.englishName.present
          ? data.englishName.value
          : this.englishName,
      hadithCount: data.hadithCount.present
          ? data.hadithCount.value
          : this.hadithCount,
      downloadedCount: data.downloadedCount.present
          ? data.downloadedCount.value
          : this.downloadedCount,
      lastDownloadedPage: data.lastDownloadedPage.present
          ? data.lastDownloadedPage.value
          : this.lastDownloadedPage,
      downloadStatus: data.downloadStatus.present
          ? data.downloadStatus.value
          : this.downloadStatus,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadithBookRow(')
          ..write('slug: $slug, ')
          ..write('arabicName: $arabicName, ')
          ..write('englishName: $englishName, ')
          ..write('hadithCount: $hadithCount, ')
          ..write('downloadedCount: $downloadedCount, ')
          ..write('lastDownloadedPage: $lastDownloadedPage, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    slug,
    arabicName,
    englishName,
    hadithCount,
    downloadedCount,
    lastDownloadedPage,
    downloadStatus,
    downloadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadithBookRow &&
          other.slug == this.slug &&
          other.arabicName == this.arabicName &&
          other.englishName == this.englishName &&
          other.hadithCount == this.hadithCount &&
          other.downloadedCount == this.downloadedCount &&
          other.lastDownloadedPage == this.lastDownloadedPage &&
          other.downloadStatus == this.downloadStatus &&
          other.downloadedAt == this.downloadedAt);
}

class HadithBooksCompanion extends UpdateCompanion<HadithBookRow> {
  final Value<String> slug;
  final Value<String> arabicName;
  final Value<String> englishName;
  final Value<int> hadithCount;
  final Value<int> downloadedCount;
  final Value<int> lastDownloadedPage;
  final Value<String> downloadStatus;
  final Value<DateTime?> downloadedAt;
  final Value<int> rowid;
  const HadithBooksCompanion({
    this.slug = const Value.absent(),
    this.arabicName = const Value.absent(),
    this.englishName = const Value.absent(),
    this.hadithCount = const Value.absent(),
    this.downloadedCount = const Value.absent(),
    this.lastDownloadedPage = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HadithBooksCompanion.insert({
    required String slug,
    required String arabicName,
    required String englishName,
    required int hadithCount,
    this.downloadedCount = const Value.absent(),
    this.lastDownloadedPage = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       arabicName = Value(arabicName),
       englishName = Value(englishName),
       hadithCount = Value(hadithCount);
  static Insertable<HadithBookRow> custom({
    Expression<String>? slug,
    Expression<String>? arabicName,
    Expression<String>? englishName,
    Expression<int>? hadithCount,
    Expression<int>? downloadedCount,
    Expression<int>? lastDownloadedPage,
    Expression<String>? downloadStatus,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slug != null) 'slug': slug,
      if (arabicName != null) 'arabic_name': arabicName,
      if (englishName != null) 'english_name': englishName,
      if (hadithCount != null) 'hadith_count': hadithCount,
      if (downloadedCount != null) 'downloaded_count': downloadedCount,
      if (lastDownloadedPage != null)
        'last_downloaded_page': lastDownloadedPage,
      if (downloadStatus != null) 'download_status': downloadStatus,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HadithBooksCompanion copyWith({
    Value<String>? slug,
    Value<String>? arabicName,
    Value<String>? englishName,
    Value<int>? hadithCount,
    Value<int>? downloadedCount,
    Value<int>? lastDownloadedPage,
    Value<String>? downloadStatus,
    Value<DateTime?>? downloadedAt,
    Value<int>? rowid,
  }) {
    return HadithBooksCompanion(
      slug: slug ?? this.slug,
      arabicName: arabicName ?? this.arabicName,
      englishName: englishName ?? this.englishName,
      hadithCount: hadithCount ?? this.hadithCount,
      downloadedCount: downloadedCount ?? this.downloadedCount,
      lastDownloadedPage: lastDownloadedPage ?? this.lastDownloadedPage,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (arabicName.present) {
      map['arabic_name'] = Variable<String>(arabicName.value);
    }
    if (englishName.present) {
      map['english_name'] = Variable<String>(englishName.value);
    }
    if (hadithCount.present) {
      map['hadith_count'] = Variable<int>(hadithCount.value);
    }
    if (downloadedCount.present) {
      map['downloaded_count'] = Variable<int>(downloadedCount.value);
    }
    if (lastDownloadedPage.present) {
      map['last_downloaded_page'] = Variable<int>(lastDownloadedPage.value);
    }
    if (downloadStatus.present) {
      map['download_status'] = Variable<String>(downloadStatus.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadithBooksCompanion(')
          ..write('slug: $slug, ')
          ..write('arabicName: $arabicName, ')
          ..write('englishName: $englishName, ')
          ..write('hadithCount: $hadithCount, ')
          ..write('downloadedCount: $downloadedCount, ')
          ..write('lastDownloadedPage: $lastDownloadedPage, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HadithEntriesTable extends HadithEntries
    with TableInfo<$HadithEntriesTable, HadithEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HadithEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookSlugMeta = const VerificationMeta(
    'bookSlug',
  );
  @override
  late final GeneratedColumn<String> bookSlug = GeneratedColumn<String>(
    'book_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hadithNumberMeta = const VerificationMeta(
    'hadithNumber',
  );
  @override
  late final GeneratedColumn<String> hadithNumber = GeneratedColumn<String>(
    'hadith_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hadithIdMeta = const VerificationMeta(
    'hadithId',
  );
  @override
  late final GeneratedColumn<int> hadithId = GeneratedColumn<int>(
    'hadith_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterNumberMeta = const VerificationMeta(
    'chapterNumber',
  );
  @override
  late final GeneratedColumn<int> chapterNumber = GeneratedColumn<int>(
    'chapter_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterArabicMeta = const VerificationMeta(
    'chapterArabic',
  );
  @override
  late final GeneratedColumn<String> chapterArabic = GeneratedColumn<String>(
    'chapter_arabic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterEnglishMeta = const VerificationMeta(
    'chapterEnglish',
  );
  @override
  late final GeneratedColumn<String> chapterEnglish = GeneratedColumn<String>(
    'chapter_english',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arabicHeadingMeta = const VerificationMeta(
    'arabicHeading',
  );
  @override
  late final GeneratedColumn<String> arabicHeading = GeneratedColumn<String>(
    'arabic_heading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arabicHadithMeta = const VerificationMeta(
    'arabicHadith',
  );
  @override
  late final GeneratedColumn<String> arabicHadith = GeneratedColumn<String>(
    'arabic_hadith',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishHeadingMeta = const VerificationMeta(
    'englishHeading',
  );
  @override
  late final GeneratedColumn<String> englishHeading = GeneratedColumn<String>(
    'english_heading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _englishHadithMeta = const VerificationMeta(
    'englishHadith',
  );
  @override
  late final GeneratedColumn<String> englishHadith = GeneratedColumn<String>(
    'english_hadith',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _narratorMeta = const VerificationMeta(
    'narrator',
  );
  @override
  late final GeneratedColumn<String> narrator = GeneratedColumn<String>(
    'narrator',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradingMeta = const VerificationMeta(
    'grading',
  );
  @override
  late final GeneratedColumn<String> grading = GeneratedColumn<String>(
    'grading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookSlug,
    hadithNumber,
    hadithId,
    pageNumber,
    chapterId,
    chapterNumber,
    chapterArabic,
    chapterEnglish,
    arabicHeading,
    arabicHadith,
    englishHeading,
    englishHadith,
    narrator,
    grading,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadith_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadithEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_slug')) {
      context.handle(
        _bookSlugMeta,
        bookSlug.isAcceptableOrUnknown(data['book_slug']!, _bookSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_bookSlugMeta);
    }
    if (data.containsKey('hadith_number')) {
      context.handle(
        _hadithNumberMeta,
        hadithNumber.isAcceptableOrUnknown(
          data['hadith_number']!,
          _hadithNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hadithNumberMeta);
    }
    if (data.containsKey('hadith_id')) {
      context.handle(
        _hadithIdMeta,
        hadithId.isAcceptableOrUnknown(data['hadith_id']!, _hadithIdMeta),
      );
    } else if (isInserting) {
      context.missing(_hadithIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    }
    if (data.containsKey('chapter_number')) {
      context.handle(
        _chapterNumberMeta,
        chapterNumber.isAcceptableOrUnknown(
          data['chapter_number']!,
          _chapterNumberMeta,
        ),
      );
    }
    if (data.containsKey('chapter_arabic')) {
      context.handle(
        _chapterArabicMeta,
        chapterArabic.isAcceptableOrUnknown(
          data['chapter_arabic']!,
          _chapterArabicMeta,
        ),
      );
    }
    if (data.containsKey('chapter_english')) {
      context.handle(
        _chapterEnglishMeta,
        chapterEnglish.isAcceptableOrUnknown(
          data['chapter_english']!,
          _chapterEnglishMeta,
        ),
      );
    }
    if (data.containsKey('arabic_heading')) {
      context.handle(
        _arabicHeadingMeta,
        arabicHeading.isAcceptableOrUnknown(
          data['arabic_heading']!,
          _arabicHeadingMeta,
        ),
      );
    }
    if (data.containsKey('arabic_hadith')) {
      context.handle(
        _arabicHadithMeta,
        arabicHadith.isAcceptableOrUnknown(
          data['arabic_hadith']!,
          _arabicHadithMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_arabicHadithMeta);
    }
    if (data.containsKey('english_heading')) {
      context.handle(
        _englishHeadingMeta,
        englishHeading.isAcceptableOrUnknown(
          data['english_heading']!,
          _englishHeadingMeta,
        ),
      );
    }
    if (data.containsKey('english_hadith')) {
      context.handle(
        _englishHadithMeta,
        englishHadith.isAcceptableOrUnknown(
          data['english_hadith']!,
          _englishHadithMeta,
        ),
      );
    }
    if (data.containsKey('narrator')) {
      context.handle(
        _narratorMeta,
        narrator.isAcceptableOrUnknown(data['narrator']!, _narratorMeta),
      );
    }
    if (data.containsKey('grading')) {
      context.handle(
        _gradingMeta,
        grading.isAcceptableOrUnknown(data['grading']!, _gradingMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookSlug, hadithId};
  @override
  HadithEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadithEntryRow(
      bookSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_slug'],
      )!,
      hadithNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hadith_number'],
      )!,
      hadithId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_id'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      ),
      chapterNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_number'],
      ),
      chapterArabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_arabic'],
      ),
      chapterEnglish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_english'],
      ),
      arabicHeading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_heading'],
      ),
      arabicHadith: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_hadith'],
      )!,
      englishHeading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_heading'],
      ),
      englishHadith: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_hadith'],
      ),
      narrator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}narrator'],
      ),
      grading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grading'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
    );
  }

  @override
  $HadithEntriesTable createAlias(String alias) {
    return $HadithEntriesTable(attachedDatabase, alias);
  }
}

class HadithEntryRow extends DataClass implements Insertable<HadithEntryRow> {
  final String bookSlug;
  final String hadithNumber;
  final int hadithId;
  final int pageNumber;
  final String? chapterId;
  final int? chapterNumber;
  final String? chapterArabic;
  final String? chapterEnglish;
  final String? arabicHeading;
  final String arabicHadith;
  final String? englishHeading;
  final String? englishHadith;
  final String? narrator;
  final String? grading;
  final String? source;
  const HadithEntryRow({
    required this.bookSlug,
    required this.hadithNumber,
    required this.hadithId,
    required this.pageNumber,
    this.chapterId,
    this.chapterNumber,
    this.chapterArabic,
    this.chapterEnglish,
    this.arabicHeading,
    required this.arabicHadith,
    this.englishHeading,
    this.englishHadith,
    this.narrator,
    this.grading,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_slug'] = Variable<String>(bookSlug);
    map['hadith_number'] = Variable<String>(hadithNumber);
    map['hadith_id'] = Variable<int>(hadithId);
    map['page_number'] = Variable<int>(pageNumber);
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<String>(chapterId);
    }
    if (!nullToAbsent || chapterNumber != null) {
      map['chapter_number'] = Variable<int>(chapterNumber);
    }
    if (!nullToAbsent || chapterArabic != null) {
      map['chapter_arabic'] = Variable<String>(chapterArabic);
    }
    if (!nullToAbsent || chapterEnglish != null) {
      map['chapter_english'] = Variable<String>(chapterEnglish);
    }
    if (!nullToAbsent || arabicHeading != null) {
      map['arabic_heading'] = Variable<String>(arabicHeading);
    }
    map['arabic_hadith'] = Variable<String>(arabicHadith);
    if (!nullToAbsent || englishHeading != null) {
      map['english_heading'] = Variable<String>(englishHeading);
    }
    if (!nullToAbsent || englishHadith != null) {
      map['english_hadith'] = Variable<String>(englishHadith);
    }
    if (!nullToAbsent || narrator != null) {
      map['narrator'] = Variable<String>(narrator);
    }
    if (!nullToAbsent || grading != null) {
      map['grading'] = Variable<String>(grading);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  HadithEntriesCompanion toCompanion(bool nullToAbsent) {
    return HadithEntriesCompanion(
      bookSlug: Value(bookSlug),
      hadithNumber: Value(hadithNumber),
      hadithId: Value(hadithId),
      pageNumber: Value(pageNumber),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      chapterNumber: chapterNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterNumber),
      chapterArabic: chapterArabic == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterArabic),
      chapterEnglish: chapterEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterEnglish),
      arabicHeading: arabicHeading == null && nullToAbsent
          ? const Value.absent()
          : Value(arabicHeading),
      arabicHadith: Value(arabicHadith),
      englishHeading: englishHeading == null && nullToAbsent
          ? const Value.absent()
          : Value(englishHeading),
      englishHadith: englishHadith == null && nullToAbsent
          ? const Value.absent()
          : Value(englishHadith),
      narrator: narrator == null && nullToAbsent
          ? const Value.absent()
          : Value(narrator),
      grading: grading == null && nullToAbsent
          ? const Value.absent()
          : Value(grading),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
    );
  }

  factory HadithEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadithEntryRow(
      bookSlug: serializer.fromJson<String>(json['bookSlug']),
      hadithNumber: serializer.fromJson<String>(json['hadithNumber']),
      hadithId: serializer.fromJson<int>(json['hadithId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      chapterId: serializer.fromJson<String?>(json['chapterId']),
      chapterNumber: serializer.fromJson<int?>(json['chapterNumber']),
      chapterArabic: serializer.fromJson<String?>(json['chapterArabic']),
      chapterEnglish: serializer.fromJson<String?>(json['chapterEnglish']),
      arabicHeading: serializer.fromJson<String?>(json['arabicHeading']),
      arabicHadith: serializer.fromJson<String>(json['arabicHadith']),
      englishHeading: serializer.fromJson<String?>(json['englishHeading']),
      englishHadith: serializer.fromJson<String?>(json['englishHadith']),
      narrator: serializer.fromJson<String?>(json['narrator']),
      grading: serializer.fromJson<String?>(json['grading']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookSlug': serializer.toJson<String>(bookSlug),
      'hadithNumber': serializer.toJson<String>(hadithNumber),
      'hadithId': serializer.toJson<int>(hadithId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'chapterId': serializer.toJson<String?>(chapterId),
      'chapterNumber': serializer.toJson<int?>(chapterNumber),
      'chapterArabic': serializer.toJson<String?>(chapterArabic),
      'chapterEnglish': serializer.toJson<String?>(chapterEnglish),
      'arabicHeading': serializer.toJson<String?>(arabicHeading),
      'arabicHadith': serializer.toJson<String>(arabicHadith),
      'englishHeading': serializer.toJson<String?>(englishHeading),
      'englishHadith': serializer.toJson<String?>(englishHadith),
      'narrator': serializer.toJson<String?>(narrator),
      'grading': serializer.toJson<String?>(grading),
      'source': serializer.toJson<String?>(source),
    };
  }

  HadithEntryRow copyWith({
    String? bookSlug,
    String? hadithNumber,
    int? hadithId,
    int? pageNumber,
    Value<String?> chapterId = const Value.absent(),
    Value<int?> chapterNumber = const Value.absent(),
    Value<String?> chapterArabic = const Value.absent(),
    Value<String?> chapterEnglish = const Value.absent(),
    Value<String?> arabicHeading = const Value.absent(),
    String? arabicHadith,
    Value<String?> englishHeading = const Value.absent(),
    Value<String?> englishHadith = const Value.absent(),
    Value<String?> narrator = const Value.absent(),
    Value<String?> grading = const Value.absent(),
    Value<String?> source = const Value.absent(),
  }) => HadithEntryRow(
    bookSlug: bookSlug ?? this.bookSlug,
    hadithNumber: hadithNumber ?? this.hadithNumber,
    hadithId: hadithId ?? this.hadithId,
    pageNumber: pageNumber ?? this.pageNumber,
    chapterId: chapterId.present ? chapterId.value : this.chapterId,
    chapterNumber: chapterNumber.present
        ? chapterNumber.value
        : this.chapterNumber,
    chapterArabic: chapterArabic.present
        ? chapterArabic.value
        : this.chapterArabic,
    chapterEnglish: chapterEnglish.present
        ? chapterEnglish.value
        : this.chapterEnglish,
    arabicHeading: arabicHeading.present
        ? arabicHeading.value
        : this.arabicHeading,
    arabicHadith: arabicHadith ?? this.arabicHadith,
    englishHeading: englishHeading.present
        ? englishHeading.value
        : this.englishHeading,
    englishHadith: englishHadith.present
        ? englishHadith.value
        : this.englishHadith,
    narrator: narrator.present ? narrator.value : this.narrator,
    grading: grading.present ? grading.value : this.grading,
    source: source.present ? source.value : this.source,
  );
  HadithEntryRow copyWithCompanion(HadithEntriesCompanion data) {
    return HadithEntryRow(
      bookSlug: data.bookSlug.present ? data.bookSlug.value : this.bookSlug,
      hadithNumber: data.hadithNumber.present
          ? data.hadithNumber.value
          : this.hadithNumber,
      hadithId: data.hadithId.present ? data.hadithId.value : this.hadithId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      chapterNumber: data.chapterNumber.present
          ? data.chapterNumber.value
          : this.chapterNumber,
      chapterArabic: data.chapterArabic.present
          ? data.chapterArabic.value
          : this.chapterArabic,
      chapterEnglish: data.chapterEnglish.present
          ? data.chapterEnglish.value
          : this.chapterEnglish,
      arabicHeading: data.arabicHeading.present
          ? data.arabicHeading.value
          : this.arabicHeading,
      arabicHadith: data.arabicHadith.present
          ? data.arabicHadith.value
          : this.arabicHadith,
      englishHeading: data.englishHeading.present
          ? data.englishHeading.value
          : this.englishHeading,
      englishHadith: data.englishHadith.present
          ? data.englishHadith.value
          : this.englishHadith,
      narrator: data.narrator.present ? data.narrator.value : this.narrator,
      grading: data.grading.present ? data.grading.value : this.grading,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadithEntryRow(')
          ..write('bookSlug: $bookSlug, ')
          ..write('hadithNumber: $hadithNumber, ')
          ..write('hadithId: $hadithId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('chapterArabic: $chapterArabic, ')
          ..write('chapterEnglish: $chapterEnglish, ')
          ..write('arabicHeading: $arabicHeading, ')
          ..write('arabicHadith: $arabicHadith, ')
          ..write('englishHeading: $englishHeading, ')
          ..write('englishHadith: $englishHadith, ')
          ..write('narrator: $narrator, ')
          ..write('grading: $grading, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookSlug,
    hadithNumber,
    hadithId,
    pageNumber,
    chapterId,
    chapterNumber,
    chapterArabic,
    chapterEnglish,
    arabicHeading,
    arabicHadith,
    englishHeading,
    englishHadith,
    narrator,
    grading,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadithEntryRow &&
          other.bookSlug == this.bookSlug &&
          other.hadithNumber == this.hadithNumber &&
          other.hadithId == this.hadithId &&
          other.pageNumber == this.pageNumber &&
          other.chapterId == this.chapterId &&
          other.chapterNumber == this.chapterNumber &&
          other.chapterArabic == this.chapterArabic &&
          other.chapterEnglish == this.chapterEnglish &&
          other.arabicHeading == this.arabicHeading &&
          other.arabicHadith == this.arabicHadith &&
          other.englishHeading == this.englishHeading &&
          other.englishHadith == this.englishHadith &&
          other.narrator == this.narrator &&
          other.grading == this.grading &&
          other.source == this.source);
}

class HadithEntriesCompanion extends UpdateCompanion<HadithEntryRow> {
  final Value<String> bookSlug;
  final Value<String> hadithNumber;
  final Value<int> hadithId;
  final Value<int> pageNumber;
  final Value<String?> chapterId;
  final Value<int?> chapterNumber;
  final Value<String?> chapterArabic;
  final Value<String?> chapterEnglish;
  final Value<String?> arabicHeading;
  final Value<String> arabicHadith;
  final Value<String?> englishHeading;
  final Value<String?> englishHadith;
  final Value<String?> narrator;
  final Value<String?> grading;
  final Value<String?> source;
  final Value<int> rowid;
  const HadithEntriesCompanion({
    this.bookSlug = const Value.absent(),
    this.hadithNumber = const Value.absent(),
    this.hadithId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.chapterNumber = const Value.absent(),
    this.chapterArabic = const Value.absent(),
    this.chapterEnglish = const Value.absent(),
    this.arabicHeading = const Value.absent(),
    this.arabicHadith = const Value.absent(),
    this.englishHeading = const Value.absent(),
    this.englishHadith = const Value.absent(),
    this.narrator = const Value.absent(),
    this.grading = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HadithEntriesCompanion.insert({
    required String bookSlug,
    required String hadithNumber,
    required int hadithId,
    required int pageNumber,
    this.chapterId = const Value.absent(),
    this.chapterNumber = const Value.absent(),
    this.chapterArabic = const Value.absent(),
    this.chapterEnglish = const Value.absent(),
    this.arabicHeading = const Value.absent(),
    required String arabicHadith,
    this.englishHeading = const Value.absent(),
    this.englishHadith = const Value.absent(),
    this.narrator = const Value.absent(),
    this.grading = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookSlug = Value(bookSlug),
       hadithNumber = Value(hadithNumber),
       hadithId = Value(hadithId),
       pageNumber = Value(pageNumber),
       arabicHadith = Value(arabicHadith);
  static Insertable<HadithEntryRow> custom({
    Expression<String>? bookSlug,
    Expression<String>? hadithNumber,
    Expression<int>? hadithId,
    Expression<int>? pageNumber,
    Expression<String>? chapterId,
    Expression<int>? chapterNumber,
    Expression<String>? chapterArabic,
    Expression<String>? chapterEnglish,
    Expression<String>? arabicHeading,
    Expression<String>? arabicHadith,
    Expression<String>? englishHeading,
    Expression<String>? englishHadith,
    Expression<String>? narrator,
    Expression<String>? grading,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookSlug != null) 'book_slug': bookSlug,
      if (hadithNumber != null) 'hadith_number': hadithNumber,
      if (hadithId != null) 'hadith_id': hadithId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (chapterId != null) 'chapter_id': chapterId,
      if (chapterNumber != null) 'chapter_number': chapterNumber,
      if (chapterArabic != null) 'chapter_arabic': chapterArabic,
      if (chapterEnglish != null) 'chapter_english': chapterEnglish,
      if (arabicHeading != null) 'arabic_heading': arabicHeading,
      if (arabicHadith != null) 'arabic_hadith': arabicHadith,
      if (englishHeading != null) 'english_heading': englishHeading,
      if (englishHadith != null) 'english_hadith': englishHadith,
      if (narrator != null) 'narrator': narrator,
      if (grading != null) 'grading': grading,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HadithEntriesCompanion copyWith({
    Value<String>? bookSlug,
    Value<String>? hadithNumber,
    Value<int>? hadithId,
    Value<int>? pageNumber,
    Value<String?>? chapterId,
    Value<int?>? chapterNumber,
    Value<String?>? chapterArabic,
    Value<String?>? chapterEnglish,
    Value<String?>? arabicHeading,
    Value<String>? arabicHadith,
    Value<String?>? englishHeading,
    Value<String?>? englishHadith,
    Value<String?>? narrator,
    Value<String?>? grading,
    Value<String?>? source,
    Value<int>? rowid,
  }) {
    return HadithEntriesCompanion(
      bookSlug: bookSlug ?? this.bookSlug,
      hadithNumber: hadithNumber ?? this.hadithNumber,
      hadithId: hadithId ?? this.hadithId,
      pageNumber: pageNumber ?? this.pageNumber,
      chapterId: chapterId ?? this.chapterId,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      chapterArabic: chapterArabic ?? this.chapterArabic,
      chapterEnglish: chapterEnglish ?? this.chapterEnglish,
      arabicHeading: arabicHeading ?? this.arabicHeading,
      arabicHadith: arabicHadith ?? this.arabicHadith,
      englishHeading: englishHeading ?? this.englishHeading,
      englishHadith: englishHadith ?? this.englishHadith,
      narrator: narrator ?? this.narrator,
      grading: grading ?? this.grading,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookSlug.present) {
      map['book_slug'] = Variable<String>(bookSlug.value);
    }
    if (hadithNumber.present) {
      map['hadith_number'] = Variable<String>(hadithNumber.value);
    }
    if (hadithId.present) {
      map['hadith_id'] = Variable<int>(hadithId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (chapterNumber.present) {
      map['chapter_number'] = Variable<int>(chapterNumber.value);
    }
    if (chapterArabic.present) {
      map['chapter_arabic'] = Variable<String>(chapterArabic.value);
    }
    if (chapterEnglish.present) {
      map['chapter_english'] = Variable<String>(chapterEnglish.value);
    }
    if (arabicHeading.present) {
      map['arabic_heading'] = Variable<String>(arabicHeading.value);
    }
    if (arabicHadith.present) {
      map['arabic_hadith'] = Variable<String>(arabicHadith.value);
    }
    if (englishHeading.present) {
      map['english_heading'] = Variable<String>(englishHeading.value);
    }
    if (englishHadith.present) {
      map['english_hadith'] = Variable<String>(englishHadith.value);
    }
    if (narrator.present) {
      map['narrator'] = Variable<String>(narrator.value);
    }
    if (grading.present) {
      map['grading'] = Variable<String>(grading.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadithEntriesCompanion(')
          ..write('bookSlug: $bookSlug, ')
          ..write('hadithNumber: $hadithNumber, ')
          ..write('hadithId: $hadithId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('chapterArabic: $chapterArabic, ')
          ..write('chapterEnglish: $chapterEnglish, ')
          ..write('arabicHeading: $arabicHeading, ')
          ..write('arabicHadith: $arabicHadith, ')
          ..write('englishHeading: $englishHeading, ')
          ..write('englishHadith: $englishHadith, ')
          ..write('narrator: $narrator, ')
          ..write('grading: $grading, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HadithDownloadedPagesTable extends HadithDownloadedPages
    with TableInfo<$HadithDownloadedPagesTable, HadithDownloadedPageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HadithDownloadedPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookSlugMeta = const VerificationMeta(
    'bookSlug',
  );
  @override
  late final GeneratedColumn<String> bookSlug = GeneratedColumn<String>(
    'book_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hadithCountMeta = const VerificationMeta(
    'hadithCount',
  );
  @override
  late final GeneratedColumn<int> hadithCount = GeneratedColumn<int>(
    'hadith_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [bookSlug, pageNumber, hadithCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadith_downloaded_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadithDownloadedPageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_slug')) {
      context.handle(
        _bookSlugMeta,
        bookSlug.isAcceptableOrUnknown(data['book_slug']!, _bookSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_bookSlugMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('hadith_count')) {
      context.handle(
        _hadithCountMeta,
        hadithCount.isAcceptableOrUnknown(
          data['hadith_count']!,
          _hadithCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hadithCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookSlug, pageNumber};
  @override
  HadithDownloadedPageRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadithDownloadedPageRow(
      bookSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_slug'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      hadithCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_count'],
      )!,
    );
  }

  @override
  $HadithDownloadedPagesTable createAlias(String alias) {
    return $HadithDownloadedPagesTable(attachedDatabase, alias);
  }
}

class HadithDownloadedPageRow extends DataClass
    implements Insertable<HadithDownloadedPageRow> {
  final String bookSlug;
  final int pageNumber;
  final int hadithCount;
  const HadithDownloadedPageRow({
    required this.bookSlug,
    required this.pageNumber,
    required this.hadithCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_slug'] = Variable<String>(bookSlug);
    map['page_number'] = Variable<int>(pageNumber);
    map['hadith_count'] = Variable<int>(hadithCount);
    return map;
  }

  HadithDownloadedPagesCompanion toCompanion(bool nullToAbsent) {
    return HadithDownloadedPagesCompanion(
      bookSlug: Value(bookSlug),
      pageNumber: Value(pageNumber),
      hadithCount: Value(hadithCount),
    );
  }

  factory HadithDownloadedPageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadithDownloadedPageRow(
      bookSlug: serializer.fromJson<String>(json['bookSlug']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      hadithCount: serializer.fromJson<int>(json['hadithCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookSlug': serializer.toJson<String>(bookSlug),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'hadithCount': serializer.toJson<int>(hadithCount),
    };
  }

  HadithDownloadedPageRow copyWith({
    String? bookSlug,
    int? pageNumber,
    int? hadithCount,
  }) => HadithDownloadedPageRow(
    bookSlug: bookSlug ?? this.bookSlug,
    pageNumber: pageNumber ?? this.pageNumber,
    hadithCount: hadithCount ?? this.hadithCount,
  );
  HadithDownloadedPageRow copyWithCompanion(
    HadithDownloadedPagesCompanion data,
  ) {
    return HadithDownloadedPageRow(
      bookSlug: data.bookSlug.present ? data.bookSlug.value : this.bookSlug,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      hadithCount: data.hadithCount.present
          ? data.hadithCount.value
          : this.hadithCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadithDownloadedPageRow(')
          ..write('bookSlug: $bookSlug, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('hadithCount: $hadithCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookSlug, pageNumber, hadithCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadithDownloadedPageRow &&
          other.bookSlug == this.bookSlug &&
          other.pageNumber == this.pageNumber &&
          other.hadithCount == this.hadithCount);
}

class HadithDownloadedPagesCompanion
    extends UpdateCompanion<HadithDownloadedPageRow> {
  final Value<String> bookSlug;
  final Value<int> pageNumber;
  final Value<int> hadithCount;
  final Value<int> rowid;
  const HadithDownloadedPagesCompanion({
    this.bookSlug = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.hadithCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HadithDownloadedPagesCompanion.insert({
    required String bookSlug,
    required int pageNumber,
    required int hadithCount,
    this.rowid = const Value.absent(),
  }) : bookSlug = Value(bookSlug),
       pageNumber = Value(pageNumber),
       hadithCount = Value(hadithCount);
  static Insertable<HadithDownloadedPageRow> custom({
    Expression<String>? bookSlug,
    Expression<int>? pageNumber,
    Expression<int>? hadithCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookSlug != null) 'book_slug': bookSlug,
      if (pageNumber != null) 'page_number': pageNumber,
      if (hadithCount != null) 'hadith_count': hadithCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HadithDownloadedPagesCompanion copyWith({
    Value<String>? bookSlug,
    Value<int>? pageNumber,
    Value<int>? hadithCount,
    Value<int>? rowid,
  }) {
    return HadithDownloadedPagesCompanion(
      bookSlug: bookSlug ?? this.bookSlug,
      pageNumber: pageNumber ?? this.pageNumber,
      hadithCount: hadithCount ?? this.hadithCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookSlug.present) {
      map['book_slug'] = Variable<String>(bookSlug.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (hadithCount.present) {
      map['hadith_count'] = Variable<int>(hadithCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadithDownloadedPagesCompanion(')
          ..write('bookSlug: $bookSlug, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('hadithCount: $hadithCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$HadithDatabase extends GeneratedDatabase {
  _$HadithDatabase(QueryExecutor e) : super(e);
  $HadithDatabaseManager get managers => $HadithDatabaseManager(this);
  late final $HadithBooksTable hadithBooks = $HadithBooksTable(this);
  late final $HadithEntriesTable hadithEntries = $HadithEntriesTable(this);
  late final $HadithDownloadedPagesTable hadithDownloadedPages =
      $HadithDownloadedPagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    hadithBooks,
    hadithEntries,
    hadithDownloadedPages,
  ];
}

typedef $$HadithBooksTableCreateCompanionBuilder =
    HadithBooksCompanion Function({
      required String slug,
      required String arabicName,
      required String englishName,
      required int hadithCount,
      Value<int> downloadedCount,
      Value<int> lastDownloadedPage,
      Value<String> downloadStatus,
      Value<DateTime?> downloadedAt,
      Value<int> rowid,
    });
typedef $$HadithBooksTableUpdateCompanionBuilder =
    HadithBooksCompanion Function({
      Value<String> slug,
      Value<String> arabicName,
      Value<String> englishName,
      Value<int> hadithCount,
      Value<int> downloadedCount,
      Value<int> lastDownloadedPage,
      Value<String> downloadStatus,
      Value<DateTime?> downloadedAt,
      Value<int> rowid,
    });

class $$HadithBooksTableFilterComposer
    extends Composer<_$HadithDatabase, $HadithBooksTable> {
  $$HadithBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabicName => $composableBuilder(
    column: $table.arabicName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishName => $composableBuilder(
    column: $table.englishName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedCount => $composableBuilder(
    column: $table.downloadedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastDownloadedPage => $composableBuilder(
    column: $table.lastDownloadedPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HadithBooksTableOrderingComposer
    extends Composer<_$HadithDatabase, $HadithBooksTable> {
  $$HadithBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabicName => $composableBuilder(
    column: $table.arabicName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishName => $composableBuilder(
    column: $table.englishName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedCount => $composableBuilder(
    column: $table.downloadedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastDownloadedPage => $composableBuilder(
    column: $table.lastDownloadedPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HadithBooksTableAnnotationComposer
    extends Composer<_$HadithDatabase, $HadithBooksTable> {
  $$HadithBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get arabicName => $composableBuilder(
    column: $table.arabicName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get englishName => $composableBuilder(
    column: $table.englishName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get downloadedCount => $composableBuilder(
    column: $table.downloadedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastDownloadedPage => $composableBuilder(
    column: $table.lastDownloadedPage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );
}

class $$HadithBooksTableTableManager
    extends
        RootTableManager<
          _$HadithDatabase,
          $HadithBooksTable,
          HadithBookRow,
          $$HadithBooksTableFilterComposer,
          $$HadithBooksTableOrderingComposer,
          $$HadithBooksTableAnnotationComposer,
          $$HadithBooksTableCreateCompanionBuilder,
          $$HadithBooksTableUpdateCompanionBuilder,
          (
            HadithBookRow,
            BaseReferences<_$HadithDatabase, $HadithBooksTable, HadithBookRow>,
          ),
          HadithBookRow,
          PrefetchHooks Function()
        > {
  $$HadithBooksTableTableManager(_$HadithDatabase db, $HadithBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HadithBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HadithBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HadithBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> slug = const Value.absent(),
                Value<String> arabicName = const Value.absent(),
                Value<String> englishName = const Value.absent(),
                Value<int> hadithCount = const Value.absent(),
                Value<int> downloadedCount = const Value.absent(),
                Value<int> lastDownloadedPage = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithBooksCompanion(
                slug: slug,
                arabicName: arabicName,
                englishName: englishName,
                hadithCount: hadithCount,
                downloadedCount: downloadedCount,
                lastDownloadedPage: lastDownloadedPage,
                downloadStatus: downloadStatus,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String slug,
                required String arabicName,
                required String englishName,
                required int hadithCount,
                Value<int> downloadedCount = const Value.absent(),
                Value<int> lastDownloadedPage = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithBooksCompanion.insert(
                slug: slug,
                arabicName: arabicName,
                englishName: englishName,
                hadithCount: hadithCount,
                downloadedCount: downloadedCount,
                lastDownloadedPage: lastDownloadedPage,
                downloadStatus: downloadStatus,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HadithBooksTable, HadithBookRow>(table),
                  BaseReferences<
                    _$HadithDatabase,
                    $HadithBooksTable,
                    HadithBookRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HadithBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$HadithDatabase,
      $HadithBooksTable,
      HadithBookRow,
      $$HadithBooksTableFilterComposer,
      $$HadithBooksTableOrderingComposer,
      $$HadithBooksTableAnnotationComposer,
      $$HadithBooksTableCreateCompanionBuilder,
      $$HadithBooksTableUpdateCompanionBuilder,
      (
        HadithBookRow,
        BaseReferences<_$HadithDatabase, $HadithBooksTable, HadithBookRow>,
      ),
      HadithBookRow,
      PrefetchHooks Function()
    >;
typedef $$HadithEntriesTableCreateCompanionBuilder =
    HadithEntriesCompanion Function({
      required String bookSlug,
      required String hadithNumber,
      required int hadithId,
      required int pageNumber,
      Value<String?> chapterId,
      Value<int?> chapterNumber,
      Value<String?> chapterArabic,
      Value<String?> chapterEnglish,
      Value<String?> arabicHeading,
      required String arabicHadith,
      Value<String?> englishHeading,
      Value<String?> englishHadith,
      Value<String?> narrator,
      Value<String?> grading,
      Value<String?> source,
      Value<int> rowid,
    });
typedef $$HadithEntriesTableUpdateCompanionBuilder =
    HadithEntriesCompanion Function({
      Value<String> bookSlug,
      Value<String> hadithNumber,
      Value<int> hadithId,
      Value<int> pageNumber,
      Value<String?> chapterId,
      Value<int?> chapterNumber,
      Value<String?> chapterArabic,
      Value<String?> chapterEnglish,
      Value<String?> arabicHeading,
      Value<String> arabicHadith,
      Value<String?> englishHeading,
      Value<String?> englishHadith,
      Value<String?> narrator,
      Value<String?> grading,
      Value<String?> source,
      Value<int> rowid,
    });

class $$HadithEntriesTableFilterComposer
    extends Composer<_$HadithDatabase, $HadithEntriesTable> {
  $$HadithEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookSlug => $composableBuilder(
    column: $table.bookSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hadithNumber => $composableBuilder(
    column: $table.hadithNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadithId => $composableBuilder(
    column: $table.hadithId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterNumber => $composableBuilder(
    column: $table.chapterNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterArabic => $composableBuilder(
    column: $table.chapterArabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterEnglish => $composableBuilder(
    column: $table.chapterEnglish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabicHeading => $composableBuilder(
    column: $table.arabicHeading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabicHadith => $composableBuilder(
    column: $table.arabicHadith,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishHeading => $composableBuilder(
    column: $table.englishHeading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishHadith => $composableBuilder(
    column: $table.englishHadith,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get narrator => $composableBuilder(
    column: $table.narrator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grading => $composableBuilder(
    column: $table.grading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HadithEntriesTableOrderingComposer
    extends Composer<_$HadithDatabase, $HadithEntriesTable> {
  $$HadithEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookSlug => $composableBuilder(
    column: $table.bookSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hadithNumber => $composableBuilder(
    column: $table.hadithNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadithId => $composableBuilder(
    column: $table.hadithId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterNumber => $composableBuilder(
    column: $table.chapterNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterArabic => $composableBuilder(
    column: $table.chapterArabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterEnglish => $composableBuilder(
    column: $table.chapterEnglish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabicHeading => $composableBuilder(
    column: $table.arabicHeading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabicHadith => $composableBuilder(
    column: $table.arabicHadith,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishHeading => $composableBuilder(
    column: $table.englishHeading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishHadith => $composableBuilder(
    column: $table.englishHadith,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get narrator => $composableBuilder(
    column: $table.narrator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grading => $composableBuilder(
    column: $table.grading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HadithEntriesTableAnnotationComposer
    extends Composer<_$HadithDatabase, $HadithEntriesTable> {
  $$HadithEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookSlug =>
      $composableBuilder(column: $table.bookSlug, builder: (column) => column);

  GeneratedColumn<String> get hadithNumber => $composableBuilder(
    column: $table.hadithNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hadithId =>
      $composableBuilder(column: $table.hadithId, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get chapterNumber => $composableBuilder(
    column: $table.chapterNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterArabic => $composableBuilder(
    column: $table.chapterArabic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterEnglish => $composableBuilder(
    column: $table.chapterEnglish,
    builder: (column) => column,
  );

  GeneratedColumn<String> get arabicHeading => $composableBuilder(
    column: $table.arabicHeading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get arabicHadith => $composableBuilder(
    column: $table.arabicHadith,
    builder: (column) => column,
  );

  GeneratedColumn<String> get englishHeading => $composableBuilder(
    column: $table.englishHeading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get englishHadith => $composableBuilder(
    column: $table.englishHadith,
    builder: (column) => column,
  );

  GeneratedColumn<String> get narrator =>
      $composableBuilder(column: $table.narrator, builder: (column) => column);

  GeneratedColumn<String> get grading =>
      $composableBuilder(column: $table.grading, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$HadithEntriesTableTableManager
    extends
        RootTableManager<
          _$HadithDatabase,
          $HadithEntriesTable,
          HadithEntryRow,
          $$HadithEntriesTableFilterComposer,
          $$HadithEntriesTableOrderingComposer,
          $$HadithEntriesTableAnnotationComposer,
          $$HadithEntriesTableCreateCompanionBuilder,
          $$HadithEntriesTableUpdateCompanionBuilder,
          (
            HadithEntryRow,
            BaseReferences<
              _$HadithDatabase,
              $HadithEntriesTable,
              HadithEntryRow
            >,
          ),
          HadithEntryRow,
          PrefetchHooks Function()
        > {
  $$HadithEntriesTableTableManager(
    _$HadithDatabase db,
    $HadithEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HadithEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HadithEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HadithEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookSlug = const Value.absent(),
                Value<String> hadithNumber = const Value.absent(),
                Value<int> hadithId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String?> chapterId = const Value.absent(),
                Value<int?> chapterNumber = const Value.absent(),
                Value<String?> chapterArabic = const Value.absent(),
                Value<String?> chapterEnglish = const Value.absent(),
                Value<String?> arabicHeading = const Value.absent(),
                Value<String> arabicHadith = const Value.absent(),
                Value<String?> englishHeading = const Value.absent(),
                Value<String?> englishHadith = const Value.absent(),
                Value<String?> narrator = const Value.absent(),
                Value<String?> grading = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithEntriesCompanion(
                bookSlug: bookSlug,
                hadithNumber: hadithNumber,
                hadithId: hadithId,
                pageNumber: pageNumber,
                chapterId: chapterId,
                chapterNumber: chapterNumber,
                chapterArabic: chapterArabic,
                chapterEnglish: chapterEnglish,
                arabicHeading: arabicHeading,
                arabicHadith: arabicHadith,
                englishHeading: englishHeading,
                englishHadith: englishHadith,
                narrator: narrator,
                grading: grading,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookSlug,
                required String hadithNumber,
                required int hadithId,
                required int pageNumber,
                Value<String?> chapterId = const Value.absent(),
                Value<int?> chapterNumber = const Value.absent(),
                Value<String?> chapterArabic = const Value.absent(),
                Value<String?> chapterEnglish = const Value.absent(),
                Value<String?> arabicHeading = const Value.absent(),
                required String arabicHadith,
                Value<String?> englishHeading = const Value.absent(),
                Value<String?> englishHadith = const Value.absent(),
                Value<String?> narrator = const Value.absent(),
                Value<String?> grading = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithEntriesCompanion.insert(
                bookSlug: bookSlug,
                hadithNumber: hadithNumber,
                hadithId: hadithId,
                pageNumber: pageNumber,
                chapterId: chapterId,
                chapterNumber: chapterNumber,
                chapterArabic: chapterArabic,
                chapterEnglish: chapterEnglish,
                arabicHeading: arabicHeading,
                arabicHadith: arabicHadith,
                englishHeading: englishHeading,
                englishHadith: englishHadith,
                narrator: narrator,
                grading: grading,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HadithEntriesTable, HadithEntryRow>(table),
                  BaseReferences<
                    _$HadithDatabase,
                    $HadithEntriesTable,
                    HadithEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HadithEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$HadithDatabase,
      $HadithEntriesTable,
      HadithEntryRow,
      $$HadithEntriesTableFilterComposer,
      $$HadithEntriesTableOrderingComposer,
      $$HadithEntriesTableAnnotationComposer,
      $$HadithEntriesTableCreateCompanionBuilder,
      $$HadithEntriesTableUpdateCompanionBuilder,
      (
        HadithEntryRow,
        BaseReferences<_$HadithDatabase, $HadithEntriesTable, HadithEntryRow>,
      ),
      HadithEntryRow,
      PrefetchHooks Function()
    >;
typedef $$HadithDownloadedPagesTableCreateCompanionBuilder =
    HadithDownloadedPagesCompanion Function({
      required String bookSlug,
      required int pageNumber,
      required int hadithCount,
      Value<int> rowid,
    });
typedef $$HadithDownloadedPagesTableUpdateCompanionBuilder =
    HadithDownloadedPagesCompanion Function({
      Value<String> bookSlug,
      Value<int> pageNumber,
      Value<int> hadithCount,
      Value<int> rowid,
    });

class $$HadithDownloadedPagesTableFilterComposer
    extends Composer<_$HadithDatabase, $HadithDownloadedPagesTable> {
  $$HadithDownloadedPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookSlug => $composableBuilder(
    column: $table.bookSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HadithDownloadedPagesTableOrderingComposer
    extends Composer<_$HadithDatabase, $HadithDownloadedPagesTable> {
  $$HadithDownloadedPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookSlug => $composableBuilder(
    column: $table.bookSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HadithDownloadedPagesTableAnnotationComposer
    extends Composer<_$HadithDatabase, $HadithDownloadedPagesTable> {
  $$HadithDownloadedPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookSlug =>
      $composableBuilder(column: $table.bookSlug, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => column,
  );
}

class $$HadithDownloadedPagesTableTableManager
    extends
        RootTableManager<
          _$HadithDatabase,
          $HadithDownloadedPagesTable,
          HadithDownloadedPageRow,
          $$HadithDownloadedPagesTableFilterComposer,
          $$HadithDownloadedPagesTableOrderingComposer,
          $$HadithDownloadedPagesTableAnnotationComposer,
          $$HadithDownloadedPagesTableCreateCompanionBuilder,
          $$HadithDownloadedPagesTableUpdateCompanionBuilder,
          (
            HadithDownloadedPageRow,
            BaseReferences<
              _$HadithDatabase,
              $HadithDownloadedPagesTable,
              HadithDownloadedPageRow
            >,
          ),
          HadithDownloadedPageRow,
          PrefetchHooks Function()
        > {
  $$HadithDownloadedPagesTableTableManager(
    _$HadithDatabase db,
    $HadithDownloadedPagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HadithDownloadedPagesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HadithDownloadedPagesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HadithDownloadedPagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bookSlug = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<int> hadithCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithDownloadedPagesCompanion(
                bookSlug: bookSlug,
                pageNumber: pageNumber,
                hadithCount: hadithCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookSlug,
                required int pageNumber,
                required int hadithCount,
                Value<int> rowid = const Value.absent(),
              }) => HadithDownloadedPagesCompanion.insert(
                bookSlug: bookSlug,
                pageNumber: pageNumber,
                hadithCount: hadithCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $HadithDownloadedPagesTable,
                    HadithDownloadedPageRow
                  >(table),
                  BaseReferences<
                    _$HadithDatabase,
                    $HadithDownloadedPagesTable,
                    HadithDownloadedPageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HadithDownloadedPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$HadithDatabase,
      $HadithDownloadedPagesTable,
      HadithDownloadedPageRow,
      $$HadithDownloadedPagesTableFilterComposer,
      $$HadithDownloadedPagesTableOrderingComposer,
      $$HadithDownloadedPagesTableAnnotationComposer,
      $$HadithDownloadedPagesTableCreateCompanionBuilder,
      $$HadithDownloadedPagesTableUpdateCompanionBuilder,
      (
        HadithDownloadedPageRow,
        BaseReferences<
          _$HadithDatabase,
          $HadithDownloadedPagesTable,
          HadithDownloadedPageRow
        >,
      ),
      HadithDownloadedPageRow,
      PrefetchHooks Function()
    >;

class $HadithDatabaseManager {
  final _$HadithDatabase _db;
  $HadithDatabaseManager(this._db);
  $$HadithBooksTableTableManager get hadithBooks =>
      $$HadithBooksTableTableManager(_db, _db.hadithBooks);
  $$HadithEntriesTableTableManager get hadithEntries =>
      $$HadithEntriesTableTableManager(_db, _db.hadithEntries);
  $$HadithDownloadedPagesTableTableManager get hadithDownloadedPages =>
      $$HadithDownloadedPagesTableTableManager(_db, _db.hadithDownloadedPages);
}
