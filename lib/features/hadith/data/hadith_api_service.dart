import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import 'hadith_database.dart';

const String hadithRawBaseUrl =
    'https://raw.githubusercontent.com/yasseralayub-cloud/noor-tilawa-content/main/data/hadith/books';

class HadithApiException implements Exception {
  const HadithApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HadithPageData {
  const HadithPageData({
    required this.bookSlug,
    required this.page,
    required this.totalPages,
    required this.totalCount,
    required this.arabicName,
    required this.englishName,
    required this.entries,
  });

  final String bookSlug;
  final int page;
  final int totalPages;
  final int totalCount;
  final String arabicName;
  final String englishName;
  final List<HadithEntryRow> entries;
}

class HadithPageResult {
  const HadithPageResult({
    required this.bookSlug,
    required this.page,
    required this.receivedCount,
    required this.downloadedCount,
    required this.totalCount,
    required this.totalPages,
    required this.downloadedPages,
  });

  final String bookSlug;
  final int page;
  final int receivedCount;
  final int downloadedCount;
  final int totalCount;
  final int totalPages;
  final Set<int> downloadedPages;

  bool get isComplete =>
      downloadedCount >= totalCount &&
      totalPages > 0 &&
      List.generate(
        totalPages,
        (index) => index + 1,
      ).every(downloadedPages.contains);
}

class HadithApiService {
  HadithApiService({required this._database, http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  final HadithDatabase _database;
  final http.Client _client;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<HadithPageData> fetchPage({
    required String bookSlug,
    required int page,
  }) async {
    if (bookSlug.trim().isEmpty || page < 1) {
      throw const HadithApiException('بيانات الكتاب أو رقم الصفحة غير صحيحة');
    }

    final uri = Uri.parse(
      '$hadithRawBaseUrl/$bookSlug/page-${page.toString().padLeft(3, '0')}.json',
    );

    late final http.Response response;

    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 25));
    } on Exception catch (e) {
      throw HadithApiException('تعذر الاتصال بخادم الأحاديث: $e');
    }

    if (response.statusCode != 200) {
      throw HadithApiException(
        response.statusCode == 404
            ? 'الصفحة المطلوبة غير موجودة في مصدر الأحاديث'
            : 'فشل جلب الأحاديث، رمز الاستجابة: ${response.statusCode}',
      );
    }

