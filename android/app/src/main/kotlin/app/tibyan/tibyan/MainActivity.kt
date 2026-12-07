package app.tibyan.tibyan

import android.Manifest
import android.content.BroadcastReceiver
import android.content.ContentValues
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.view.KeyEvent
import androidx.core.content.ContextCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

// AudioServiceActivity keeps one Flutter engine for the app and the
// background recitation service.
class MainActivity : AudioServiceActivity() {
    private var pendingSave: Pair<List<String>, MethodChannel.Result>? = null
    private var pendingVideoSave: Pair<String, MethodChannel.Result>? = null
    private var tasbih: TasbihNative? = null
    private var adhanAudioPreview: AdhanAudioPreview? = null
    private var adhanScheduleChannel: MethodChannel? = null
    private var timeChangeReceiverRegistered = false
    private val timeChangeReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: android.content.Context?, intent: Intent?) {
            adhanScheduleChannel?.invokeMethod("timeChanged", intent?.action)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        adhanAudioPreview = AdhanAudioPreview(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        adhanScheduleChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/adhan_schedule")
        adhanScheduleChannel?.setMethodCallHandler { call, result ->
                if (call.method != "replace") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val entries = call.argument<List<Map<String, Any>>>("alarms") ?: emptyList()
                    val alarms = entries.mapNotNull { entry ->
                        val id = (entry["id"] as? Number)?.toInt() ?: return@mapNotNull null
                        val atMillis = (entry["atMillis"] as? Number)?.toLong() ?: return@mapNotNull null
                        val prayerKey = entry["prayerKey"] as? String ?: return@mapNotNull null
                        val audioKey = entry["audioKey"] as? String ?: "ali_mala"
                        AdhanAlarm(id, atMillis, prayerKey, audioKey)
                    }
                    AdhanAlarmScheduler.replace(applicationContext, alarms)
                    result.success(true)
                } catch (error: Exception) {
                    result.error("ADHAN_SCHEDULE_FAILED", error.message, null)
                }
            }
        tasbih = TasbihNative(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        // «الساعة»: today's portion and the dhikr to the Wear OS app; its
        // counts are announced to the misbaha while the app runs.
        WatchBridge(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        WatchBridge.onPending = { tasbih?.channel?.invokeMethod("pendingAdded", null) }
        // «مشاركة كمقطع فيديو»: the reel's encoder.
        VideoEncoder(flutterEngine.dartExecutor.binaryMessenger)
        // «Save to Photos» for shared verse pictures: Pictures/Tibyan,
        // through MediaStore (no permission from Android 10 on).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/photos")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveImages" -> {
                        val paths = call.argument<List<String>>("paths") ?: emptyList()
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingSave = paths to result
                            requestPermissions(
                                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                                SAVE_REQUEST,
                            )
                            return@setMethodCallHandler
                        }
                        saveAll(paths, result)
                    }
                    "saveVideo" -> {
                        val videoPath = call.argument<String>("path")
                        if (videoPath.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingVideoSave = videoPath to result
                            requestPermissions(
                                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                                SAVE_VIDEO_REQUEST,
                            )
                            return@setMethodCallHandler
                        }
                        saveVideo(videoPath, result)
                    }
                    else -> result.notImplemented()
                }
            }
        // The tasmee's «open device settings» when the microphone is off.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/settings")
            .setMethodCallHandler { call, result ->
                // «إعدادات إمكانية الوصول في الجهاز» from the settings screen.
                val intent = when (call.method) {
                    "openAppSettings" -> Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    )
                    "openAccessibilitySettings" ->
                        Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                try {
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
    }

    override fun onResume() {
        super.onResume()
        if (!timeChangeReceiverRegistered) {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_TIME_CHANGED)
                addAction(Intent.ACTION_TIMEZONE_CHANGED)
            }
            ContextCompat.registerReceiver(
                this,
                timeChangeReceiver,
                filter,
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            timeChangeReceiverRegistered = true
        }
    }

    override fun onPause() {
        if (timeChangeReceiverRegistered) {
            unregisterReceiver(timeChangeReceiver)
            timeChangeReceiverRegistered = false
        }
        super.onPause()
    }

    // «المسبحة»: while it asks, the volume buttons count and the volume
    // stays as it is.
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val t = tasbih
        if (t != null && t.volumeKeys &&
            (event.keyCode == KeyEvent.KEYCODE_VOLUME_UP ||
                event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) t.volumeKey()
            return true
        }
        return super.dispatchKeyEvent(event)
    }

    override fun onDestroy() {
        WatchBridge.onPending = null
        tasbih?.dispose()
        tasbih = null
        adhanAudioPreview?.dispose()
        adhanAudioPreview = null
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SAVE_REQUEST) {
            val (paths, result) = pendingSave ?: return
            pendingSave = null
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
                saveAll(paths, result)
            } else {
                result.success(false)
            }
            return
        }
        if (requestCode == SAVE_VIDEO_REQUEST) {
            val (path, result) = pendingVideoSave ?: return
            pendingVideoSave = null
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
                saveVideo(path, result)
            } else {
                result.success(false)
            }
        }
    }

    private fun saveAll(paths: List<String>, result: MethodChannel.Result) {
        Thread {
            val ok = try {
                paths.all { saveImage(File(it)) }
            } catch (e: Exception) {
                false
            }
            runOnUiThread { result.success(ok) }
        }.start()
    }

    private fun saveVideo(path: String, result: MethodChannel.Result) {
        Thread {
            val ok = try {
                val file = File(path)
                if (!file.isFile || file.length() <= 0L) {
                    false
                } else if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                    @Suppress("DEPRECATION")
                    val dir = File(
                        Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES),
                        "نور التلاوة",
                    )
                    if (!dir.exists() && !dir.mkdirs()) {
                        false
                    } else {
                        val out = File(dir, file.name)
                        file.copyTo(out, overwrite = true)
                        MediaScannerConnection.scanFile(
                            this,
                            arrayOf(out.path),
                            arrayOf("video/mp4"),
                            null,
                        )
                        true
                    }
                } else {
                    val values = ContentValues().apply {
                        put(MediaStore.Video.Media.DISPLAY_NAME, file.name)
                        put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
                        put(
                            MediaStore.Video.Media.RELATIVE_PATH,
                            Environment.DIRECTORY_MOVIES + "/نور التلاوة",
                        )
                        put(MediaStore.Video.Media.IS_PENDING, 1)
                    }
                    val uri = contentResolver.insert(
                        MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
                        values,
                    )
                    if (uri == null) {
                        false
                    } else {
                        try {
                            val output = contentResolver.openOutputStream(uri, "w")
                                ?: throw IllegalStateException("Cannot open video output")
                            output.use { stream ->
                                file.inputStream().use { input -> input.copyTo(stream) }
                            }
                            val published = ContentValues().apply {
                                put(MediaStore.Video.Media.IS_PENDING, 0)
                            }
                            if (contentResolver.update(uri, published, null, null) > 0) {
                                true
                            } else {
                                contentResolver.delete(uri, null, null)
                                false
                            }
                        } catch (error: Exception) {
                            contentResolver.delete(uri, null, null)
                            false
                        }
                    }
                }
            } catch (error: Exception) {
                false
            }
            runOnUiThread { result.success(ok) }
        }.start()
    }
    private fun saveImage(file: File): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            @Suppress("DEPRECATION")
            val dir = File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
                "نور التلاوة",
            )
            if (!dir.exists() && !dir.mkdirs()) return false
            val out = File(dir, file.name)
            file.copyTo(out, overwrite = true)
            MediaScannerConnection.scanFile(this, arrayOf(out.path), arrayOf("image/png"), null)
            return true
        }
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, file.name)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/نور التلاوة")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            values,
        ) ?: return false
        contentResolver.openOutputStream(uri)?.use { out ->
            file.inputStream().use { it.copyTo(out) }
        } ?: return false
        values.clear()
        values.put(MediaStore.Images.Media.IS_PENDING, 0)
        contentResolver.update(uri, values, null, null)
        return true
    }

    private companion object {
        const val SAVE_REQUEST = 7301
        const val SAVE_VIDEO_REQUEST = 7302
    }
}


