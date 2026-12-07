import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../tasbih/domain/tasbih_counter.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/interface_style.dart';
import '../../../core/ui/look_kit.dart';
import '../adhkar_providers.dart';
import '../data/adhkar_item.dart';
import '../data/adhkar_source.dart';

class AdhkarDetailScreen extends ConsumerStatefulWidget {
  const AdhkarDetailScreen({
    super.key,
    required this.itemId,
    required this.categoryId,
  });

  final String itemId;
  final String categoryId;

  @override
  ConsumerState<AdhkarDetailScreen> createState() => _AdhkarDetailScreenState();
}

class _AdhkarDetailScreenState extends ConsumerState<AdhkarDetailScreen> {
  double _fontSize = 25;

  int? _currentIndex;
  PageController? _pageController;
  bool _showSwipeHint = false;
  final Map<String, int> _localProgress = {};

  static const String _swipeHintKey = 'adhkar_swipe_hint_seen_v1';
  @override
  void initState() {
    super.initState();
    _loadFontSize();
    _loadSwipeHint();
  }

  Future<void> _loadSwipeHint() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _showSwipeHint = !(prefs.getBool(_swipeHintKey) ?? false);
    });
  }

  Future<void> _dismissSwipeHint() async {
    if (!_showSwipeHint) return;

    setState(() {
      _showSwipeHint = false;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_swipeHintKey, true);
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> _loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSize = prefs.getDouble('adhkar_font_size');

    if (!mounted || savedSize == null) return;

    setState(() {
      _fontSize = savedSize.clamp(18.0, 40.0);
    });
  }

  Future<void> _changeFontSize(double change) async {
    final newSize = (_fontSize + change).clamp(18.0, 40.0);

    setState(() {
      _fontSize = newSize;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('adhkar_font_size', newSize);
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final look = context.look;
    final contentAsync = ref.watch(adhkarContentProvider);
    final sourcesAsync = ref.watch(adhkarSourcesProvider);
    final favoritesAsync = ref.watch(adhkarFavoritesProvider);
    final progressAsync = ref.watch(adhkarProgressProvider);

    return contentAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('الذكر')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: const Text('الذكر')),
        body: const Center(child: Text('تعذر تحميل محتوى الذكر')),
      ),
      data: (content) {
        final categoryItems = content.itemsByCategory(widget.categoryId);

        final initialIndex = categoryItems.indexWhere(
          (item) => item.id == widget.itemId,
        );

        if (initialIndex == -1) {
          return Scaffold(
            backgroundColor: look.bg,
            appBar: AppBar(
              backgroundColor: look.bg,
              foregroundColor: look.ink,
              title: const Text('الذكر'),
            ),
            body: const Center(child: Text('هذا الذكر غير موجود في التصنيف')),
          );
        }

        _currentIndex ??= initialIndex;
        _pageController ??= PageController(initialPage: initialIndex);

        final currentIndex = _currentIndex!;
        final item = categoryItems[currentIndex];

        final isFavorite =
            favoritesAsync.asData?.value.any(
              (favorite) => favorite.itemId == item.id,
            ) ??
            false;

        return Scaffold(
          backgroundColor: look.bg,
          appBar: AppBar(
            backgroundColor: look.bg,
            foregroundColor: look.ink,
            elevation: 0,
            title: const Text('قراءة الذكر'),
            actions: [
              IconButton(
                tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                onPressed: () async {
                  if (isFavorite) {
                    await removeAdhkarFavorite(ref, item.id);
                  } else {
                    await addAdhkarFavorite(ref, item.id);
                  }
                },
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_outline,
                  color: isFavorite ? Colors.redAccent : look.ink,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Stack(
              children: [
                const Positioned.fill(child: LookBackground()),
                PageView.builder(
                  controller: _pageController,
                  itemCount: categoryItems.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                    _dismissSwipeHint();
                  },
                  itemBuilder: (context, index) {
                    final pageItem = categoryItems[index];

                    final storedCompletedCount =
                        progressAsync.asData?.value
                            .where((progress) => progress.itemId == pageItem.id)
                            .firstOrNull
                            ?.completedCount ??
                        0;
                    final pageCompletedCount =
                        _localProgress[pageItem.id] ?? storedCompletedCount;

                    return ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        _buildDhikrCard(look, pageItem),
                        const SizedBox(height: 12),
                        _buildFontControls(look),
                        const SizedBox(height: 20),
                        _buildCounter(
                          context,
                          ref,
                          look,
                          pageItem,
                          pageCompletedCount,
                        ),
                        if (pageItem.references.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildSectionTitle(
                            look,
                            'المصدر والتخريج',
                            Icons.menu_book_outlined,
                          ),
                          const SizedBox(height: 10),
                          sourcesAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stackTrace) =>
                                const Text('تعذر تحميل بيانات المصادر'),
                            data: (catalog) => Column(
                              children: [
                                for (final reference in pageItem.references)
                                  _buildReferenceCard(look, reference, catalog),
                              ],
                            ),
                          ),
                        ],
                        if (pageItem.virtues.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildSectionTitle(
                            look,
                            'فضل الذكر',
                            Icons.info_outline,
                          ),
                          const SizedBox(height: 10),
                          for (final virtue in pageItem.virtues)
                            _buildInfoCard(
                              look,
                              virtue.text,
                              Icons.info_outline,
                            ),
                        ],
                        if (pageItem.notes != null &&
                            pageItem.notes!.trim().isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildSectionTitle(
                            look,
                            'ملاحظات',
                            Icons.info_outline,
                          ),
                          const SizedBox(height: 10),
                          _buildInfoCard(
                            look,
                            pageItem.notes!,
                            Icons.notes_outlined,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                if (_showSwipeHint)
                  Positioned(
                    top: 12,
                    left: 18,
                    right: 18,
                    child: Material(
                      color: look.surface,
                      borderRadius: BorderRadius.circular(look.radius),
                      elevation: 3,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(look.radius),
                        onTap: _dismissSwipeHint,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(Icons.swipe, color: look.gold),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'اسحب يمينًا أو يسارًا للانتقال بين الأذكار',
                                  style: TextStyle(
                                    color: look.ink,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Icon(Icons.close, color: look.sub, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFontControls(dynamic look) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'تصغير الخط',
            onPressed: _fontSize <= 18 ? null : () => _changeFontSize(-2),
            icon: const Icon(Icons.remove),
          ),
          Text(
            'حجم الخط ${_fontSize.round()}',
            style: TextStyle(color: look.ink, fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: 'تكبير الخط',
            onPressed: _fontSize >= 40 ? null : () => _changeFontSize(2),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildDhikrCard(dynamic look, AdhkarItem item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          SelectableText(
            item.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(color: look.ink, fontSize: _fontSize, height: 2),
          ),
          const SizedBox(height: 20),
          IconButton(
            tooltip: 'نسخ الذكر',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: item.text));

              if (!mounted) return;

              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('تم نسخ الذكر')));
            },
            icon: Icon(Icons.content_copy_outlined, color: look.sub),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLocalCounter(
    WidgetRef ref,
    String itemId,
    int count,
  ) async {
    setState(() => _localProgress[itemId] = count);
    await saveAdhkarProgress(ref, itemId: itemId, completedCount: count);
  }

  Widget _buildCounter(
    BuildContext context,
    WidgetRef ref,
    UiLook look,
    AdhkarItem item,
    int completedCount,
  ) {
    final target = item.repeatCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Column(
        children: [
          Text(
            'عدد مرات الذكر',
            style: TextStyle(
              color: look.ink,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            target == null ? '$completedCount' : '$completedCount / $target',
            style: TextStyle(
              color: look.accent,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (target != null && target > 0) ...[
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: (completedCount / target).clamp(0.0, 1.0),
              backgroundColor: look.line,
              color: look.accent,
              minHeight: 7,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    final counter = TasbihCounter(count: completedCount);
                    final (nextCounter, _) = counter.tap();
                    await _saveLocalCounter(ref, item.id, nextCounter.count);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('تسبيح'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                tooltip: 'إعادة العداد',
                onPressed: () async {
                  final counter = TasbihCounter(count: completedCount);
                  await _saveLocalCounter(ref, item.id, counter.reset().count);
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(dynamic look, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: look.accent),
        const SizedBox(width: 9),
        Text(
          title,
          style: TextStyle(
            color: look.ink,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildReferenceCard(
    dynamic look,
    AdhkarReference reference,
    AdhkarSourceCatalog catalog,
  ) {
    final source = catalog.sourceById(reference.sourceId);

    final details = <String>[
      if (source != null) source.name,
      if (reference.surah != null) 'السورة: ${reference.surah}',
      if (reference.ayahStart != null)
        'الآية: ${reference.ayahStart}'
            '${reference.ayahEnd != null && reference.ayahEnd != reference.ayahStart ? ' - ${reference.ayahEnd}' : ''}',
      if (reference.book != null) 'الكتاب: ${reference.book}',
      if (reference.chapter != null) 'الباب: ${reference.chapter}',
      if (reference.hadithNumber != null)
        'رقم الحديث: ${reference.hadithNumber}',
      if (reference.companion != null) 'الراوي: ${reference.companion}',
      if (reference.grading != null) 'الدرجة: ${reference.grading}',
      if (reference.grader != null) 'المحدّث أو المحقق: ${reference.grader}',
      if (reference.gradingSource != null)
        'مصدر الحكم: ${reference.gradingSource}',
    ];

    return _buildInfoCard(
      look,
      details.isEmpty ? 'لم تُسجل تفاصيل المرجع بعد.' : details.join('\n'),
      Icons.library_books_outlined,
    );
  }

  Widget _buildInfoCard(dynamic look, String text, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: look.accent),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              text,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: look.ink, height: 1.7),
            ),
          ),
        ],
      ),
    );
  }
}
