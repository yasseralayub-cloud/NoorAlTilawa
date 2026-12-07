import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/content_database.dart';
import '../../core/router/cover_observer.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../khatma/domain/khatmah.dart' show EntryPoint;
import '../khatma/domain/reading_tracker.dart';
import '../khatma/khatma_providers.dart';
import '../mushaf/data/mushaf_repository.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../mushaf/presentation/navigation.dart';
import '../mushaf/presentation/widgets/fasil_sheet.dart' show showSaveToFasil;
import 'under_verse.dart';

/// The continuous view: a surah verse after verse in the KFGQPC text, with
/// the reader's choice under each verse (a translation or two, al-Muyassar,
/// or nothing). It opens at [ayah]. The text is the Hafs text whatever
/// edition is being read (docs/features/translation_under_ayah.md).
class ContinuousScreen extends ConsumerWidget {
  const ContinuousScreen({
    super.key,
    required this.surah,
    this.ayah = 1,
    this.entry = EntryPoint.other,
  });

  final int surah;
  final int ayah;

  /// Where the reading was opened from (see [MushafScreen.entry]).
  final EntryPoint entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value;
    final row = surahs == null || surah < 1 || surah > surahs.length
        ? null
        : surahs[surah - 1];
    final ayahs = ref.watch(surahAyahsProvider(surah)).value;
    final riwaya = ref.watch(editionProvider).isRiwaya;
    final fontScale = ref.watch(
      settingsProvider.select((s) => s.quranFontScale),
    );

