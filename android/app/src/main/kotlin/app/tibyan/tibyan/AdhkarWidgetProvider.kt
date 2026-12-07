
package app.tibyan.tibyan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class AdhkarWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val rawItems = widgetData.getString(ITEMS_KEY, "[]") ?: "[]"
    val items = try {
      JSONArray(rawItems)
    } catch (_: Exception) {
      JSONArray()
    }

    val count = items.length()
    val index = if (count == 0) 0 else
      widgetData.getInt(INDEX_KEY, 0).coerceIn(0, count - 1)

    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.adhkar_widget)
      views.applyDirection(R.id.adhkar_root, widgetData, alwaysRtl = true)

      views.setTextViewText(
          R.id.adhkar_title,
          context.getString(R.string.adhkar_widget_label),
      )

      if (count == 0) {
        views.setTextViewText(
            R.id.adhkar_text,
            context.getString(R.string.adhkar_widget_empty),
        )
        views.setTextViewText(R.id.adhkar_category, "")
        views.setViewVisibility(R.id.adhkar_navigation, View.GONE)

        views.setOnClickPendingIntent(
            R.id.adhkar_root,
            HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("tibyan://adhkar/favorites?homeWidget"),
            ),
        )
      } else {
        val item = items.getJSONObject(index)
        val itemId = item.optString("id")
        val categoryId = item.optString("categoryId")
        val text = item.optString("text")
        val category = item.optString("categoryTitle")

        views.setTextViewText(R.id.adhkar_text, text)
        views.setTextViewText(R.id.adhkar_category, category)
        views.setViewVisibility(R.id.adhkar_navigation, View.VISIBLE)

        val uri = Uri.Builder()
            .scheme("tibyan")
            .authority("adhkar")
            .appendPath("category")
            .appendPath(categoryId)
            .appendPath("item")
            .appendPath(itemId)
            .appendQueryParameter("homeWidget", "")
            .build()

        views.setOnClickPendingIntent(
            R.id.adhkar_root,
            HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                uri,
            ),
        )

        views.setOnClickPendingIntent(
            R.id.adhkar_previous,
            navigationIntent(context, PREVIOUS, id),
        )
        views.setOnClickPendingIntent(
            R.id.adhkar_next,
            navigationIntent(context, NEXT, id),
        )
      }

      appWidgetManager.updateAppWidget(id, views)
    }
  }

  override fun onReceive(context: Context, intent: Intent) {
    if (intent.action != PREVIOUS && intent.action != NEXT) {
      return super.onReceive(context, intent)
    }

    val prefs = context.getSharedPreferences(
        PREFERENCES,
        Context.MODE_PRIVATE,
    )

    val rawItems = prefs.getString(ITEMS_KEY, "[]") ?: "[]"
    val count = try {
      JSONArray(rawItems).length()
    } catch (_: Exception) {
      0
    }

    if (count > 0) {
      val current = prefs.getInt(INDEX_KEY, 0).coerceIn(0, count - 1)
      val next = when (intent.action) {
        PREVIOUS -> (current - 1 + count) % count
        else -> (current + 1) % count
      }

      prefs.edit().putInt(INDEX_KEY, next).apply()
    }

    val manager = AppWidgetManager.getInstance(context)
    val ids = manager.getAppWidgetIds(
        ComponentName(context, AdhkarWidgetProvider::class.java),
    )
    onUpdate(context, manager, ids, prefs)
  }

  private fun navigationIntent(
      context: Context,
      action: String,
      widgetId: Int,
  ): PendingIntent {
    val intent = Intent(context, AdhkarWidgetProvider::class.java)
        .setAction(action)
        .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)

    return PendingIntent.getBroadcast(
        context,
        if (action == PREVIOUS) widgetId * 2 else widgetId * 2 + 1,
        intent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
  }

  companion object {
    const val PREVIOUS = "app.tibyan.tibyan.ADHKAR_PREVIOUS"
    const val NEXT = "app.tibyan.tibyan.ADHKAR_NEXT"

    const val PREFERENCES = "HomeWidgetPreferences"
    const val ITEMS_KEY = "adhkar_widget_items"
    const val INDEX_KEY = "adhkar_widget_index"
  }
}
