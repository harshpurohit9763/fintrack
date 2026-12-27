package app.fintrack.fintrack

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/** Shows only what the app hands over, and nothing until the user turns it on. */
class SummaryWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        manager.updateAppWidget(ids, views(context))
    }

    companion object {
        private const val PREFS = "widget"

        fun update(context: Context, data: Map<String, String>?) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().apply {
                clear()
                data?.forEach { (k, v) -> putString(k, v) }
            }.apply()
            AppWidgetManager.getInstance(context)
                .updateAppWidget(ComponentName(context, SummaryWidget::class.java), views(context))
        }

        private fun views(context: Context) =
            RemoteViews(context.packageName, R.layout.summary_widget).apply {
                val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                setTextViewText(
                    R.id.due_label,
                    p.getString("dueLabel", null) ?: context.getString(R.string.widget_empty)
                )
                setTextViewText(R.id.due_amount, p.getString("dueAmount", ""))
                setTextViewText(R.id.spent_label, p.getString("spentLabel", ""))
                setTextViewText(R.id.spent_amount, p.getString("spentAmount", ""))
                setOnClickPendingIntent(
                    R.id.root,
                    PendingIntent.getActivity(
                        context, 0, Intent(context, MainActivity::class.java),
                        PendingIntent.FLAG_IMMUTABLE
                    )
                )
            }
    }
}
