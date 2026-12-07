
import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../data/adhkar_content.dart';

/// ظ…ط²ط§ظ…ظ†ط© ط§ظ„ط£ط°ظƒط§ط± ط§ظ„ظ…ظپط¶ظ„ط© ظ…ط¹ ظˆط¯ط¬طھ ط§ظ„ط´ط§ط´ط© ط§ظ„ط±ط¦ظٹط³ظٹط©.
class AdhkarWidgetSync {
  static const String widgetItemsKey = 'adhkar_widget_items';
  static const String widgetIndexKey = 'adhkar_widget_index';

  static const String androidProvider =
      'app.tibyan.tibyan.AdhkarWidgetProvider';

  static Future<void> sync({
    required List<String> favoriteIds,
    required AdhkarContent content,
  }) async {
    final itemsById = {
      for (final item in content.items) item.id: item,
    };

    final categoriesById = {
      for (final category in content.categories)
        category.id: category.title,
    };

    final widgetItems = <Map<String, dynamic>>[];

    for (final id in favoriteIds) {
      final item = itemsById[id];

      // طھط¬ط§ظ‡ظ„ ط£ظٹ ظ…ط¹ط±ظ‘ظپ ظ„ظ… ظٹط¹ط¯ ظ…ظˆط¬ظˆط¯ظ‹ط§ ظپظٹ ط§ظ„ظ…ط­طھظˆظ‰ ط§ظ„ظ…ط­ظ„ظٹ.
      if (item == null) continue;

      widgetItems.add({
        'id': item.id,
        'text': item.text,
        'categoryId': item.categoryId,
        'categoryTitle':
            categoriesById[item.categoryId] ?? '',
        'repeatCount': item.repeatCount,
      });
    }

    await HomeWidget.saveWidgetData<String>(
      widgetItemsKey,
      jsonEncode(widgetItems),
    );

    await HomeWidget.updateWidget(
      qualifiedAndroidName: androidProvider,
    );
  }
}

