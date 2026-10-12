package com.mbenzb.introverter

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import android.widget.Toast

/**
 * วิดเจ็ตหน้าจอหลัก: แตะครั้งเดียวเพื่อตั้งสายโทรปลอมตามค่าที่ตั้งไว้ในแอป
 * ทำงานฝั่ง native ทั้งหมด (ไม่เปิดแอป) และแสดงชื่อผู้โทร + เวลาที่ตั้งไว้
 */
class FakeCallWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        update(context, appWidgetManager, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_TRIGGER) {
            val cfg = FakeCallPrefs.read(context)
            scheduleCall(context, cfg)
            Toast.makeText(
                context,
                "ตั้งสายโทรปลอมแล้ว (${cfg.name} • ${cfg.whenText})",
                Toast.LENGTH_SHORT,
            ).show()
        }
    }

    companion object {
        const val ACTION_TRIGGER = "com.mbenzb.introverter.FAKE_CALL_WIDGET_TRIGGER"

        /** อัปเดตทุกวิดเจ็ตที่วางอยู่ (เรียกเมื่อผู้ใช้แก้ค่าโทรปลอมในแอป) */
        fun refreshAll(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, FakeCallWidgetProvider::class.java))
            if (ids.isNotEmpty()) update(context, mgr, ids)
        }

        private fun scheduleCall(context: Context, cfg: FakeCallPrefs.Config) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val fire = Intent(context, FakeCallAlarmReceiver::class.java)
                .putExtra(FakeCallAlarmReceiver.EXTRA_NAME, cfg.name)
            val firePending = PendingIntent.getBroadcast(
                context, 1, fire,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val showPending = PendingIntent.getActivity(
                context, 2, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            // setAlarmClock ไม่ต้องขอสิทธิ์นาฬิกาปลุกเที่ยงตรงเพิ่ม และทำงานได้แม้เครื่องหลับ
            am.setAlarmClock(
                AlarmManager.AlarmClockInfo(System.currentTimeMillis() + cfg.delayMillis, showPending),
                firePending,
            )
        }

        private fun update(context: Context, mgr: AppWidgetManager, ids: IntArray) {
            val click = PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, FakeCallWidgetProvider::class.java).setAction(ACTION_TRIGGER),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val cfg = FakeCallPrefs.read(context)
            for (id in ids) {
                val views = RemoteViews(context.packageName, R.layout.fake_call_widget)
                views.setOnClickPendingIntent(R.id.widget_root, click)
                views.setTextViewText(R.id.widget_detail, "${cfg.name} • ${cfg.whenText}")
                mgr.updateAppWidget(id, views)
            }
        }
    }
}
