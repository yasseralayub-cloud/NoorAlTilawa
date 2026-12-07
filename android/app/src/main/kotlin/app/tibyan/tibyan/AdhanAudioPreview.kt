package app.tibyan.tibyan

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

class AdhanAudioPreview(
    context: Context,
    messenger: BinaryMessenger,
) {
    private val appContext = context.applicationContext
    private var player: MediaPlayer? = null

    init {
        MethodChannel(messenger, "app.tibyan/adhan_audio")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playBundled" -> {
                        val name = call.argument<String>("name")
                        val resource = when (name) {
                            "ali_mala" -> R.raw.adhan_ali_mala
                            "ali_mulla" -> R.raw.adhan_ali_mulla
                            "abdul_majid_surehi" -> R.raw.adhan_abdul_majid_surehi
                            "nasser_al_qatami" -> R.raw.adhan_nasser_al_qatami
                            else -> 0
                        }

                        if (resource == 0) {
                            result.error("INVALID_AUDIO", "Unknown bundled adhan audio", null)
                        } else {
                            play {
                                MediaPlayer.create(appContext, resource)
                            }.also { result.success(it) }
                        }
                    }

                    "playFile" -> {
                        val path = call.argument<String>("path")
                        val file = path?.let(::File)

                        if (file == null || !file.isFile) {
                            result.error("FILE_NOT_FOUND", "Adhan audio file not found", null)
                        } else {
                            play {
                                MediaPlayer().apply {
                                    setDataSource(file.absolutePath)
                                    prepare()
                                }
                            }.also { result.success(it) }
                        }
                    }

                    "stop" -> {
                        stop()
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun play(create: () -> MediaPlayer?): Boolean {
        stop()
        return try {
            val next = create() ?: return false
            next.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            player = next
            next.setOnCompletionListener {
                it.release()
                if (player === it) player = null
            }
            next.setOnErrorListener { mediaPlayer, _, _ ->
                mediaPlayer.release()
                if (player === mediaPlayer) player = null
                true
            }
            next.start()
            true
        } catch (_: Exception) {
            stop()
            false
        }
    }

    private fun stop() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
            } catch (_: Exception) {
            }
            it.release()
        }
        player = null
    }

    fun dispose() {
        stop()
    }
}
