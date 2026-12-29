package com.agriai.app.frontend

import android.Manifest
import android.content.Context
import android.provider.MediaStore
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.location.Geocoder
import android.os.Bundle
import android.os.Build
import android.os.Looper
import android.provider.Settings
import android.net.Uri
import android.speech.tts.TextToSpeech
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import android.os.Handler

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val channelName = "com.agriai/tts"
    private val locationChannelName = "com.agriai/location"
    private val mediaChannelName = "com.agriai/media"
    private val locationPermissionRequestCode = 9021
    private var tts: TextToSpeech? = null
    private var isTtsReady = false
    private var pendingLocationPermissionResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        tts = TextToSpeech(this, this)
    }

    override fun onInit(status: Int) {
        isTtsReady = (status == TextToSpeech.SUCCESS)
        if (isTtsReady) {
            tts?.language = Locale("en", "IN")
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text") ?: ""
                        val localeTag = call.argument<String>("locale") ?: "en-IN"
                        if (isTtsReady && text.isNotEmpty()) {
                            val locale = Locale.forLanguageTag(localeTag)
                            val avail = tts?.isLanguageAvailable(locale) ?: TextToSpeech.LANG_NOT_SUPPORTED
                            if (avail >= TextToSpeech.LANG_AVAILABLE) {
                                tts?.language = locale
                            } else {
                                tts?.language = Locale("en", "IN")
                            }
                            tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "agriai_tts")
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "stop" -> {
                        tts?.stop()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, mediaChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveImageToGallery" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName")
                        val mimeType = call.argument<String>("mimeType") ?: "image/jpeg"
                        if (bytes == null || bytes.isEmpty() || fileName.isNullOrBlank()) {
                            result.error("invalid_image", "Image data is missing.", null)
                            return@setMethodCallHandler
                        }
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                            result.error("unsupported_android", "Saving to the gallery requires Android 10 or newer.", null)
                            return@setMethodCallHandler
                        }
                        val values = ContentValues().apply {
                            put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
                            put(MediaStore.Images.Media.MIME_TYPE, mimeType)
                            put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/AgriAI")
                            put(MediaStore.Images.Media.IS_PENDING, 1)
                        }
                        val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                        if (uri == null) {
                            result.error("gallery_insert_failed", "Could not create a gallery image.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val output = contentResolver.openOutputStream(uri)
                                ?: throw IllegalStateException("Could not open gallery image.")
                            output.use { it.write(bytes) }
                            contentResolver.update(uri, ContentValues().apply {
                                put(MediaStore.Images.Media.IS_PENDING, 0)
                            }, null, null)
                            result.success(uri.toString())
                        } catch (error: Exception) {
                            contentResolver.delete(uri, null, null)
                            result.error("gallery_write_failed", error.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, locationChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "permissionStatus" -> result.success(locationPermissionStatus())
                    "requestPermission" -> requestLocationPermission(result)
                    "isLocationEnabled" -> result.success(isLocationEnabled())
                    "areNotificationsEnabled" -> result.success(
                        NotificationManagerCompat.from(this).areNotificationsEnabled()
                    )
                    "openLocationSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS))
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "openAppSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null)))
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "openNotificationSettings" -> {
                        try {
                            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                            } else {
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                    Uri.fromParts("package", packageName, null))
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "currentPosition" -> getCurrentPosition(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun locationPermissionStatus(): String {
        val fine = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (fine || coarse) return "granted"
        val requestedBefore = getSharedPreferences("agriai_location", Context.MODE_PRIVATE)
            .getBoolean("permission_requested", false)
        val canAskAgain = ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.ACCESS_FINE_LOCATION) ||
            ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.ACCESS_COARSE_LOCATION)
        return if (requestedBefore && !canAskAgain) "denied_permanently" else "denied"
    }

    private fun requestLocationPermission(result: MethodChannel.Result) {
        if (pendingLocationPermissionResult != null) {
            result.error("permission_in_progress", "A location permission request is already active.", null)
            return
        }
        if (locationPermissionStatus() == "granted") {
            result.success("granted")
            return
        }
        getSharedPreferences("agriai_location", Context.MODE_PRIVATE).edit()
            .putBoolean("permission_requested", true).apply()
        pendingLocationPermissionResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
            locationPermissionRequestCode,
        )
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == locationPermissionRequestCode) {
            pendingLocationPermissionResult?.success(locationPermissionStatus())
            pendingLocationPermissionResult = null
        }
    }

    private fun isLocationEnabled(): Boolean {
        val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) manager.isLocationEnabled
        else manager.isProviderEnabled(LocationManager.GPS_PROVIDER) || manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
    }

    @Suppress("MissingPermission")
    private fun getCurrentPosition(result: MethodChannel.Result) {
        if (locationPermissionStatus() != "granted") {
            result.error("location_permission_denied", "Location permission is required.", null)
            return
        }
        if (!isLocationEnabled()) {
            result.error("location_services_disabled", "Turn on device location to continue.", null)
            return
        }
        val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val providers = listOf(LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER)
            .filter { provider ->
                try { manager.isProviderEnabled(provider) } catch (_: Exception) { false }
            }
        if (providers.isEmpty()) {
            result.error("location_services_disabled", "Turn on device location to continue.", null)
            return
        }

        fun latestKnownLocation(): Location? = providers.mapNotNull { provider ->
            try { manager.getLastKnownLocation(provider) } catch (_: SecurityException) { null }
        }.maxByOrNull { it.time }

        val recentLocation = latestKnownLocation()?.takeIf {
            System.currentTimeMillis() - it.time < 2 * 60 * 1000
        }
        if (recentLocation != null) {
            resolveLocationLabel(recentLocation, result)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val completed = java.util.concurrent.atomic.AtomicBoolean(false)
            val handler = Handler(Looper.getMainLooper())
            val finish: (Location?) -> Unit = { location ->
                if (completed.compareAndSet(false, true)) {
                    handler.removeCallbacksAndMessages(null)
                    val fallback = location ?: latestKnownLocation()?.takeIf {
                        System.currentTimeMillis() - it.time < 10 * 60 * 1000
                    }
                    if (fallback == null) result.error("location_unavailable", "Could not determine the current location. Check Location and Wi-Fi, then try again.", null)
                    else resolveLocationLabel(fallback, result)
                }
            }
            handler.postDelayed({ finish(null) }, 15_000)
            providers.forEach { provider ->
                try {
                    manager.getCurrentLocation(provider, null, mainExecutor) { location ->
                        if (location != null) finish(location)
                    }
                } catch (_: SecurityException) { }
            }
        } else {
            val listener = object : LocationListener {
                override fun onLocationChanged(location: Location) {
                    manager.removeUpdates(this)
                    resolveLocationLabel(location, result)
                }
                @Deprecated("Deprecated in Android")
                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
                override fun onProviderEnabled(provider: String) {}
                override fun onProviderDisabled(provider: String) {}
            }
            providers.forEach { provider ->
                try { manager.requestSingleUpdate(provider, listener, Looper.getMainLooper()) }
                catch (_: SecurityException) { }
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun resolveLocationLabel(location: Location, result: MethodChannel.Result) {
        Thread {
            val city = try {
                if (Geocoder.isPresent()) {
                    Geocoder(this, Locale.getDefault())
                        .getFromLocation(location.latitude, location.longitude, 1)
                        ?.firstOrNull()
                        ?.let { address ->
                            address.locality?.takeIf { it.isNotBlank() }
                                ?: address.subAdminArea?.takeIf { it.isNotBlank() }
                                ?: address.adminArea?.takeIf { it.isNotBlank() }
                        }
                } else null
            } catch (_: Exception) { null }
            runOnUiThread {
                result.success(mapOf(
                    "latitude" to location.latitude,
                    "longitude" to location.longitude,
                    "city" to city,
                ))
            }
        }.start()
    }

    override fun onDestroy() {
        pendingLocationPermissionResult = null
        tts?.stop()
        tts?.shutdown()
        super.onDestroy()
    }
}
