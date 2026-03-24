package com.example.exam_test_app2

import android.os.Bundle
import android.os.Build
import android.app.ActivityManager
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.app/lock"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startLockTask" -> {
                    startLockTask()
                    result.success(null)
                }
                "stopLockTask" -> {
                    stopLockTask()
                    result.success(null)
                }
                "closeApp" -> {
                    finishAffinity()
                    System.exit(0)
                    result.success(null)
                }
                "isTargetLocked" -> {
                    val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val isLocked = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        // LOCK_TASK_MODE_NONE = 0
                        // LOCK_TASK_MODE_PINNED = 1
                        // LOCK_TASK_MODE_LOCKED = 2
                        activityManager.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
                    } else {
                        @Suppress("DEPRECATION")
                        activityManager.isInLockTaskMode
                    }
                    result.success(isLocked)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
