package com.example.dozzax

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.dozzax.app/usage_tracker"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkUsagePermission" -> {
                    result.success(hasUsageStatsPermission())
                }
                "requestUsagePermission" -> {
                    requestUsageStatsPermission()
                    result.success(true)
                }
                "isAppInstalled" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        result.success(isPackageInstalled(packageName))
                    } else {
                        result.error("INVALID_ARGUMENT", "Package name is null", null)
                    }
                }
                "getAppUsageDuration" -> {
                    val packageName = call.argument<String>("packageName")
                    val startTime = call.argument<Long>("startTime") ?: 0L
                    val endTime = call.argument<Long>("endTime") ?: System.currentTimeMillis()

                    if (packageName != null) {
                        val durationSeconds = getForegroundTimeSeconds(packageName, startTime, endTime)
                        result.success(durationSeconds)
                    } else {
                        result.error("INVALID_ARGUMENT", "Package name is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager ?: return false
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun requestUsageStatsPermission() {
        try {
            val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            startActivity(intent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun isPackageInstalled(targetPackage: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(targetPackage, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(targetPackage, 0)
            }
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        } catch (e: Exception) {
            false
        }
    }

    private fun getForegroundTimeSeconds(targetPackage: String, startTime: Long, endTime: Long): Long {
        if (!hasUsageStatsPermission()) {
            return -1L // Permission not granted
        }

        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager ?: return 0L

        var totalForegroundMillis = 0L

        try {
            // First attempt: check detailed usage events for high precision during the session
            val events = usageStatsManager.queryEvents(startTime, endTime)
            val event = UsageEvents.Event()

            var startTimestamp = 0L

            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                if (event.packageName == targetPackage) {
                    val eventType = event.eventType
                    if (eventType == UsageEvents.Event.ACTIVITY_RESUMED ||
                        eventType == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                        startTimestamp = event.timeStamp
                    } else if (eventType == UsageEvents.Event.ACTIVITY_PAUSED ||
                               eventType == UsageEvents.Event.MOVE_TO_BACKGROUND) {
                        if (startTimestamp > 0L) {
                            totalForegroundMillis += (event.timeStamp - startTimestamp)
                            startTimestamp = 0L
                        }
                    }
                }
            }

            if (startTimestamp > 0L) {
                totalForegroundMillis += (endTime - startTimestamp)
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }

        // Fallback: If event-based tracking yielded zero, check aggregated UsageStats
        if (totalForegroundMillis <= 0L) {
            try {
                val stats = usageStatsManager.queryUsageStats(
                    UsageStatsManager.INTERVAL_BEST,
                    startTime,
                    endTime
                )
                if (stats != null) {
                    for (usageStat in stats) {
                        if (usageStat.packageName == targetPackage) {
                            totalForegroundMillis = usageStat.totalTimeInForeground
                            break
                        }
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }

        return (totalForegroundMillis / 1000L).coerceAtLeast(0L)
    }
}
