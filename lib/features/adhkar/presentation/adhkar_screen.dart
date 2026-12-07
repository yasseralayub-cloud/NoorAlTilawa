
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/interface_style.dart';
import '../adhkar_providers.dart';
import '../data/adhkar_update_service.dart';

class AdhkarScreen extends ConsumerStatefulWidget {
  const AdhkarScreen({super.key});

  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends ConsumerState<AdhkarScreen> {
  bool _isDownloading = false;
  double? _downloadProgress;
  String? _downloadMessage;
  bool _downloadSucceeded = false;

  Future<void> _downloadUpdate(bool isArabic) async {
    if (_isDownloading) return;

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0;
      _downloadMessage = null;
    });

    try {
      await downloadAdhkarUpdate(
        ref,
        onProgress: (received, total) {
          if (!mounted) return;

          setState(() {
            _downloadProgress =
                total > 0 ? received / total : null;
          });
        },
      );

      if (!mounted) return;

      setState(() {
        _downloadSucceeded = true;
        _downloadMessage = isArabic
            ? 'تم تنزيل التحديث وتثبيته بنجاح.'
            : 'Update downloaded and installed successfully.';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _downloadSucceeded = false;
        _downloadMessage = isArabic
            ? 'تعذر تنزيل التحديث. يمكنك المحاولة مرة أخرى.'
            : 'Could not download the update. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _downloadProgress = null;
        });
      }
    }
  }

  Widget _buildUpdateCard(
    BuildContext context,
    dynamic look,
    bool isArabic,
    AsyncValue<AdhkarUpdateInfo?> update,
  ) {
final info = update.asData?.value;

    final hasUpdate = info?.status == AdhkarUpdateStatus.updateAvailable;

    if (!hasUpdate && !_isDownloading && _downloadMessage == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.system_update_alt,
                color: look.accent,
                size: 25,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isArabic ? 'تحديث الأذكار' : 'Adhkar update',
                  style: TextStyle(
                    color: look.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isDownloading) ...[
            Text(
              isArabic
                  ? 'جارٍ تنزيل التحديث والتحقق من سلامة الملفات...'
                  : 'Downloading and verifying update files...',
              style: TextStyle(color: look.sub),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: _downloadProgress,
              color: look.accent,
            ),
          ] else if (_downloadMessage != null) ...[
            Text(
              _downloadMessage!,
              style: TextStyle(
                color: _downloadSucceeded ? look.accent : look.ink,
                height: 1.5,
              ),
            ),
          ] else ...[
            Text(
              isArabic
                  ? 'تتوفر نسخة أحدث من الأذكار والأدعية. يمكنك تنزيلها لاستخدام أحدث محتوى.'
                  : 'A newer version of adhkar and duas is available. Download it to use the latest content.',
              style: TextStyle(
                color: look.sub,
                height: 1.5,
              ),
            ),
            if (info?.remoteVersion != null) ...[
              const SizedBox(height: 6),
              Text(
                isArabic
                    ? 'الإصدار الجديد: ${info!.remoteVersion}'
                    : 'New version: ${info!.remoteVersion}',
                style: TextStyle(
                  color: look.sub,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: _isDownloading
                    ? null
                    : () => _downloadUpdate(isArabic),
                icon: const Icon(Icons.download),
                label: Text(
                  isArabic ? 'تنزيل التحديث' : 'Download update',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final update = ref.watch(adhkarUpdateInfoProvider);

    final sections = [
      (
        icon: Icons.wb_twilight_outlined,
        title: isArabic ? 'أذكار الصباح' : 'Morning Adhkar',
        description: isArabic
            ? 'أذكار تبدأ بها يومك'
            : 'Begin your day with remembrance',
        categoryId: 'morning',
      ),
      (
        icon: Icons.nights_stay_outlined,
        title: isArabic ? 'أذكار المساء' : 'Evening Adhkar',
        description: isArabic
            ? 'أذكار المساء والحفظ'
            : 'Evening remembrance and protection',
        categoryId: 'evening',
      ),
      (
        icon: Icons.event_note_outlined,
        title: isArabic ? 'أذكار متنوعة' : 'Daily Adhkar',
        description: isArabic
            ? 'أذكار الصلاة والنوم والطعام وغيرها'
            : 'Prayer, sleep, food and daily remembrance',
        categoryId: 'daily',
      ),
    ];

    return Scaffold(
      backgroundColor: look.bg,
      appBar: AppBar(
        backgroundColor: look.bg,
        foregroundColor: look.ink,
        elevation: 0,
        title: Text(
          isArabic ? 'أذكار ودعاء' : 'Adhkar & Duas',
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
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 32,
                    color: look.gold,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'الأذكار والأدعية متاحة مباشرة دون إنترنت. يمكنك التحقق من التحديثات وتنزيل أحدث نسخة عند توفرها.'
                          : 'Adhkar and duas are available immediately offline. You can check for updates and download the latest version when available.',
                      style: TextStyle(
                        color: look.ink,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            _buildUpdateCard(context, look, isArabic, update),

            const SizedBox(height: 20),

            for (final section in sections) ...[
              Card(
                color: look.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(look.radius),
                  side: BorderSide(color: look.line),
                ),
                child: ListTile(
                  onTap: () => context.push(
                    '/adhkar/category/${section.categoryId}',
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: Icon(
                    section.icon,
                    color: look.accent,
                    size: 28,
                  ),
                  title: Text(
                    section.title,
                    style: TextStyle(
                      color: look.ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    section.description,
                    style: TextStyle(color: look.sub),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: look.sub,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],

            _buildDuasSection(
              context,
              look,
              isArabic: isArabic,
            ),

            const SizedBox(height: 8),

            _buildPendingSection(
              context,
              look,
              icon: Icons.favorite_outline,
              title: isArabic ? 'المفضلة' : 'Favorites',
              description: isArabic
                  ? 'أذكارك وأدعيتك التي حفظتها'
                  : 'Your saved adhkar and duas',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingSection(
    BuildContext context,
    dynamic look, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      color: look.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(look.radius),
        side: BorderSide(color: look.line),
      ),
      child: ListTile(
        onTap: () => context.push('/adhkar/favorites'),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: Icon(
          icon,
          color: look.accent,
          size: 28,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: look.ink,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(color: look.sub),
        ),
      ),
    );
  }

  Widget _buildDuasSection(
    BuildContext context,
    dynamic look, {
    required bool isArabic,
  }) {
    return Card(
      color: look.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(look.radius),
        side: BorderSide(color: look.line),
      ),
      child: ListTile(
        onTap: () => context.push('/adhkar/duas'),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: Icon(
          Icons.volunteer_activism_outlined,
          color: look.accent,
          size: 28,
        ),
        title: Text(
          isArabic ? 'الأدعية' : 'Duas',
          style: TextStyle(
            color: look.ink,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          isArabic
              ? 'أدعية من القرآن والسنة'
              : 'Supplications from Quran and Sunnah',
          style: TextStyle(color: look.sub),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: look.sub,
        ),
      ),
    );
  }
}
