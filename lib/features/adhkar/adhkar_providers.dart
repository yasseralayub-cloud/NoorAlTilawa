
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../mushaf/mushaf_providers.dart';

import '../../core/db/user_database.dart';
import 'data/adhkar_content.dart';
import 'data/adhkar_source.dart';
import 'data/adhkar_update_service.dart';
import 'services/adhkar_widget_sync.dart';

class _AdhkarContentBundle {
  const _AdhkarContentBundle({
    required this.catalog,
    required this.content,
  });

  final AdhkarSourceCatalog catalog;
  final AdhkarContent content;
}

/// تحميل المحتوى من الحزمة المثبتة، أو من أصول التطبيق عند عدم وجودها.
final _adhkarContentBundleProvider =
    FutureProvider<_AdhkarContentBundle>((ref) async {
  final service = AdhkarUpdateService();

  try {
    final installed = await service.installed();

    if (installed != null) {
      try {
        final catalog = AdhkarSourceCatalog.parse(
          await installed.file('sources.json').readAsString(),
        );

        final sources = {
          for (final source in catalog.sources)
            source.id: source.type,
        };

        final content = AdhkarContent.parse(
          await installed.file('adhkar.json').readAsString(),
          sources: sources,
        );

        return _AdhkarContentBundle(
          catalog: catalog,
          content: content,
        );
      } catch (_) {
        // عند تعذر قراءة الحزمة المثبتة نرجع إلى أصول التطبيق.
      }
    }

    final catalog = await AdhkarSourceCatalog.load();

    final sources = {
      for (final source in catalog.sources)
        source.id: source.type,
    };

    final content = await AdhkarContent.load(sources: sources);

    return _AdhkarContentBundle(
      catalog: catalog,
      content: content,
    );
  } finally {
    service.close();
  }
});

/// تحميل فهرس مصادر الأذكار والأدعية.
final adhkarSourcesProvider =
    FutureProvider<AdhkarSourceCatalog>((ref) async {
  final bundle = await ref.watch(_adhkarContentBundleProvider.future);
  return bundle.catalog;
});

/// تحميل الأذكار والتحقق من ارتباط مراجعها بالمصادر.
final adhkarContentProvider = FutureProvider<AdhkarContent>((ref) async {
  final bundle = await ref.watch(_adhkarContentBundleProvider.future);
  return bundle.content;
});

/// فحص توفر تحديث جديد لحزمة الأذكار.
final adhkarUpdateInfoProvider = FutureProvider<AdhkarUpdateInfo?>(
  (ref) async {
    final service = AdhkarUpdateService();

    try {
      return await service.checkForUpdate();
    } catch (_) {
      // فشل الاتصال لا يؤثر في عرض الأذكار أو استخدامها.
      return null;
    } finally {
      service.close();
    }
  },
);

/// تنزيل التحديث وتثبيته، ثم إعادة تحميل المحتوى.
Future<InstalledAdhkarContent> downloadAdhkarUpdate(
  WidgetRef ref, {
  void Function(int received, int total)? onProgress,
}) async {
  final service = AdhkarUpdateService();

  try {
    final installed = await service.downloadAndInstall(
      onProgress: onProgress,
    );

    ref.invalidate(_adhkarContentBundleProvider);
    ref.invalidate(adhkarSourcesProvider);
    ref.invalidate(adhkarContentProvider);
    ref.invalidate(adhkarUpdateInfoProvider);

    return installed;
  } finally {
    service.close();
  }
}

/// الأذكار والأدعية التي أضافها المستخدم إلى المفضلة.
final adhkarFavoritesProvider =
    StreamProvider<List<AdhkarFavoriteRow>>((ref) {
  final db = ref.watch(userDatabaseProvider);

  return db.select(db.adhkarFavorites).watch();
});

/// تقدم المستخدم في تكرار الأذكار.
final adhkarProgressProvider =
    StreamProvider<List<AdhkarProgressRow>>((ref) {
  final db = ref.watch(userDatabaseProvider);

  return db.select(db.adhkarProgress).watch();
});

/// مزامنة قائمة المفضلة مع ودجت الشاشة الرئيسية.
Future<void> _syncAdhkarWidget(WidgetRef ref) async {
  try {
    final db = ref.read(userDatabaseProvider);

    final favorites = await (db.select(db.adhkarFavorites)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.addedAt),
          ]))
        .get();

    final content = await ref.read(adhkarContentProvider.future);

    await AdhkarWidgetSync.sync(
      favoriteIds: favorites.map((item) => item.itemId).toList(),
      content: content,
    );
  } catch (_) {
    // لا نمنع حفظ المفضلة إذا تعذرت مزامنة الودجت.
  }
}

/// إضافة ذكر إلى المفضلة.
Future<void> addAdhkarFavorite(
  WidgetRef ref,
  String itemId,
) async {
  final db = ref.read(userDatabaseProvider);

  await db.into(db.adhkarFavorites).insertOnConflictUpdate(
    AdhkarFavoritesCompanion.insert(
      itemId: itemId,
    ),
  );

  await _syncAdhkarWidget(ref);
}

/// إزالة ذكر من المفضلة.
Future<void> removeAdhkarFavorite(
  WidgetRef ref,
  String itemId,
) async {
  final db = ref.read(userDatabaseProvider);

  await (db.delete(db.adhkarFavorites)
        ..where((t) => t.itemId.equals(itemId)))
      .go();

  await _syncAdhkarWidget(ref);
}

/// حفظ عدد مرات التكرار المكتملة.
Future<void> saveAdhkarProgress(
  WidgetRef ref, {
  required String itemId,
  required int completedCount,
}) async {
  final db = ref.read(userDatabaseProvider);

  await db.into(db.adhkarProgress).insertOnConflictUpdate(
    AdhkarProgressCompanion.insert(
      itemId: itemId,
      completedCount: Value(completedCount),
      updatedAt: Value(DateTime.now()),
    ),
  );
}
