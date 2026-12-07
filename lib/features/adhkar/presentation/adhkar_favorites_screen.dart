import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/interface_style.dart';
import '../adhkar_providers.dart';

class AdhkarFavoritesScreen extends ConsumerWidget {
  const AdhkarFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = context.look;
    final contentAsync = ref.watch(adhkarContentProvider);
    final favoritesAsync = ref.watch(adhkarFavoritesProvider);

    return Scaffold(
      backgroundColor: look.bg,
      appBar: AppBar(
        backgroundColor: look.bg,
        foregroundColor: look.ink,
        elevation: 0,
        title: const Text('الأذكار والأدعية المفضلة'),
      ),
      body: contentAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: look.accent),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 42, color: look.sub),
                const SizedBox(height: 12),
                Text(
                  'تعذر تحميل المحتوى',
                  style: TextStyle(color: look.ink),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(adhkarContentProvider);
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
        data: (content) => favoritesAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: look.accent),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              'تعذر تحميل المفضلة',
              style: TextStyle(color: look.ink),
            ),
          ),
          data: (favorites) {
            if (favorites.isEmpty) {
              return _EmptyFavoritesState(look: look);
            }

            final favoriteIds = favorites
                .map((favorite) => favorite.itemId)
                .toSet();

            final items = content.items
                .where((item) => favoriteIds.contains(item.id))
                .toList();

            if (items.isEmpty) {
              return _EmptyFavoritesState(look: look);
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];

                return Container(
                  decoration: BoxDecoration(
                    color: look.surface,
                    borderRadius: BorderRadius.circular(look.radius),
                    border: Border.all(color: look.line),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 8,
                      top: 12,
                      bottom: 12,
                    ),
                    title: Text(
                      item.text,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: look.ink,
                        fontSize: 19,
                        height: 1.8,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.repeat,
                            size: 17,
                            color: look.sub,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.repeatCount == null
                                ? 'التكرار غير محدد'
                                : 'عدد التكرار: ${item.repeatCount}',
                            style: TextStyle(color: look.sub),
                          ),
                        ],
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'إزالة من المفضلة',
                      onPressed: () async {
                        await removeAdhkarFavorite(ref, item.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تمت إزالة الذكر من المفضلة'),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.favorite,
                        color: look.accent,
                      ),
                    ),
                    onTap: () {
                      context.push(
                        '/adhkar/category/${item.categoryId}/item/${item.id}',
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _EmptyFavoritesState extends StatelessWidget {
  const _EmptyFavoritesState({required this.look});

  final dynamic look;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 56,
              color: look.accent,
            ),
            const SizedBox(height: 16),
            Text(
              'قائمة المفضلة فارغة',
              style: TextStyle(
                color: look.ink,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'أضف الأذكار والأدعية التي تحبها إلى المفضلة لتصل إليها بسهولة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: look.sub,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}