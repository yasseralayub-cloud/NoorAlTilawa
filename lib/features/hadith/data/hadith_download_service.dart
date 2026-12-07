import 'package:drift/drift.dart';

import 'hadith_api_service.dart';
import 'hadith_database.dart';

class HadithDownloadProgress {
  const HadithDownloadProgress({
    required this.bookSlug,
    required this.currentPage,
    required this.downloadedCount,
    required this.totalCount,
    required this.downloadedPagesCount,
    required this.totalPages,
  });

  final String bookSlug;
  final int currentPage;
  final int downloadedCount;
  final int totalCount;
  final int downloadedPagesCount;
  final int totalPages;

  double get percentage =>
      totalPages <= 0 ? 0 : (downloadedPagesCount / totalPages).clamp(0.0, 1.0);
}

class HadithDownloadService {
  HadithDownloadService({required this.database, required this.apiService});

  final HadithDatabase database;
  final HadithApiService apiService;

  final Set<String> _cancelledBooks = {};
  final Set<String> _activeBooks = {};

  void cancelBook(String bookSlug) {
    _cancelledBooks.add(bookSlug);
  }

  Future<bool> downloadBook(
    String bookSlug, {
    void Function(HadithDownloadProgress progress)? onProgress,
  }) async {
    if (bookSlug.trim().isEmpty) {
      throw ArgumentError('معرّف الكتاب غير صالح');
    }

    if (!_activeBooks.add(bookSlug)) {
      throw StateError('تنزيل هذا الكتاب جارٍ بالفعل');
    }

    try {
      if (_cancelledBooks.remove(bookSlug)) {
        await _updateStatus(bookSlug, 'paused');
        return false;
      }

      final book = await (database.select(
        database.hadithBooks,
      )..where((item) => item.slug.equals(bookSlug))).getSingleOrNull();

      if (book?.downloadStatus == 'completed') {
        return true;
      }

      final savedPageRows = await (database.select(
        database.hadithDownloadedPages,
      )..where((item) => item.bookSlug.equals(bookSlug))).get();
      final savedPages = savedPageRows.map((item) => item.pageNumber).toSet();

      var firstMissingPage = 1;
      while (savedPages.contains(firstMissingPage)) {
        firstMissingPage++;
      }

      // Resume from the first page not already recorded as downloaded.
      var result = await apiService.downloadPage(
        bookSlug: bookSlug,
        page: firstMissingPage,
      );

      onProgress?.call(
        HadithDownloadProgress(
          bookSlug: bookSlug,
          currentPage: result.page,
          downloadedCount: result.downloadedCount,
          totalCount: result.totalCount,
          downloadedPagesCount: result.downloadedPages.length,
          totalPages: result.totalPages,
        ),
      );

      if (result.isComplete) {
        return true;
      }

      while (true) {
        if (_cancelledBooks.remove(bookSlug)) {
          await _updateStatus(bookSlug, 'paused');
          return false;
        }

        int? nextPage;

        for (var page = 1; page <= result.totalPages; page++) {
          if (!result.downloadedPages.contains(page)) {
            nextPage = page;
            break;
          }
        }

        if (nextPage == null) {
          throw StateError(
            'جميع الصفحات مسجلة، لكن عدد الأحاديث المحفوظة لا يطابق إجمالي الكتاب.',
          );
        }

        result = await apiService.downloadPage(
          bookSlug: bookSlug,
          page: nextPage,
        );

        onProgress?.call(
          HadithDownloadProgress(
            bookSlug: bookSlug,
            currentPage: result.page,
            downloadedCount: result.downloadedCount,
            totalCount: result.totalCount,
            downloadedPagesCount: result.downloadedPages.length,
            totalPages: result.totalPages,
          ),
        );

        if (result.isComplete) {
          return true;
        }
      }
    } catch (_) {
      await _updateStatus(bookSlug, 'failed');
      rethrow;
    } finally {
      _cancelledBooks.remove(bookSlug);
      _activeBooks.remove(bookSlug);
    }
  }

  Future<void> _updateStatus(String bookSlug, String status) async {
    await (database.update(database.hadithBooks)
          ..where((book) => book.slug.equals(bookSlug)))
        .write(HadithBooksCompanion(downloadStatus: Value(status)));
  }
}
