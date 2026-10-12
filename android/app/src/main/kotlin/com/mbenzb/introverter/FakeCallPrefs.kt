package com.mbenzb.introverter

import android.content.Context

/** อ่านค่าโทรปลอมที่ Flutter เก็บไว้ (shared_preferences ใช้คีย์ขึ้นต้น "flutter.") */
object FakeCallPrefs {
    data class Config(val name: String, val whenText: String, val delayMillis: Long)

    fun read(context: Context): Config {
        val p = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val name = (p.getString("flutter.fake_call_caller_name", null) ?: "แม่").trim()
            .ifEmpty { "ไม่ทราบชื่อ" }
        val mode = p.getString("flutter.fake_call_time_mode", null) ?: "ทันที"
        if (mode == "ทันที") return Config(name, "ทันที", 5_000L)
        val amountText = (p.getString("flutter.fake_call_custom_amount", null) ?: "15").trim()
        val unit = p.getString("flutter.fake_call_custom_unit", null) ?: "วินาที"
        val amount = (amountText.toLongOrNull() ?: 1L).coerceAtLeast(1L)
        val millis = if (unit == "นาที") amount * 60_000L else amount * 1_000L
        return Config(name, "$amountText $unit", millis)
    }
}
