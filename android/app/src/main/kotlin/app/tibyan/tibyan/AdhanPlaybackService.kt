package app.tibyan.tibyan

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

class AdhanPlaybackService : Service() {
    private var player: MediaPlayer? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val key = intent?.getStringExtra(EXTRA_PRAYER) ?: run {
            stopSelf(startId)
            return START_NOT_STICKY
        }

        if (key !in setOf("fajr", "dhuhr", "asr", "maghrib", "isha")) {
            stopSelf(startId)
            return START_NOT_STICKY
        }

        val audioKey = intent.getStringExtra(EXTRA_AUDIO_KEY) ?: "ali_mala"
        val resourceId = if (key == "fajr") {
            R.raw.adhan_ali_mala
        } else {
            when (audioKey) {
                "ali_mulla" -> R.raw.adhan_ali_mulla
                "ali_mala" -> R.raw.adhan_ali_mala
                "abdul_majid_surehi" -> R.raw.adhan_abdul_majid_surehi
                "nasser_al_qatami" -> R.raw.adhan_nasser_al_qatami
                else -> R.raw.adhan_ali_mulla
            }
        }

        createNotificationChannel()
        val notification = buildNotification()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }

        stopPlayer()

        try {
            val audioPlayer = if (resourceId == R.raw.adhan_ali_mulla) {
                MediaPlayer.create(this, resourceId)
                    ?: throw IllegalStateException("Adhan M4A resource unavailable")
            } else {
                val descriptor = resources.openRawResourceFd(resourceId)
                    ?: throw IllegalStateException("Adhan audio resource unavailable")
                MediaPlayer().apply {
                    setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build(),
                    )
                    setWakeMode(this@AdhanPlaybackService, PowerManager.PARTIAL_WAKE_LOCK)
                    setDataSource(
                        descriptor.fileDescriptor,
                        descriptor.startOffset,
                        descriptor.length,
                    )
                    descriptor.close()
                    prepare()
                }
            }
            audioPlayer.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build(),
            )
            audioPlayer.setWakeMode(this, PowerManager.PARTIAL_WAKE_LOCK)

            audioPlayer.setOnCompletionListener {
                if (player === it) {
                    stopPlayer()
                    stopForegroundCompat()
                    stopSelf()
                }
            }
            audioPlayer.setOnErrorListener { mp, _, _ ->
                if (player === mp) {
                    stopPlayer()
                    stopForegroundCompat()
                    stopSelf()
                }
                true
            }

            player = audioPlayer
            audioPlayer.start()
        } catch (_: Exception) {
            stopPlayer()
            stopForegroundCompat()
            stopSelf()
        }

        return START_NOT_STICKY
    }

    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }
    private fun buildNotification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        return builder
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle("نور التلاوة")
            .setContentText("جارٍ تشغيل الأذان")
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "تشغيل الأذان",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "إشعار أثناء تشغيل الأذان"
                setSound(null, null)
                enableVibration(false)
            }
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }

    private fun stopPlayer() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
            } catch (_: Exception) {
            }
            it.release()
        }
        player = null
    }

    override fun onDestroy() {
        stopPlayer()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        const val EXTRA_PRAYER = "prayer_key"
        const val EXTRA_AUDIO_KEY = "adhan_audio_key"
        const val NOTIFICATION_ID = 74120
        private const val CHANNEL_ID = "app.tibyan.adhan.playback"
    }
}

class AdhanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val key = intent?.getStringExtra(AdhanPlaybackService.EXTRA_PRAYER) ?: return
        val audioKey = intent.getStringExtra(AdhanPlaybackService.EXTRA_AUDIO_KEY) ?: "ali_mala"
        val serviceIntent = Intent(context, AdhanPlaybackService::class.java).apply {
            putExtra(AdhanPlaybackService.EXTRA_PRAYER, key)
            putExtra(AdhanPlaybackService.EXTRA_AUDIO_KEY, audioKey)
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
        } catch (_: Exception) {
        }
    }
}

class AdhanBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        when (intent?.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON" -> {
                AdhanAlarmScheduler.restore(context)
            }
        }
    }
}
