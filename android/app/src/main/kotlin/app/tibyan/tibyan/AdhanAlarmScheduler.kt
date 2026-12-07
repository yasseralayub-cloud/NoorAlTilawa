package app.tibyan.tibyan

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

data class AdhanAlarm(
    val id: Int,
    val atMillis: Long,
    val prayerKey: String,
    val audioKey: String = "ali_mala",
)

object AdhanAlarmScheduler {
    private const val PREFS = "tibyan_adhan_alarms"
    private const val PREF_ALARMS = "scheduled_alarms"
    private const val ID_BASE = 72000
    private const val ID_LIMIT = 72100

    fun replace(context: Context, alarms: List<AdhanAlarm>) {
        val appContext = context.applicationContext
        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        cancelStored(appContext, alarmManager)

        val valid = alarms.filter {
            it.id in ID_BASE until ID_LIMIT &&
                it.atMillis > System.currentTimeMillis() &&
                it.prayerKey in setOf("fajr", "dhuhr", "asr", "maghrib", "isha")
        }

        val saved = valid.map {
            "${it.id}|${it.atMillis}|${it.prayerKey}|${it.audioKey}"
        }.toSet()

        appContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putStringSet(PREF_ALARMS, saved)
            .commit()

        valid.forEach { scheduleOne(appContext, alarmManager, it) }
    }

    fun restore(context: Context) {
        val appContext = context.applicationContext
        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val saved = appContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getStringSet(PREF_ALARMS, emptySet())
            ?.toList()
            ?: emptyList()

        saved.forEach { entry ->
            val parts = entry.split("|")
            if (parts.size !in 3..4) return@forEach

            val id = parts[0].toIntOrNull() ?: return@forEach
            val at = parts[1].toLongOrNull() ?: return@forEach
            val key = parts[2]
            val audioKey = parts.getOrNull(3) ?: "ali_mala"

            if (id !in ID_BASE until ID_LIMIT ||
                key !in setOf("fajr", "dhuhr", "asr", "maghrib", "isha")
            ) return@forEach

            if (at <= System.currentTimeMillis()) {
                cancelOne(appContext, alarmManager, id)
            } else {
                scheduleOne(appContext, alarmManager, AdhanAlarm(id, at, key, audioKey))
            }
        }

        val remaining = saved.filter { entry ->
            val parts = entry.split("|")
            parts.size in 3..4 && (parts[1].toLongOrNull() ?: 0L) > System.currentTimeMillis()
        }.toSet()

        appContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putStringSet(PREF_ALARMS, remaining)
            .apply()
    }

    private fun cancelStored(context: Context, manager: AlarmManager) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val saved = prefs.getStringSet(PREF_ALARMS, emptySet())?.toList() ?: emptyList()

        saved.forEach { entry ->
            val id = entry.substringBefore("|").toIntOrNull()
            if (id != null && id in ID_BASE until ID_LIMIT) {
                cancelOne(context, manager, id)
            }
        }

        for (id in ID_BASE until ID_LIMIT) {
            cancelOne(context, manager, id)
        }

        prefs.edit().remove(PREF_ALARMS).commit()
    }

    private fun scheduleOne(
        context: Context,
        manager: AlarmManager,
        alarm: AdhanAlarm,
    ) {
        if (alarm.atMillis <= System.currentTimeMillis()) return

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            !manager.canScheduleExactAlarms()
        ) return

        try {
            manager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                alarm.atMillis,
                pendingIntent(context, alarm.id, alarm.prayerKey, alarm.audioKey),
            )
        } catch (_: SecurityException) {
        }
    }

    private fun cancelOne(context: Context, manager: AlarmManager, id: Int) {
        val intent = Intent(context, AdhanAlarmReceiver::class.java)
        val pending = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pending != null) {
            manager.cancel(pending)
            pending.cancel()
        }
    }

    private fun pendingIntent(
        context: Context,
        id: Int,
        prayerKey: String,
        audioKey: String,
    ): PendingIntent {
        val intent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            putExtra(AdhanPlaybackService.EXTRA_PRAYER, prayerKey)
            putExtra(AdhanPlaybackService.EXTRA_AUDIO_KEY, audioKey)
        }
        return PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