    return LookScaffold(
      maxWidth: double.infinity,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(
              titleWidget: Text(
                row == null ? '' : l.surahWord(surahName(context, row)),
              ),
              actions: [
                IconButton(
                  tooltip: 'تصغير الخط',
                  icon: const Icon(Icons.text_decrease),
                  onPressed: fontScale <= 0.8
                      ? null
                      : () => ref
                            .read(settingsProvider.notifier)
                            .setQuranFontScale(
                              (fontScale - 0.1).clamp(0.8, 1.8).toDouble(),
                            ),
                ),
                IconButton(
                  tooltip: 'تكبير الخط',
                  icon: const Icon(Icons.text_increase),
                  onPressed: fontScale >= 1.8
                      ? null
                      : () => ref
                            .read(settingsProvider.notifier)
                            .setQuranFontScale(
                              (fontScale + 0.1).clamp(0.8, 1.8).toDouble(),
                            ),
                ),
                IconButton(
                  tooltip: l.underVerseTitle,
                  icon: const Icon(Icons.translate),
                  onPressed: () => showUnderVerseChooser(context),
                ),
                IconButton(
                  tooltip: l.sectionMushaf,
                  icon: const Icon(Icons.auto_stories_outlined),
                  onPressed: () =>
                      openVerse(context, ref, surah: surah, ayah: ayah),
                ),
              ],
            ),
            Expanded(
              child: ayahs == null
                  ? Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: l.loadingLabel,
                      ),
                    )
                  : _VerseList(
                      key: ValueKey('$surah:$ayah'),
                      surah: surah,
                      ayah: ayah,
                      ayahs: ayahs,
                      riwaya: riwaya,
                      fontScale: fontScale,
                      surahCount: surahs?.length ?? 114,
                      entry: entry,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseList extends ConsumerStatefulWidget {
  const _VerseList({
    super.key,
    required this.surah,
    required this.ayah,
    required this.ayahs,
    required this.riwaya,
    required this.surahCount,
    required this.entry,
    required this.fontScale,
  });

  final int surah;
  final int ayah;
  final List<AyahRow> ayahs;
  final bool riwaya;
  final int surahCount;
  final EntryPoint entry;
  final double fontScale;

  @override
  ConsumerState<_VerseList> createState() => _VerseListState();
}

class _VerseListState extends ConsumerState<_VerseList> {
  static const _center = ValueKey('center');

  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  bool _autoScrollRunning = false;
  double _autoScrollSpeed = 30;

  /// The tile of each verse built, by `ayah.id`.
  final _tiles = <int, GlobalKey>{};

  /// Counts the verses that pass through the reading zone (the middle of
  /// the screen) for the khatma, and saves the place read.
  late final ReadingTracker _tracker;
  late final AppLifecycleListener _lifecycle;
  Route<dynamic>? _route;
  int? _saved;

  int get surah => widget.surah;
  int get ayah => widget.ayah;
  List<AyahRow> get ayahs => widget.ayahs;
  bool get riwaya => widget.riwaya;
  int get surahCount => widget.surahCount;

  @override
  void initState() {
    super.initState();
    // The tracker's callbacks also run from dispose, when ref is no longer
    // usable: they read through the container.
    final c = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(khatmaServiceProvider);
    _tracker = ReadingTracker(
      mode: 'continuous',
      onPageRead: (_) {},
      onVersesRead: (r) => unawaited(
        service
            .versesRead(
              r,
              entry: widget.entry,
              mode: 'continuous',
              edition: c.read(editionProvider).name,
            )
            .catchError((_) {}),
      ),
      onSessionEnd: (s) => unawaited(
        service.sessionEnded(s, entry: widget.entry).catchError((_) {}),
      ),
      verseWeight: (id) =>
          c.read(quranIndexProvider).value?.weight(id) ?? 1 / 15,
      minDwell: Duration(
        seconds: ref.read(settingsProvider).readingSpeed.secondsPerPage,
      ),
    );
    ref.read(quranIndexProvider.future).ignore();
    final landed = ayahs.where((a) => a.number == ayah).firstOrNull;
    if (widget.entry.countsOnlyAfterLanding && landed != null) {
      _tracker.onlyAfterVerse = landed.id;
    }
    _lifecycle = AppLifecycleListener(onHide: _tracker.end, onShow: _look);
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) coverObserver.unsubscribe(_route!);
      _route = route;
      coverObserver.subscribe(route, _tracker.freeze);
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    _lifecycle.dispose();
    if (_route != null) coverObserver.unsubscribe(_route!);
    _tracker.end();
    super.dispose();
  }

  /// The verses whose tiles are in the reading zone: the middle half of
  /// the screen.
  void _look() {
    if (!mounted) return;
    final height = MediaQuery.sizeOf(context).height;
    final top = height * 0.25, bottom = height * 0.75;
    final inZone = <int>[];
    for (final MapEntry(key: id, value: key) in _tiles.entries) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y + box.size.height > top && y < bottom) inZone.add(id);
    }
    inZone.sort();
    _tracker.showVerses(inZone, edition: ref.read(editionProvider).name);
    if (inZone.isNotEmpty && inZone.first != _saved) {
      _saved = inZone.first;
      unawaited(_save(inZone.first));
    }
  }

  /// The first verse in the zone is the last place read.
  Future<void> _save(int id) async {
    final row = ayahs.where((a) => a.id == id).firstOrNull;
    if (row == null) return;
    try {
      final page = await ref.read(
        versePageProvider((row.surah, row.number)).future,
      );
      await ref
          .read(userDatabaseProvider)
          .savePosition(
            edition: ref.read(editionProvider).name,
            view: 'continuous',
            surah: row.surah,
            ayah: row.number,
            page: page,
          );
    } catch (_) {}
  }

  void _toggleAutoScroll() {
    if (_autoScrollTimer != null) {
      _pauseAutoScroll();
      return;
    }

    if (!_scrollController.hasClients) return;

    setState(() => _autoScrollRunning = true);

    _autoScrollTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) {
        if (!mounted || !_scrollController.hasClients) return;

        final position = _scrollController.position;
        if (!position.hasContentDimensions) return;

        final next = (position.pixels + _autoScrollSpeed / 60)
            .clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            )
            .toDouble();

        final reachedEnd = next >= position.maxScrollExtent;

        if (next != position.pixels) {
          position.jumpTo(next);
        }

        if (reachedEnd) {
          _pauseAutoScroll();
        }
      },
    );
  }

  void _pauseAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;

    if (mounted && _autoScrollRunning) {
      setState(() => _autoScrollRunning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final basmala = ref.watch(basmalaProvider).value;
    _tracker.minDwell = Duration(
      seconds: ref
          .watch(settingsProvider.select((s) => s.readingSpeed))
          .secondsPerPage,
    );

    // The list from its top: the header, the verses, the way on.
    final items = <Widget>[
      _Header(
        basmala: surah != 1 && surah != 9 ? basmala : null,
        note: riwaya ? l.hafsTextNote : null,
        fontScale: widget.fontScale,
      ),
      for (final a in ayahs)
        _VerseTile(
          key: _tiles.putIfAbsent(a.id, GlobalKey.new),
          verse: a,
          fontScale: widget.fontScale,
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        child: Row(
          children: [
            if (surah > 1)
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.pushReplacement('/read?s=${surah - 1}'),
                  child: Text(l.previousSurah),
                ),
              ),
            if (surah > 1 && surah < surahCount) const SizedBox(width: 12),
            if (surah < surahCount)
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      context.pushReplacement('/read?s=${surah + 1}'),
                  child: Text(l.nextSurah),
                ),
              ),
          ],
        ),
      ),
    ];
    // Opens at the verse: what is above it grows upward from the centre.
    final at = ayahs.indexWhere((a) => a.number == ayah);
    final center = at <= 0 ? 0 : at + 1;
    final above = items.sublist(0, center).reversed.toList();
    final below = items.sublist(center);

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _pauseAutoScroll();
        _tracker.touch();
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n is ScrollUpdateNotification || n is ScrollEndNotification) {
            _look();
          }
          return false;
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            SelectionArea(
              child: CustomScrollView(
                controller: _scrollController,
                center: _center,
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => above[i],
                  childCount: above.length,
                ),
              ),
              SliverList(
                key: _center,
                delegate: SliverChildBuilderDelegate(
                  (context, i) => below[i],
                  childCount: below.length,
                ),
              ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 8,
            child: SafeArea(
              top: false,
              child: Center(
                child: Material(
                  color: Theme.of(context)
                      .colorScheme.surface
                      .withValues(alpha: 0.96),
                  elevation: 4,
                  borderRadius: BorderRadius.circular(28),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: _autoScrollRunning
                              ? '\u0625\u064a\u0642\u0627\u0641 \u0627\u0644\u062a\u062d\u0631\u064a\u0643'
                              : '\u062a\u0634\u063a\u064a\u0644 \u0627\u0644\u062a\u062d\u0631\u064a\u0643',
                          onPressed: _toggleAutoScroll,
                          icon: Icon(
                            _autoScrollRunning
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                            size: 28,
                          ),
                        ),
                        Text(
                          '\u0627\u0644\u0633\u0631\u0639\u0629',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 120,
                          child: Slider(
                            value: _autoScrollSpeed,
                            min: 10,
                            max: 100,
                            divisions: 18,
                            label: _autoScrollSpeed.round().toString(),
                            onChanged: (value) {
                              setState(() => _autoScrollSpeed = value);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 28,
                          child: Text(
                            _autoScrollSpeed.round().toString(),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
        ),
      );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.basmala, this.note, required this.fontScale});

  final String? basmala;
  final String? note;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          if (note != null)
            Text(note!, style: TextStyle(color: t.muted, fontSize: 12)),
          if (basmala != null)
            Text(
              basmala!,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 24 * fontScale,
                height: 2,
                color: t.ink,
              ),
            ),
        ],
      ),
    );
  }
}

