package com.alqari.al_qari_mobile

import android.app.ActivityManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        closeOtherAppTasks()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        closeOtherAppTasks()
    }

    private fun closeOtherAppTasks() {
        val activityManager = getSystemService(ActivityManager::class.java) ?: return
        val currentTaskId = taskId
        if (currentTaskId == -1) return

        for (appTask in activityManager.appTasks) {
            val otherTaskId = try {
                val info = appTask.taskInfo
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    info.taskId
                } else {
                    @Suppress("DEPRECATION")
                    info.id
                }
            } catch (_: IllegalArgumentException) {
                continue
            }

            if (otherTaskId != -1 && otherTaskId != currentTaskId) {
                appTask.finishAndRemoveTask()
            }
        }
    }
}
