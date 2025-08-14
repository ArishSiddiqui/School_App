package com.app.canImage.can_image

import android.content.Context
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "app_checks"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isDeveloperMode" -> {
                    val devMode = Settings.Secure.getInt(
                        applicationContext.contentResolver,
                        Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0
                    ) != 0
                    result.success(devMode)
                }

                "isMockLocationOn" -> {
                    result.success(isMockLocationEnabled())
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun isMockLocationEnabled(): Boolean {
        var isMock = false
        try {
            val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val providers = locationManager.getProviders(true)

            for (provider in providers) {
                val location = locationManager.getLastKnownLocation(provider)
                if (location != null && isLocationFromMockProvider(location)) {
                    isMock = true
                    break
                }
            }
        } catch (e: SecurityException) {
            // Location permission not granted
        }
        return isMock
    }

    private fun isLocationFromMockProvider(location: Location): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            location.isMock
        } else {
            location.isFromMockProvider
        }
    }
}

