package com.mawsoaa.ruqya.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.mawsoaa.ruqya.R
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * «تابع القراءة»: last opened volume and its progress, pushed by the app
 * (see HomeWidgetsService.updateContinueReading). Tapping opens that volume.
 */
class ContinueReadingWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val volumeId = if (widgetData.contains(KEY_VOLUME_ID)) widgetData.getInt(KEY_VOLUME_ID, 0) else null
    val title = widgetData.getString(KEY_TITLE, null)
    val progress = widgetData.getString(KEY_PROGRESS, null)
    val percent = widgetData.getInt(KEY_PERCENT, 0)

    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_continue_reading).apply {
            setTextViewText(
                R.id.widget_continue_title,
                title ?: context.getString(R.string.widget_continue_empty_title),
            )
            setTextViewText(
                R.id.widget_continue_progress,
                progress ?: context.getString(R.string.widget_continue_empty_progress),
            )
            setProgressBar(R.id.widget_continue_bar, 100, if (volumeId == null) 0 else percent, false)
            setOnClickPendingIntent(R.id.widget_root, WidgetLaunch.openVolume(context, volumeId))
          }
      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }

  private companion object {
    const val KEY_VOLUME_ID = "continue_volume_id"
    const val KEY_TITLE = "continue_title"
    const val KEY_PROGRESS = "continue_progress"
    const val KEY_PERCENT = "continue_percent"
  }
}
