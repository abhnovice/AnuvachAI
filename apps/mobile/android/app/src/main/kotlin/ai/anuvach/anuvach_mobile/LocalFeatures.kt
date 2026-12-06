package ai.anuvach.anuvach_mobile

import android.Manifest
import android.app.AlertDialog
import android.app.KeyguardManager
import android.accessibilityservice.AccessibilityServiceInfo
import android.view.accessibility.AccessibilityManager
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.content.pm.PackageManager
import android.content.pm.PackageInfo
import android.media.AudioDeviceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.audiofx.AcousticEchoCanceler
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.media.AudioRecord
import android.media.AudioManager
import android.media.MediaRecorder
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors
import java.util.Locale
import android.content.res.Configuration

/** Android audio I/O and local device features exposed to Flutter. */
class LocalFeatures(private val activity: FlutterActivity, private val channel: MethodChannel) {
    private val executor = Executors.newSingleThreadExecutor()
    @Volatile private var recorder: AudioRecord? = null
    private var streamMic = false
    private val audioManager = activity.getSystemService(AudioManager::class.java)
    private val handler = Handler(Looper.getMainLooper())
    private val voiceAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .build()
    private var focusRequest: AudioFocusRequest? = null
    private var previousMode: Int? = null
    private var previousSpeakerphone: Boolean? = null
    private var echoCanceler: AcousticEchoCanceler? = null
    private var trace = false
    private val playback = lazy {
        VoicePlayback(voiceAttributes,
            onPlaying = { channel.invokeMethod("voicePlayback", it) },
            onError = { channel.invokeMethod("voicePlaybackError", null) })
    }
    private val focusListener = AudioManager.OnAudioFocusChangeListener { change ->
        if (change < 0) {
            stopVoiceSession()
            channel.invokeMethod("voiceFocusLost", null)
        }
    }
    private var permissionReply: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startMic" -> startMic(result, call.argument<String>("language") ?: "en", false)
                "hasVoicePermission" -> result.success(
                    activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                )
                "startVoice" -> {
                    trace = call.argument<Boolean>("trace") == true
                    startMic(result, call.argument<String>("language") ?: "en", true)
                }
                "playVoice" -> {
                    val bytes = call.argument<ByteArray>("pcm")
                    if (bytes == null || bytes.isEmpty() || bytes.size % 2 != 0) {
                        result.error("PLAYBACK_FAILED", "Invalid audio", null)
                    } else {
                        try {
                            // Greetings and typed turns need audio focus even without a microphone.
                            acquireFocus()
                            playback.value.enqueue(bytes, trace)
                            result.success(null)
                        } catch (_: Exception) {
                            result.error("PLAYBACK_FAILED", "Audio output unavailable", null)
                        }
                    }
                }
                "releaseVoice" -> { stopVoiceSession(); result.success(null) }
                "clearVoice" -> { stopPlayback(); result.success(null) }
                "stopMic" -> { stopMic(notify = false); result.success(null) }
                "encodeLiveImage" -> executor.execute {
                    try {
                        val bytes = requireNotNull(call.argument<ByteArray>("bytes"))
                        val jpeg = encodeLiveImage(bytes)
                        activity.runOnUiThread { result.success(jpeg) }
                    } catch (_: Exception) {
                        activity.runOnUiThread { result.error("IMAGE_FAILED", "Could not read the image", null) }
                    }
                }
                "listApps" -> executor.execute {
                    try {
                        val apps = listApps()
                        activity.runOnUiThread { result.success(apps) }
                    } catch (_: Exception) {
                        activity.runOnUiThread { result.error("INVENTORY_FAILED", "App inventory unavailable", null) }
                    }
                }
                "appIcon" -> executor.execute {
                    val icon = appIcon(call.argument<String>("package"))
                    activity.runOnUiThread { result.success(icon) }
                }
                "securitySettings" -> {
                    try {
                        val keyguard = activity.getSystemService(KeyguardManager::class.java)
                        val accessibility = activity.getSystemService(AccessibilityManager::class.java)
                        val services = accessibility
                            .getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
                            .map {
                                mapOf(
                                    "label" to it.resolveInfo.loadLabel(activity.packageManager).toString(),
                                    "readsScreen" to (it.capabilities and
                                        AccessibilityServiceInfo.CAPABILITY_CAN_RETRIEVE_WINDOW_CONTENT != 0),
                                    "performsGestures" to (it.capabilities and
                                        AccessibilityServiceInfo.CAPABILITY_CAN_PERFORM_GESTURES != 0),
                                )
                            }
                            .sortedBy { it["label"] as String }
                        result.success(mapOf("screenLock" to keyguard.isDeviceSecure, "services" to services))
                    } catch (_: Exception) {
                        result.error("UNAVAILABLE", "Device settings unavailable", null)
                    }
                }
                "openAccessibility" -> {
                    try {
                        activity.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                        result.success(null)
                    } catch (_: Exception) {
                        result.error("UNAVAILABLE", "Accessibility settings unavailable", null)
                    }
                }
                "openLink" -> {
                    val uri = call.argument<String>("url")?.let(Uri::parse)
                    if (uri?.scheme != "https" || uri.host.isNullOrBlank()) {
                        result.error("INVALID", "Expected an HTTPS link", null)
                    } else {
                        try {
                            activity.startActivity(Intent(Intent.ACTION_VIEW, uri))
                            result.success(null)
                        } catch (_: Exception) {
                            result.error("UNAVAILABLE", "Could not open the link", null)
                        }
                    }
                }
                "openApp" -> {
                    val pkg = call.argument<String>("package")
                    if (pkg == null) result.error("INVALID", "Missing package", null)
                    else try {
                        activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$pkg")))
                        result.success(null)
                    } catch (error: Exception) { result.error("UNAVAILABLE", error.message, null) }
                }
                else -> result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun encodeLiveImage(bytes: ByteArray): ByteArray {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0)
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / sample > 1600) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val image = requireNotNull(BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options))
        try {
            return ByteArrayOutputStream().use { output ->
                check(image.compress(Bitmap.CompressFormat.JPEG, 88, output))
                output.toByteArray()
            }
        } finally {
            image.recycle()
        }
    }

    private fun listApps(): List<Map<String, Any?>> {
        val pm = activity.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val launchers = pm.queryIntentActivities(launcherIntent, 0)
            .mapNotNull { it.activityInfo?.packageName }.toSet()
        return pm.getInstalledApplications(0).mapNotNull { app ->
            try {
                val info = pm.getPackageInfo(app.packageName, PackageManager.GET_PERMISSIONS)
                val category = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    ApplicationInfo.getCategoryTitle(activity, app.category)?.toString()
                } else null
                val groups = mutableMapOf<String, String?>()
                mapOf(
                    "name" to app.loadLabel(pm).toString(),
                    "package" to app.packageName,
                    "version" to (info.versionName ?: ""),
                    "launcherVisible" to (app.packageName in launchers),
                    "category" to category,
                    "systemApp" to (app.flags and (ApplicationInfo.FLAG_SYSTEM or ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0),
                    "permissions" to info.requestedPermissions.orEmpty().mapIndexed { index, permission ->
                        val flags = info.requestedPermissionsFlags?.getOrNull(index)
                        val group = try {
                            val name = pm.getPermissionInfo(permission, 0).group
                            if (name != null && !groups.containsKey(name)) {
                                groups[name] = try {
                                    pm.getPermissionGroupInfo(name, 0).loadLabel(pm).toString()
                                } catch (_: PackageManager.NameNotFoundException) { null }
                            }
                            groups[name]
                        } catch (_: PackageManager.NameNotFoundException) { null }
                        mapOf(
                            "name" to permission,
                            "group" to group,
                            "granted" to flags?.let { it and PackageInfo.REQUESTED_PERMISSION_GRANTED != 0 }
                        )
                    }
                )
            } catch (_: PackageManager.NameNotFoundException) {
                null
            } catch (_: SecurityException) {
                null
            }
        }.sortedBy { (it["name"] as String).lowercase(Locale.ROOT) }
    }

    private fun appIcon(packageName: String?): ByteArray? {
        if (packageName == null) return null
        return try {
            val drawable = activity.packageManager.getApplicationIcon(packageName)
            val bitmap = Bitmap.createBitmap(64, 64, Bitmap.Config.ARGB_8888)
            drawable.setBounds(0, 0, bitmap.width, bitmap.height)
            drawable.draw(Canvas(bitmap))
            ByteArrayOutputStream().use { output ->
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, output)
                output.toByteArray()
            }
        } catch (_: Exception) { null }
    }

    private fun startMic(result: MethodChannel.Result, language: String, stream: Boolean) {
        if (recorder != null) { result.success(streamMic == stream); return }
        if (permissionReply != null) { result.error("BUSY", "Permission request already in progress", null); return }
        streamMic = stream
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            openMic(result)
        } else if (activity.shouldShowRequestPermissionRationale(Manifest.permission.RECORD_AUDIO)) {
            AlertDialog.Builder(activity)
                .setMessage(activity.createConfigurationContext(Configuration(activity.resources.configuration).apply {
                    setLocale(Locale.forLanguageTag(language))
                }).getString(R.string.microphone_rationale))
                .setNegativeButton(android.R.string.cancel) { _, _ -> result.success(false) }
                .setPositiveButton(android.R.string.ok) { _, _ -> requestMic(result) }
                .setOnCancelListener { result.success(false) }
                .show()
        } else requestMic(result)
    }
    private fun requestMic(result: MethodChannel.Result) {
        permissionReply = result
        activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), 7401)
    }
    fun onPermission(requestCode: Int, grants: IntArray) {
        if (requestCode != 7401) return
        val reply = permissionReply ?: return
        permissionReply = null
        if (grants.isNotEmpty() && grants[0] == PackageManager.PERMISSION_GRANTED) openMic(reply)
        else reply.success(false)
    }
    private fun openMic(result: MethodChannel.Result) {
        try {
            if (streamMic) acquireFocus()
            val size = AudioRecord.getMinBufferSize(16000, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
            if (size <= 0) throw IllegalStateException("Microphone format unavailable")
            @Suppress("MissingPermission")
            val audio = AudioRecord(if (streamMic) MediaRecorder.AudioSource.VOICE_COMMUNICATION else MediaRecorder.AudioSource.MIC, 16000, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, size)
            if (audio.state != AudioRecord.STATE_INITIALIZED) { audio.release(); throw IllegalStateException("Microphone unavailable") }
            if (streamMic && AcousticEchoCanceler.isAvailable()) {
                echoCanceler = runCatching {
                    AcousticEchoCanceler.create(audio.audioSessionId)?.apply { enabled = true }
                }.getOrNull()
            }
            try { audio.startRecording() } catch (error: Exception) { audio.release(); throw error }
            val traceCapture = streamMic && trace
            val started = SystemClock.elapsedRealtime()
            if (traceCapture) Log.i("VoicePreview", "capture_open_ms=$started aec_enabled=${echoCanceler?.enabled == true}")
            recorder = audio
            if (streamMic) Thread {
                val buffer = ByteArray(640)
                var first = true
                try {
                    while (recorder === audio) {
                        val count = audio.read(buffer, 0, buffer.size)
                        if (count <= 0) break
                        if (first && traceCapture) {
                            Log.i("VoicePreview", "first_pcm_ms=${SystemClock.elapsedRealtime()} capture_read_ms=${SystemClock.elapsedRealtime() - started} bytes=$count")
                        }
                        first = false
                        val packet = buffer.copyOf(count)
                        activity.runOnUiThread {
                            if (recorder === audio) channel.invokeMethod("voicePcm", packet)
                        }
                    }
                } catch (_: Exception) {
                    // The recorder can be released during a blocking read.
                }
                activity.runOnUiThread {
                    if (recorder === audio) stopMic()
                }
            }.start()
            result.success(true)
        } catch (error: Exception) {
            if (streamMic) stopVoiceSession()
            result.error("MIC_FAILED", error.message, null)
        }
    }
    @Suppress("DEPRECATION")
    private fun acquireFocus() {
        if (previousMode != null) return
        val grant = if (Build.VERSION.SDK_INT >= 26) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(voiceAttributes)
                .setOnAudioFocusChangeListener(focusListener, handler)
                .build()
            focusRequest = request
            audioManager.requestAudioFocus(request)
        } else {
            audioManager.requestAudioFocus(focusListener, AudioManager.STREAM_VOICE_CALL,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
        }
        check(grant == AudioManager.AUDIOFOCUS_REQUEST_GRANTED)
        previousMode = audioManager.mode
        audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
        if (Build.VERSION.SDK_INT >= 31) {
            val route = audioManager.communicationDevice
            if (route == null || route.type == AudioDeviceInfo.TYPE_BUILTIN_EARPIECE ||
                route.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER) {
                audioManager.availableCommunicationDevices.firstOrNull {
                    it.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER
                }?.let { audioManager.setCommunicationDevice(it) }
            }
        } else {
            val external = audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS).any {
                it.type == AudioDeviceInfo.TYPE_WIRED_HEADSET ||
                it.type == AudioDeviceInfo.TYPE_WIRED_HEADPHONES ||
                it.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO ||
                it.type == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP ||
                it.type == AudioDeviceInfo.TYPE_USB_HEADSET
            }
            if (!external) {
                previousSpeakerphone = audioManager.isSpeakerphoneOn
                audioManager.isSpeakerphoneOn = true
            }
        }
    }

    fun stopPlayback() {
        if (playback.isInitialized()) playback.value.clear()
    }

    // Only report a stop the app did not ask for. A report sent while Dart has no
    // handler is buffered and would end the next voice session as soon as it opens.
    fun stopMic(notify: Boolean = true) {
        val audio = recorder
        recorder = null
        echoCanceler?.release()
        echoCanceler = null
        if (audio != null) {
            try { audio.stop() } catch (_: IllegalStateException) {}
            audio.release()
            if (streamMic && notify) channel.invokeMethod("voiceMicStopped", null)
        }
    }
    @Suppress("DEPRECATION")
    fun stopVoiceSession() {
        stopMic(notify = false)
        stopPlayback()
        if (previousMode != null && Build.VERSION.SDK_INT >= 31) {
            audioManager.clearCommunicationDevice()
        }
        previousSpeakerphone?.let { audioManager.isSpeakerphoneOn = it }
        previousSpeakerphone = null
        previousMode?.let { audioManager.mode = it }
        if (Build.VERSION.SDK_INT >= 26) {
            focusRequest?.let { audioManager.abandonAudioFocusRequest(it) }
        } else if (previousMode != null) {
            audioManager.abandonAudioFocus(focusListener)
        }
        focusRequest = null
        previousMode = null
    }

    fun dispose() {
        stopVoiceSession()
        if (playback.isInitialized()) playback.value.dispose()
        executor.shutdownNow()
    }
}
