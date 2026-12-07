import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/interface_style.dart';
import '../data/hadith_database.dart';
import '../data/hadith_download_service.dart';
import '../data/hadith_providers.dart';
import 'hadith_reader_screen.dart';

class HadithScreen extends ConsumerStatefulWidget {
  const HadithScreen({super.key});

  @override
  ConsumerState<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends ConsumerState<HadithScreen> {
  static const _books = <_HadithBook>[
    _HadithBook('tirmidhi', 'جامع الترمذي', 'Jami at-Tirmidhi', 4053),
    _HadithBook('ibnmajah', 'سنن ابن ماجه', 'Sunan Ibn Majah', 4345),
    _HadithBook('malik', 'موطأ مالك', 'Muwatta Malik', 1985),
    _HadithBook('ahmad', 'مسند أحمد', 'Musnad Ahmad', 1374),
    _HadithBook('riyadussalihin', 'رياض الصالحين', 'Riyad as-Salihin', 1896),
    _HadithBook(
      'shamail',
      'الشمائل المحمدية',
      'Ash-Shama’il al-Muhammadiyya',
      402,
    ),
    _HadithBook('bulugh', 'بلوغ المرام', 'Bulugh al-Maram', 1767),
    _HadithBook('adab', 'الأدب المفرد', 'Al-Adab al-Mufrad', 1326),
    _HadithBook('hisn', 'حصن المسلم', 'Hisn al-Muslim', 268),
    _HadithBook('nawawi40', 'الأربعون النووية', 'An-Nawawi’s Forty Hadith', 42),
    _HadithBook('qudsi40', 'الأربعون القدسية', 'Forty Hadith Qudsi', 40),
    _HadithBook(
      'shahwaliullah40',
      'الأربعون حديثًا للشاه ولي الله',
      'Shah Waliullah’s Forty Hadith',
      40,
    ),
    _HadithBook(
      'virtues',
      'فضائل الآيات والسور',
      'Virtues of Quranic Verses and Surahs',
      93,
    ),
  ];

  final Set<String> _activeDownloads = {};
  final Map<String, HadithDownloadProgress> _progress = {};

  Future<void> _downloadBook(_HadithBook book) async {
    if (_activeDownloads.contains(book.slug)) return;

    setState(() {
      _activeDownloads.add(book.slug);
      _progress.remove(book.slug);
    });

    try {
      final completed = await ref
          .read(hadithDownloadServiceProvider)
          .downloadBook(
            book.slug,
            onProgress: (progress) {
              if (!mounted) return;
              setState(() => _progress[book.slug] = progress);
            },
          );

      if (!mounted) return;

      if (completed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'اكتمل تنزيل ${book.arabicTitle}'
                  : '${book.englishTitle} downloaded successfully',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'تم إيقاف التنزيل، ويمكنك استكماله لاحقًا'
                  : 'Download paused. You can resume it later.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Localizations.localeOf(context).languageCode == 'ar'
                ? 'تعذر تنزيل الكتاب: $error'
                : 'Could not download the book: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _activeDownloads.remove(book.slug);
          _progress.remove(book.slug);
        });
      }
    }
  }

  void _cancelDownload(_HadithBook book) {
    ref.read(hadithDownloadServiceProvider).cancelBook(book.slug);
  }

  void _openBook(_HadithBook book) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HadithReaderScreen(
          bookSlug: book.slug,
          arabicTitle: book.arabicTitle,
          englishTitle: book.englishTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final booksAsync = ref.watch(hadithBooksStreamProvider);
    final savedBooks = booksAsync.asData?.value ?? const <HadithBookRow>[];

    final savedBySlug = {for (final book in savedBooks) book.slug: book};

    return Scaffold(
      backgroundColor: look.bg,
      appBar: AppBar(
        backgroundColor: look.bg,
        foregroundColor: look.ink,
        elevation: 0,
        title: Text(
          isArabic ? 'الأحاديث النبوية' : 'Prophetic Hadith',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: look.surface,
                borderRadius: BorderRadius.circular(look.radius),
                border: Border.all(color: look.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.menu_book_rounded, color: look.gold, size: 34),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'مكتبة الحديث الشريف' : 'Hadith Library',
                          style: TextStyle(
                            color: look.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          isArabic
                              ? 'يمكنك قراءة الأحاديث مباشرة عبر الإنترنت، أو تنزيل الكتاب وحفظه على جهازك لقراءته دون اتصال.'
                              : 'Read hadiths online instantly, or download a book to save it for offline reading.',
                          style: TextStyle(color: look.sub, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isArabic ? 'كتب الحديث' : 'Hadith Collections',
              style: TextStyle(
                color: look.ink,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < _books.length; i++)
              _BookTile(
                number: i + 1,
                book: _books[i],
                isArabic: isArabic,
                look: look,
                savedBook: savedBySlug[_books[i].slug],
                progress: _progress[_books[i].slug],
                isDownloading: _activeDownloads.contains(_books[i].slug),
                onRead: () => _openBook(_books[i]),
                onDownload: () => _downloadBook(_books[i]),
                onCancel: () => _cancelDownload(_books[i]),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: look.surface,
                borderRadius: BorderRadius.circular(look.radius),
                border: Border.all(color: look.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: look.sub),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'تُحفظ الأحاديث التي تم تنزيلها على جهازك لتتمكن من قراءتها دون اتصال بالإنترنت.'
                          : 'Downloaded hadiths are saved on your device for offline reading.',
                      style: TextStyle(
                        color: look.sub,
                        height: 1.6,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HadithBook {
  final String slug;
  final String arabicTitle;
  final String englishTitle;
  final int hadithCount;

  const _HadithBook(
    this.slug,
    this.arabicTitle,
    this.englishTitle,
    this.hadithCount,
  );
}

class _BookTile extends StatelessWidget {
  final int number;
  final _HadithBook book;
  final bool isArabic;
  final dynamic look;
  final HadithBookRow? savedBook;
  final HadithDownloadProgress? progress;
  final bool isDownloading;
  final VoidCallback onRead;
  final VoidCallback onDownload;
  final VoidCallback onCancel;

  const _BookTile({
    required this.number,
    required this.book,
    required this.isArabic,
    required this.look,
    required this.savedBook,
    required this.progress,
    required this.isDownloading,
    required this.onRead,
    required this.onDownload,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isComplete = savedBook?.downloadStatus == 'completed';

    final downloadedCount = savedBook?.downloadedCount ?? 0;
    final totalCount = savedBook?.hadithCount ?? book.hadithCount;

    final percentage = progress?.percentage ?? (isComplete ? 1.0 : 0.0);

    final title = isArabic ? book.arabicTitle : book.englishTitle;
    final subtitle = isArabic ? book.englishTitle : book.arabicTitle;

    final downloadLabel = isComplete
        ? (isArabic ? 'تم التنزيل' : 'Downloaded')
        : downloadedCount > 0
        ? (isArabic ? 'استكمال' : 'Resume')
        : (isArabic ? 'تنزيل' : 'Download');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: look.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: look.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: look.ink,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      textDirection: isArabic
                          ? TextDirection.ltr
                          : TextDirection.rtl,
                      style: TextStyle(color: look.sub, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onRead,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(isArabic ? 'قراءة' : 'Read'),
              ),
              const SizedBox(width: 8),
              if (isDownloading)
                TextButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.pause_circle_outline, size: 18),
                  label: Text(isArabic ? 'إيقاف' : 'Pause'),
                )
              else
                TextButton.icon(
                  onPressed: isComplete ? null : onDownload,
                  icon: Icon(isComplete ? Icons.check_circle_outline : Icons.download_rounded, size: 18),
                  label: Text(downloadLabel),
                ),
            ],
          ),
          if (isDownloading || downloadedCount > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: percentage.clamp(0.0, 1.0),
              backgroundColor: look.bg,
              valueColor: AlwaysStoppedAnimation<Color>(look.gold),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text(
                    isDownloading
                        ? (isArabic ? 'جارٍ التنزيل' : 'Downloading')
                        : isComplete
                        ? (isArabic ? 'مكتمل' : 'Completed')
                        : (isArabic ? 'تم التنزيل' : 'Downloaded'),
                    style: TextStyle(color: look.sub, fontSize: 12),
                  ),
                ),
                Text(
                  '$downloadedCount / $totalCount',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: look.sub,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}


