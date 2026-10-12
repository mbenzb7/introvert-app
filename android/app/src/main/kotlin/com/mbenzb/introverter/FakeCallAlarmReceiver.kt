package com.mbenzb.introverter

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

/**
 * ถึงเวลาโทรปลอมที่ตั้งจากวิดเจ็ต: แสดงแจ้งเตือนสายเข้าแบบเต็มจอ
 * รูปแบบเดียวกับที่ flutter_local_notifications สร้าง (id 0, payload = ชื่อผู้โทร)
 * แอปจึงเปิดหน้าสายเรียกเข้าให้เหมือนกรณีตั้งจากในแอป
 */
class FakeCallAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val EXTRA_NAME = "caller_name"
        private const val CHANNEL_ID = "fake_call_channel"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val name = intent.getStringExtra(EXTRA_NAME) ?: "ไม่ทราบชื่อ"
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CHANNEL_ID) == null) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "สายเรียกเข้าจำลอง", NotificationManager.IMPORTANCE_HIGH)
                    .apply { description = "แจ้งเตือนสำหรับฟีเจอร์โทรปลอม" }
            )
        }

        // intent แบบเดียวกับที่ flutter_local_notifications ใช้เมื่อแตะ/เด้งเต็มจอ
        val open = Intent(context, MainActivity::class.java).apply {
            action = "SELECT_NOTIFICATION"
            putExtra("notificationId", 0)
            putExtra("payload", name)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }
        val pending = PendingIntent.getActivity(
            context, 0, open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val n = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("สายเรียกเข้า")
            .setContentText(name)
            .setTicker("สายเรียกเข้า")
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setTimeoutAfter(120_000L)
            .setContentIntent(pending)
            .setFullScreenIntent(pending, true)
            .build()
        nm.notify(0, n)
    }
}
