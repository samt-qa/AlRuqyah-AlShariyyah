package com.mawsoaa.ruqya.widget

import android.app.PendingIntent
import android.content.Context
import android.net.Uri
import com.mawsoaa.ruqya.MainActivity
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/** Tap actions shared by the home-screen widgets. */
internal object WidgetLaunch {

  /**
   * Opens the app; with a [volumeId] the Flutter side (HomeWidgetsBridge) receives
   * `ruqya://volume/<id>` and opens that volume in the reader.
   */
  fun openVolume(context: Context, volumeId: Int?): PendingIntent =
      HomeWidgetLaunchIntent.getActivity(
          context,
          MainActivity::class.java,
          volumeId?.let { Uri.parse("ruqya://volume/$it") },
      )
}
