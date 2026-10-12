package com.mbenzb.introverter

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // เปิดเหนือ Lock Screen เฉพาะตอนถูกปลุกโดยสายเรียกเข้า (แจ้งเตือนที่มี payload เป็นชื่อผู้โทร)
    // ส่วนการเปิดแอปปกติต้องผ่านการปลดล็อกเหมือนแอปทั่วไป
    private fun applyCallMode(intent: Intent?) {
        val payload = intent?.getStringExtra("payload")
        val isCall = intent?.action == "SELECT_NOTIFICATION" &&
            payload != null && payload != "checkin_reminder"
        setCallMode(isCall)
    }

    private fun setCallMode(on: Boolean) {
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(on)
            setTurnScreenOn(on)
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        applyCallMode(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        applyCallMode(intent)
        super.onNewIntent(intent)
    }

    override fun onStop() {
        setCallMode(false)
        super.onStop()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "introverter/system")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidget" -> {
                        FakeCallWidgetProvider.refreshAll(applicationContext)
                        result.success(true)
                    }
                    // Android 14+ แอปทั่วไปต้องให้ผู้ใช้เปิดสิทธิ์ "แจ้งเตือนแบบเต็มจอ" เอง
                    "canUseFullScreenIntent" -> {
                        if (Build.VERSION.SDK_INT >= 34) {
                            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                            result.success(nm.canUseFullScreenIntent())
                        } else {
                            result.success(true)
                        }
                    }
                    "endCallMode" -> {
                        setCallMode(false)
                        result.success(true)
                    }
                    "openFullScreenIntentSettings" -> {
                        try {
                            val intent = if (Build.VERSION.SDK_INT >= 34) {
                                Intent(
                                    Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,
                                    Uri.parse("package:$packageName")
                                )
                            } else {
                                Intent(
                                    Settings.ACTION_APP_NOTIFICATION_SETTINGS
                                ).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                            }
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
