
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/interface_style.dart';
import '../adhkar_providers.dart';

class AdhkarListScreen extends ConsumerWidget {
  const AdhkarListScreen({
    super.key,
    required this.categoryId,
  });

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = context.look;
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final contentAsync = ref.watch(adhkarContentProvider);

    return Scaffold(
      backgroundColor: look.bg,
      appBar: AppBar(
        backgroundColor: look.bg,
        foregroundColor: look.ink,
        elevation: 0,
        title: Text(
          isArabic ? 'الأذكار' : 'Adhkar',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: contentAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(
              color: look.accent,
            ),
          ),
          error: (error, stackTrace) => _MessageView(
            icon: Icons.error_outline,
            message: isArabic
                ? 'تعذر تحميل الأذكار. تحقق من ملفات المحتوى المحلية.'
                : 'Could not load adhkar content.',
            color: look.ink,
          ),
          data: (content) {
            final category =
                content.categoryById(categoryId);

            if (category == null) {
              return _MessageView(
                icon: Icons.search_off,
                message: isArabic
                    ? 'هذا التصنيف غير موجود.'
                    : 'Category not found.',
                color: look.ink,
              );
            }

            final items =
                content.itemsByCategory(categoryId);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: look.surface,
                    borderRadius:
                        BorderRadius.circular(look.radius),
                    border: Border.all(color: look.line),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        color: look.gold,
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.title,
                              style: TextStyle(
                                color: look.ink,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              isArabic
                                  ? '${items.length} أذكار'
                                  : '${items.length} items',
                              style: TextStyle(
                                color: look.sub,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: look.surface,
                      borderRadius:
                          BorderRadius.circular(look.radius),
                      border: Border.all(color: look.line),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 42,
                          color: look.sub,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isArabic
                              ? 'سيتم إضافة الأذكار الموثقة لهذا القسم.'
                              : 'Verified content will be added to this section.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: look.ink,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var index = 0;
                      index < items.length;
                      index++)
                    Card(
                      color: look.surface,
                      elevation: 0,
                      margin:
                          const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(look.radius),
                        side: BorderSide(color: look.line),
                      ),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: look.bg,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: look.accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          items[index].text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            color: look.ink,
                            height: 1.8,
                          ),
                        ),
                        subtitle: items[index].repeatCount != null
                            ? Padding(
                                padding:
                                    const EdgeInsets.only(top: 8),
                                child: Text(
                                  isArabic
                                      ? 'عدد التكرار: ${items[index].repeatCount}'
                                      : 'Repeat: ${items[index].repeatCount}',
                                  style: TextStyle(
                                    color: look.sub,
                                  ),
                                ),
                              )
                            : null,
                        trailing: Icon(
                          Icons.chevron_right,
                          color: look.sub,
                        ),
                        onTap: () {
                          context.push(
                            '/adhkar/category/$categoryId/item/${items[index].id}',
                          );
                        },
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: color),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


