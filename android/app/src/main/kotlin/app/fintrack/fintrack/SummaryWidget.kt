package app.fintrack.fintrack

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import java.time.LocalDate

/** Shows only what the app hands over, and nothing until the user turns it on. */
class SummaryWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        ids.forEach { draw(context, manager, it) }

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, options: Bundle,
    ) = draw(context, manager, id)

    companion object {
        private const val PREFS = "widget"

        // Heights in dp from which each part fits below the headline.
        private const val FLOW = 100
        private const val DUE = 130
        private const val LEGEND = 175
        private const val BUTTONS = 230
        private const val WIDE = 200

        fun update(context: Context, data: Map<String, String>?) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().apply {
                clear()
                data?.forEach { (k, v) -> putString(k, v) }
            }.apply()
            val manager = AppWidgetManager.getInstance(context)
            manager.getAppWidgetIds(ComponentName(context, SummaryWidget::class.java))
                .forEach { draw(context, manager, it) }
        }

        private fun open(context: Context, action: String?) = PendingIntent.getActivity(
            context, 0,
            Intent(context, MainActivity::class.java)
                .setAction(action?.let { "${context.packageName}.$it" }),
            PendingIntent.FLAG_IMMUTABLE,
        )

        private fun draw(context: Context, manager: AppWidgetManager, id: Int) {
            val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            fun text(key: String) = p.getString(key, null).orEmpty()
            val layout = when (text("theme")) {
                "light" -> R.layout.summary_widget_light
                "dark" -> R.layout.summary_widget_dark
                else -> R.layout.summary_widget
            }
            val v = RemoteViews(context.packageName, layout)
            fun show(view: Int, on: Boolean) =
                v.setViewVisibility(view, if (on) View.VISIBLE else View.GONE)

            v.setOnClickPendingIntent(android.R.id.background, open(context, null))
            val today = LocalDate.now().toString()
            val day = text("day")
            // Last month's figures would be read as this month's.
            val message = when {
                day.isEmpty() -> R.string.widget_empty
                day.take(7) != today.take(7) -> R.string.widget_old
                else -> null
            }
            show(R.id.message, message != null)
            show(R.id.content, message == null)
            if (message != null) {
                v.setTextViewText(R.id.message, context.getString(message))
                manager.updateAppWidget(id, v)
                return
            }

            v.setTextViewText(R.id.label, text("label"))
            for ((tone, view) in listOf(
                "plain" to R.id.amount_plain, "good" to R.id.amount_good, "over" to R.id.amount_over,
            )) {
                show(view, text("tone") == tone)
                v.setTextViewText(view, text("amount"))
            }
            v.setTextViewText(R.id.sub, text("sub"))
            for ((key, view) in listOf(
                "emi" to R.id.emi, "spent" to R.id.spend, "left" to R.id.left,
                "dueTitle" to R.id.due_title, "dueAmount" to R.id.due_amount,
            )) v.setTextViewText(view, text(key))
            v.setProgressBar(R.id.flow, 1000, text("emiPart").toIntOrNull() ?: 0, false)
            v.setInt(R.id.flow, "setSecondaryProgress", text("outPart").toIntOrNull() ?: 0)
            v.setOnClickPendingIntent(R.id.quick_add, open(context, "ADD_EXPENSE"))
            v.setOnClickPendingIntent(R.id.add_expense, open(context, "ADD_EXPENSE"))
            v.setOnClickPendingIntent(R.id.add_income, open(context, "ADD_INCOME"))

            val size = manager.getAppWidgetOptions(id)
            val height = size.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, DUE)
            val wide = size.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, WIDE) >= WIDE
            val hasFlow = text("outPart").isNotEmpty()
            // "A day for 5 days" is only true on the day it was worked out.
            show(R.id.sub, text("sub").isNotEmpty() && (text("subLasts") == "1" || day == today))
            show(R.id.flow, hasFlow && height >= FLOW)
            show(R.id.due, text("dueTitle").isNotEmpty() && height >= DUE)
            show(R.id.legend, hasFlow && wide && height >= LEGEND)
            show(R.id.buttons, wide && height >= BUTTONS)
            show(R.id.quick_add, !(wide && height >= BUTTONS))
            manager.updateAppWidget(id, v)
        }
    }
}
