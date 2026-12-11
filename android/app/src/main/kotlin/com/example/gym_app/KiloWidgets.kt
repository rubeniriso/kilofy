package com.example.gym_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.LocalDate

/** The app writes today's values and tomorrow's ("next_"); after midnight
 *  the widget shows tomorrow's until the app writes again. */
private fun dayPrefix(data: SharedPreferences): String {
    val today = LocalDate.now().toString()
    return if (data.getString("next_date", null) == today) "next_" else "today_"
}

private fun openApp(context: Context, uri: String? = null) =
    HomeWidgetLaunchIntent.getActivity(
        context,
        MainActivity::class.java,
        uri?.let { Uri.parse(it) },
    )

/** «Kilo · hoy»: today's workout with its weights and a Train button. */
class TodayWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val day = dayPrefix(widgetData)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_today)
            views.setTextViewText(
                R.id.widget_header,
                widgetData.getString("header", "Kilo"),
            )
            views.setTextViewText(
                R.id.widget_title,
                widgetData.getString("${day}title", context.getString(R.string.widget_open_app)),
            )
            views.setTextViewText(
                R.id.widget_detail,
                widgetData.getString("${day}detail", ""),
            )
            views.setTextViewText(
                R.id.widget_train,
                widgetData.getString("train_label", context.getString(R.string.widget_train)),
            )
            val canTrain = widgetData.getBoolean("${day}train", false)
            views.setViewVisibility(
                R.id.widget_train,
                if (canTrain) View.VISIBLE else View.GONE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, openApp(context))
            views.setOnClickPendingIntent(
                R.id.widget_train,
                openApp(context, "kilo://train"),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

/** Workouts this week (2 / 3) and the streak of weeks. */
class WeekWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_week)
            views.setTextViewText(
                R.id.widget_week_label,
                widgetData.getString("week_label", context.getString(R.string.widget_week)),
            )
            views.setTextViewText(
                R.id.widget_week_value,
                widgetData.getString("week_value", "0"),
            )
            views.setTextViewText(
                R.id.widget_streak_label,
                widgetData.getString("streak_label", context.getString(R.string.widget_streak)),
            )
            views.setTextViewText(
                R.id.widget_streak_value,
                widgetData.getString("streak_value", "0"),
            )
            val planned = readInt(widgetData, "week_planned")
            val done = readInt(widgetData, "week_done")
            views.setViewVisibility(
                R.id.widget_week_bar,
                if (planned > 0) View.VISIBLE else View.GONE,
            )
            views.setProgressBar(
                R.id.widget_week_bar,
                if (planned > 0) planned else 1,
                done.coerceAtMost(if (planned > 0) planned else 1),
                false,
            )
            views.setOnClickPendingIntent(R.id.widget_root, openApp(context))
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    /** home_widget stores Dart ints as Long. */
    private fun readInt(data: SharedPreferences, key: String): Int =
        when (val value = data.all[key]) {
            is Long -> value.toInt()
            is Int -> value
            is String -> value.toIntOrNull() ?: 0
            else -> 0
        }
}
