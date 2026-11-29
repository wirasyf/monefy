package com.wirawrr.monefy

import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent

class TransactionWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_layout)

            // Balance text from SharedPreferences
            val balance = widgetData.getString("total_balance", "Rp 0") ?: "Rp 0"
            views.setTextViewText(R.id.tv_balance, balance)

            // Intent to open App on tapping widget body / balance
            val homePendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("monefy://home")
            )
            views.setOnClickPendingIntent(R.id.widget_container, homePendingIntent)

            // Intent for Income (+)
            val incomePendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("monefy://add?type=Income")
            )
            views.setOnClickPendingIntent(R.id.btn_income, incomePendingIntent)

            // Intent for Expense (-)
            val expensePendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("monefy://add?type=Expense")
            )
            views.setOnClickPendingIntent(R.id.btn_expense, expensePendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
