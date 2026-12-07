import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/interface_style.dart';
import '../data/hadith_providers.dart';
import '../data/hadith_database.dart';

class HadithReaderScreen extends ConsumerStatefulWidget {
  final String bookSlug;
  final String arabicTitle;
  final String englishTitle;

  const HadithReaderScreen({
    super.key,
    required this.bookSlug,
    required this.arabicTitle,
    required this.englishTitle,
  });

  @override
  ConsumerState<HadithReaderScreen> createState() => _HadithReaderScreenState();
}

class _HadithReaderScreenState extends ConsumerState<HadithReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, HadithEntryRow> _onlineEntries = {};

  int _nextPage = 1;
  int _totalPages = 0;
  bool _isLoading = false;
  bool _hasError = false;
  bool _checkedLocalCompletion = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadNextPage();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        _isLoading ||
        _hasError ||
        (_totalPages > 0 && _nextPage > _totalPages)) {
      return;
    }

    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels < 600) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || (_totalPages > 0 && _nextPage > _totalPages)) {
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      if (!_checkedLocalCompletion) {
        _checkedLocalCompletion = true;
        final database = ref.read(hadithDatabaseProvider);
        final savedBook =
            await (database.select(database.hadithBooks)
                  ..where((book) => book.slug.equals(widget.bookSlug)))
                .getSingleOrNull();

        if (savedBook != null &&
            savedBook.downloadStatus == 'completed' &&
            savedBook.downloadedCount >= savedBook.hadithCount) {
          final savedPages = await (database.select(
            database.hadithDownloadedPages,
          )..where((page) => page.bookSlug.equals(widget.bookSlug))).get();
          final pageNumbers = savedPages.map((page) => page.pageNumber).toSet();
          final totalPages = pageNumbers.length;
          final allPagesSaved =
              totalPages > 0 &&
              List.generate(
                totalPages,
                (index) => index + 1,
              ).every(pageNumbers.contains);

          if (allPagesSaved) {
            if (!mounted) return;
            setState(() {
              _totalPages = totalPages;
              _nextPage = totalPages + 1;
              _isLoading = false;
              _hasError = false;
            });
            return;
          }
        }
      }

      final result = await ref
          .read(hadithApiServiceProvider)
          .fetchPage(bookSlug: widget.bookSlug, page: _nextPage);

      if (!mounted) return;

      final database = ref.read(hadithDatabaseProvider);
      final savedPages = await (database.select(
        database.hadithDownloadedPages,
      )..where((page) => page.bookSlug.equals(widget.bookSlug))).get();
      final savedPageNumbers = savedPages
          .map((page) => page.pageNumber)
          .toSet();

      var nextPage = result.page + 1;
      while (nextPage <= result.totalPages &&
          savedPageNumbers.contains(nextPage)) {
        nextPage++;
      }

      setState(() {
        _totalPages = result.totalPages;

        if (!savedPageNumbers.contains(result.page)) {
          for (final entry in result.entries) {
            _onlineEntries['${entry.bookSlug}:${entry.hadithId}'] = entry;
          }
        }

        _nextPage = nextPage;
        _isLoading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onScroll();
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  List<HadithEntryRow> _mergeEntries(List<HadithEntryRow> savedEntries) {
    final merged = <String, HadithEntryRow>{};

    for (final entry in savedEntries) {
      merged['${entry.bookSlug}:${entry.hadithId}'] = entry;
    }

    merged.addAll(_onlineEntries);

    final entries = merged.values.toList()
      ..sort((a, b) {
        final pageComparison = a.pageNumber.compareTo(b.pageNumber);
        if (pageComparison != 0) return pageComparison;

        final idComparison = a.hadithId.compareTo(b.hadithId);
        if (idComparison != 0) return idComparison;

        return a.hadithNumber.compareTo(b.hadithNumber);
      });

    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final database = ref.watch(hadithDatabaseProvider);

    final entriesStream = (database.select(
      database.hadithEntries,
    )..where((entry) => entry.bookSlug.equals(widget.bookSlug))).watch();

    return Scaffold(
      backgroundColor: look.bg,
      appBar: AppBar(
        backgroundColor: look.bg,
        foregroundColor: look.ink,
        elevation: 0,
        title: Text(
          isArabic ? widget.arabicTitle : widget.englishTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<List<HadithEntryRow>>(
          stream: entriesStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  isArabic
                      ? 'تعذر تحميل الأحاديث المحفوظة'
                      : 'Could not load saved hadiths',
                  style: TextStyle(color: look.sub),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(color: look.gold));
            }

            final entries = _mergeEntries(snapshot.data ?? []);

            if (entries.isEmpty && _isLoading) {
              return Center(child: CircularProgressIndicator(color: look.gold));
            }

            if (entries.isEmpty && _hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off, size: 42, color: look.sub),
                      const SizedBox(height: 14),
                      Text(
                        isArabic
                            ? 'تعذر الاتصال بمصدر الأحاديث، ولا توجد صفحات محفوظة.'
                            : 'Could not connect to the hadith source, and no saved pages are available.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: look.sub, height: 1.7),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _loadNextPage,
                        child: Text(isArabic ? 'إعادة المحاولة' : 'Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (entries.isEmpty) {
              return Center(
                child: Text(
                  isArabic
                      ? 'لا توجد أحاديث متاحة في هذا الكتاب.'
                      : 'No hadiths are available in this book.',
                  style: TextStyle(color: look.sub),
                ),
              );
            }

            final hasMore = _totalPages == 0 || _nextPage <= _totalPages;

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: entries.length + (hasMore || _hasError ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == entries.length) {
                  if (_hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: TextButton.icon(
                          onPressed: _loadNextPage,
                          icon: const Icon(Icons.refresh),
                          label: Text(
                            isArabic
                                ? 'تعذر تحميل المزيد من الأحاديث. اضغط لإعادة المحاولة'
                                : 'Could not load more hadiths. Try again',
                          ),
                        ),
                      ),
                    );
                  }

                  if (_isLoading) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(color: look.gold),
                      ),
                    );
                  }

                  if (!hasMore) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          isArabic ? 'نهاية الكتاب' : 'End of book',
                          style: TextStyle(color: look.sub),
                        ),
                      ),
                    );
                  }

                  return const SizedBox(height: 20);
                }

                return _buildHadithCard(
                  context,
                  entries[index],
                  isArabic,
                  look,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHadithCard(
    BuildContext context,
    HadithEntryRow hadith,
    bool isArabic,
    dynamic look,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: look.bg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${isArabic ? 'حديث' : 'Hadith'} ${hadith.hadithNumber}',
                  style: TextStyle(
                    color: look.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (hadith.grading?.isNotEmpty == true)
                Flexible(
                  child: Text(
                    hadith.grading!,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: look.sub, fontSize: 12),
                  ),
                ),
            ],
          ),
          if (hadith.chapterArabic?.isNotEmpty == true ||
              hadith.chapterEnglish?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(
              isArabic
                  ? hadith.chapterArabic ?? ''
                  : hadith.chapterEnglish ?? '',
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              style: TextStyle(color: look.gold, fontWeight: FontWeight.bold),
            ),
          ],
          if (hadith.arabicHeading?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(
              hadith.arabicHeading!,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: look.ink, fontWeight: FontWeight.bold),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            hadith.arabicHadith,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.justify,
            style: TextStyle(color: look.ink, fontSize: 19, height: 2),
          ),
          if (hadith.narrator?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(
              hadith.narrator!,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: look.sub, fontSize: 13),
            ),
          ],
          if (hadith.englishHadith?.isNotEmpty == true) ...[
            const SizedBox(height: 14),
            Divider(color: look.line),
            const SizedBox(height: 8),
            if (hadith.englishHeading?.isNotEmpty == true)
              Text(
                hadith.englishHeading!,
                style: TextStyle(color: look.ink, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 6),
            Text(
              hadith.englishHadith!,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: TextStyle(color: look.sub, height: 1.7),
            ),
          ],
        ],
      ),
    );
  }
}
