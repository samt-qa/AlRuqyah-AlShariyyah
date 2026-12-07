package com.mawsoaa.ruqya.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.mawsoaa.ruqya.R
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import org.json.JSONException
import org.json.JSONObject

/**
 * «آية اليوم / ذكر اليوم». The app stores a week of passages keyed by date
 * (see HomeWidgetsService.updateDailyPassage); this provider shows today's entry,
 * so the widget keeps changing daily even if the app is not opened for a few days.
 */
class DailyPassageWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val passage = todayPassage(widgetData)
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_daily_passage).apply {
            // Without data yet, the layout's placeholder ayah stays visible.
            if (passage != null) {
              setTextViewText(R.id.widget_daily_label, passage.label)
              setTextViewText(R.id.widget_daily_text, passage.text)
              setTextViewText(R.id.widget_daily_reference, passage.reference)
            }
            setOnClickPendingIntent(R.id.widget_root, WidgetLaunch.openVolume(context, passage?.volumeId))
          }
      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }

  private class Passage(val label: String, val text: String, val reference: String, val volumeId: Int)

  /** Today's entry, else the most recent past one, else the earliest stored one. */
  private fun todayPassage(widgetData: SharedPreferences): Passage? {
    val raw = widgetData.getString(KEY_PASSAGES, null) ?: return null
    return try {
      val byDate = JSONObject(raw)
      val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
      val dates = byDate.keys().asSequence().toList()
      val key = dates.filter { it <= today }.maxOrNull() ?: dates.minOrNull() ?: return null
      val entry = byDate.getJSONObject(key)
      Passage(
          label = entry.getString("label"),
          text = entry.getString("text"),
          reference = entry.getString("reference"),
          volumeId = entry.getInt("volume"),
      )
    } catch (e: JSONException) {
      null
    }
  }

  private companion object {
    const val KEY_PASSAGES = "daily_passages"
  }
}