class _VerseTile extends ConsumerWidget {
  const _VerseTile({super.key, required this.verse, required this.fontScale});

  final AyahRow verse;
  final double fontScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens.colors;
    final pageAsync = ref.watch(
      versePageProvider((verse.surah, verse.number)),
    );
    final previousPageAsync = verse.number > 1
        ? ref.watch(versePageProvider((verse.surah, verse.number - 1)))
        : null;

    final page = pageAsync.value;
    final previousPage = previousPageAsync?.value;
    final isNewPage = page != null &&
        (verse.number == 1 ||
            (previousPage != null && previousPage != page));

    final checkpoint = ref.watch(readingCheckpointProvider).value;
    final isCheckpoint = checkpoint != null &&
        checkpoint.view == 'continuous' &&
        checkpoint.surah == verse.surah &&
        checkpoint.ayah == verse.number;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isNewPage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Material(
              color: t.goldText.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  await ref.read(userDatabaseProvider).saveReadingCheckpoint(
                    view: 'continuous',
                    surah: verse.surah,
                    ayah: verse.number,
                    page: page,
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('\u062a\u0645 \u062d\u0641\u0638 \u0645\u0648\u0636\u0639\u0643 \u0628\u0646\u062c\u0627\u062d'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: t.goldText.withValues(alpha: 0.35),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isCheckpoint
                            ? Icons.bookmark_added
                            : Icons.bookmark_add_outlined,
                        color: t.goldText,
                        size: 19,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        isCheckpoint
                            ? 'هذا موضع وصلت هنا المحفوظ'
                            : 'وصلت هنا — اضغط لحفظ موضعك',
                        style: TextStyle(
                          color: t.goldText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (isNewPage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Row(
              children: [
                Expanded(child: Divider(color: t.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'الصفحة $page',
                    style: TextStyle(
                      color: t.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: t.border)),
              ],
            ),
          ),
        InkWell(
          onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (sheetContext) => SafeArea(
              child: Wrap(
                children: [
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('التفسير ومعاني الآية'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push(
                        '/mushaf/tafsir?s=${verse.surah}&a=${verse.number}',
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.bookmark_add_outlined),
                    title: const Text('إضافة إلى العلامات المرجعية'),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      final int resolvedPage = page ??
                          await ref.read(
                            versePageProvider(
                              (verse.surah, verse.number),
                            ).future,
                          );
                      if (!context.mounted) return;
                      await showSaveToFasil(
                        context,
                        ref,
                        verse: (
                          surah: verse.surah,
                          ayah: verse.number,
                        ),
                        page: resolvedPage,
                        view: 'continuous',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: t.border, width: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${verse.displayBody} '),
                      TextSpan(
                        text: verse.displayNumber,
                        style: TextStyle(color: t.marker),
                      ),
                    ],
                  ),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.justify,
                  style: TextStyle(
                    fontFamily: 'UthmanicHafs',
                    fontSize: 24 * fontScale,
                    height: 2,
                    color: t.ink,
                  ),
                ),
                UnderVerseTexts(
                  surah: verse.surah,
                  ayah: verse.number,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}