    late final Map<String, dynamic> payload;

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('استجابة غير صالحة');
      }
      payload = decoded;
    } on FormatException catch (e) {
      throw HadithApiException('بيانات الصفحة غير صالحة: ${e.message}');
    }

    final book = payload['book'];
    final hadiths = payload['hadiths'];
    final responsePage = _toInt(payload['page']);
    final totalPages = _toInt(payload['totalPages']);
    final totalCount = _toInt(payload['total']);
    final perPage = _toInt(payload['perPage']);

    if (!RegExp(r'^[a-z0-9]+$').hasMatch(bookSlug) ||
        book is! Map<String, dynamic> ||
        hadiths is! List ||
        book['slug'] != bookSlug ||
        responsePage != page ||
        totalPages < 1 ||
        totalCount < 1 ||
        perPage < 1 ||
        page > totalPages ||
        totalPages != (totalCount + perPage - 1) ~/ perPage) {
      throw const HadithApiException('بيانات الكتاب أو الصفحة غير مكتملة');
    }

    final arabicName = book['arabicName']?.toString() ?? '';
    final englishName = book['name']?.toString() ?? '';

    final expectedCount = page < totalPages
        ? perPage
        : totalCount - (perPage * (totalPages - 1));

    if (arabicName.isEmpty ||
        englishName.isEmpty ||
        hadiths.isEmpty ||
        hadiths.length != expectedCount) {
      throw const HadithApiException(
        'معلومات الكتاب أو عدد أحاديث الصفحة غير متطابقة',
      );
    }

    final entries = <HadithEntryRow>[];
    final seenHadithIds = <int>{};

    for (final item in hadiths) {
      if (item is! Map<String, dynamic>) {
        throw const HadithApiException('أحد سجلات الأحاديث غير صالح');
      }

      final arabic = item['arabic'];
      final english = item['english'];
      final chapter = item['chapter'];

      if (arabic is! Map<String, dynamic> ||
          english is! Map<String, dynamic> ||
          chapter is! Map<String, dynamic>) {
        throw const HadithApiException('تفاصيل أحد الأحاديث غير مكتملة');
      }

      final hadithId = _toInt(item['id']);
      final suppliedNumber = item['hadithNumber']?.toString().trim() ?? '';
      final number = suppliedNumber.isNotEmpty
          ? suppliedNumber
          : hadithId.toString();
      final arabicText = arabic['hadith']?.toString() ?? '';
      final englishText = english['hadith']?.toString() ?? '';

      if (hadithId <= 0 ||
          (arabicText.trim().isEmpty && englishText.trim().isEmpty) ||
          !seenHadithIds.add(hadithId)) {
        throw const HadithApiException(
          'معرّف الحديث غير صالح أو مكرر، أو نص الحديث باللغتين فارغ',
        );
      }
      entries.add(
        HadithEntryRow(
          bookSlug: bookSlug,
          hadithNumber: number,
          hadithId: hadithId,
          pageNumber: page,
          chapterId: item['chapterId']?.toString(),
          chapterNumber: _toNullableInt(chapter['number']),
          chapterArabic: chapter['arabic']?.toString(),
          chapterEnglish: chapter['english']?.toString(),
          arabicHeading: arabic['heading']?.toString(),
          arabicHadith: arabicText,
          englishHeading: english['heading']?.toString(),
          englishHadith: english['hadith']?.toString(),
          narrator: english['narrator']?.toString(),
          grading: item['grading']?.toString(),
          source: item['source']?.toString(),
        ),
      );
    }

    return HadithPageData(
      bookSlug: bookSlug,
      page: page,
      totalPages: totalPages,
      totalCount: totalCount,
      arabicName: arabicName,
      englishName: englishName,
      entries: entries,
    );
  }

  Future<HadithPageResult> downloadPage({
    required String bookSlug,
    required int page,
  }) async {
    final data = await fetchPage(bookSlug: bookSlug, page: page);

    final companions = data.entries.map((entry) {
      return HadithEntriesCompanion.insert(
        bookSlug: entry.bookSlug,
        hadithNumber: entry.hadithNumber,
        hadithId: entry.hadithId,
        pageNumber: entry.pageNumber,
        chapterId: Value(entry.chapterId),
        chapterNumber: Value(entry.chapterNumber),
        chapterArabic: Value(entry.chapterArabic),
        chapterEnglish: Value(entry.chapterEnglish),
        arabicHeading: Value(entry.arabicHeading),
        arabicHadith: entry.arabicHadith,
        englishHeading: Value(entry.englishHeading),
        englishHadith: Value(entry.englishHadith),
        narrator: Value(entry.narrator),
        grading: Value(entry.grading),
        source: Value(entry.source),
      );
    }).toList();

    late int downloadedCount;
    late Set<int> downloadedPages;

    try {
      await _database.transaction(() async {
        await _database
            .into(_database.hadithBooks)
            .insertOnConflictUpdate(
              HadithBooksCompanion.insert(
                slug: bookSlug,
                arabicName: data.arabicName,
                englishName: data.englishName,
                hadithCount: data.totalCount,
                downloadedCount: const Value(0),
                lastDownloadedPage: const Value(0),
                downloadStatus: const Value('downloading'),
              ),
            );

        await _database.batch((batch) {
          batch.insertAllOnConflictUpdate(_database.hadithEntries, companions);
        });

        await _database
            .into(_database.hadithDownloadedPages)
            .insertOnConflictUpdate(
              HadithDownloadedPagesCompanion.insert(
                bookSlug: bookSlug,
                pageNumber: page,
                hadithCount: data.entries.length,
              ),
            );

        final countExpression = _database.hadithEntries.hadithId.count();

        final countRow =
            await (_database.selectOnly(_database.hadithEntries)
                  ..addColumns([countExpression])
                  ..where(_database.hadithEntries.bookSlug.equals(bookSlug)))
                .getSingle();

        downloadedCount = countRow.read(countExpression) ?? 0;

        final pageRows = await (_database.select(
          _database.hadithDownloadedPages,
        )..where((t) => t.bookSlug.equals(bookSlug))).get();
        downloadedPages = pageRows.map((row) => row.pageNumber).toSet();

        final allPagesDownloaded =
            data.totalPages > 0 &&
            List.generate(
              data.totalPages,
              (index) => index + 1,
            ).every(downloadedPages.contains);
        final isComplete =
            downloadedCount >= data.totalCount && allPagesDownloaded;

        await (_database.update(
          _database.hadithBooks,
        )..where((t) => t.slug.equals(bookSlug))).write(
          HadithBooksCompanion(
            downloadedCount: Value(downloadedCount),
            lastDownloadedPage: Value(page),
            downloadStatus: Value(isComplete ? 'completed' : 'downloading'),
            downloadedAt: isComplete
                ? Value(DateTime.now())
                : const Value.absent(),
          ),
        );
      });
    } on Exception catch (e) {
      throw HadithApiException('تعذر حفظ الأحاديث في الجهاز: $e');
    }

    return HadithPageResult(
      bookSlug: bookSlug,
      page: page,
      receivedCount: data.entries.length,
      downloadedCount: downloadedCount,
      totalCount: data.totalCount,
      totalPages: data.totalPages,
      downloadedPages: downloadedPages,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }
}
