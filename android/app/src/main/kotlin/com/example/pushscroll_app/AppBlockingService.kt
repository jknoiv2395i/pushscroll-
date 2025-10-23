package com.example.pushscroll_app

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.app.AlertDialog
import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.content.ContextCompat
import kotlinx.coroutines.*

class AppBlockingService : AccessibilityService() {
    
    private var isBlockingActive = false
    private var blockedApps = mutableSetOf<String>()
    private var windowManager: WindowManager? = null
    private var blockingOverlay: LinearLayout? = null
    private val serviceScope = CoroutineScope(Dispatchers.Main + SupervisorJob())
    
    companion object {
        const val ACTION_START_BLOCKING = "com.example.pushscroll_app.START_BLOCKING"
        const val ACTION_STOP_BLOCKING = "com.example.pushscroll_app.STOP_BLOCKING"
        const val ACTION_ADD_BLOCKED_APP = "com.example.pushscroll_app.ADD_BLOCKED_APP"
        const val ACTION_REMOVE_BLOCKED_APP = "com.example.pushscroll_app.REMOVE_BLOCKED_APP"
        
        const val EXTRA_APP_PACKAGE = "app_package"
        const val EXTRA_BLOCKED_APPS = "blocked_apps"
    }
    
    override fun onServiceConnected() {
        super.onServiceConnected()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
    }
    
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (!isBlockingActive) return
        
        event?.let { accessibilityEvent ->
            when (accessibilityEvent.eventType) {
                AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                    val packageName = accessibilityEvent.packageName?.toString()
                    if (packageName != null && blockedApps.contains(packageName)) {
                        showBlockingOverlay(packageName)
                    }
                }
            }
        }
    }
    
    override fun onInterrupt() {
        // Service interrupted
    }
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START_BLOCKING -> {
                val apps = intent.getStringArrayExtra(EXTRA_BLOCKED_APPS)
                apps?.let { startBlocking(it.toSet()) }
            }
            ACTION_STOP_BLOCKING -> {
                stopBlocking()
            }
            ACTION_ADD_BLOCKED_APP -> {
                val packageName = intent.getStringExtra(EXTRA_APP_PACKAGE)
                packageName?.let { addBlockedApp(it) }
            }
            ACTION_REMOVE_BLOCKED_APP -> {
                val packageName = intent.getStringExtra(EXTRA_APP_PACKAGE)
                packageName?.let { removeBlockedApp(it) }
            }
        }
        return START_STICKY
    }
    
    private fun startBlocking(apps: Set<String>) {
        isBlockingActive = true
        blockedApps.clear()
        blockedApps.addAll(apps)
    }
    
    private fun stopBlocking() {
        isBlockingActive = false
        blockedApps.clear()
        hideBlockingOverlay()
    }
    
    private fun addBlockedApp(packageName: String) {
        blockedApps.add(packageName)
    }
    
    private fun removeBlockedApp(packageName: String) {
        blockedApps.remove(packageName)
    }
    
    private fun showBlockingOverlay(packageName: String) {
        hideBlockingOverlay() // Remove any existing overlay
        
        val layoutParams = WindowManager.LayoutParams().apply {
            type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            }
            flags = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                    WindowManager.LayoutParams.FLAG_WATCH_OUTSIDE_TOUCH
            format = PixelFormat.TRANSLUCENT
            width = WindowManager.LayoutParams.MATCH_PARENT
            height = WindowManager.LayoutParams.MATCH_PARENT
        }
        
        blockingOverlay = createBlockingOverlay(packageName)
        windowManager?.addView(blockingOverlay, layoutParams)
    }
    
    private fun createBlockingOverlay(packageName: String): LinearLayout {
        val context = this
        val overlay = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(ContextCompat.getColor(context, android.R.color.black))
            alpha = 0.9f
        }
        
        // Title
        val title = TextView(context).apply {
            text = "App Blocked"
            textSize = 24f
            setTextColor(ContextCompat.getColor(context, android.R.color.white))
            gravity = android.view.Gravity.CENTER
            setPadding(0, 100, 0, 50)
        }
        
        // Message
        val message = TextView(context).apply {
            text = "This app is blocked by Pushscroll.\nComplete an exercise to unlock screen time!"
            textSize = 16f
            setTextColor(ContextCompat.getColor(context, android.R.color.white))
            gravity = android.view.Gravity.CENTER
            setPadding(50, 0, 50, 50)
        }
        
        // Exercise button
        val exerciseButton = Button(context).apply {
            text = "Start Exercise"
            setBackgroundColor(ContextCompat.getColor(context, R.color.primary))
            setTextColor(ContextCompat.getColor(context, android.R.color.white))
            setPadding(50, 20, 50, 20)
            setOnClickListener {
                // Launch exercise activity
                val intent = Intent(context, MainActivity::class.java).apply {
                    putExtra("action", "start_exercise")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                startActivity(intent)
                hideBlockingOverlay()
            }
        }
        
        // Close button
        val closeButton = Button(context).apply {
            text = "Close"
            setBackgroundColor(ContextCompat.getColor(context, android.R.color.darker_gray))
            setTextColor(ContextCompat.getColor(context, android.R.color.white))
            setPadding(50, 20, 50, 20)
            setOnClickListener {
                hideBlockingOverlay()
            }
        }
        
        overlay.addView(title)
        overlay.addView(message)
        overlay.addView(exerciseButton)
        overlay.addView(closeButton)
        
        return overlay
    }
    
    private fun hideBlockingOverlay() {
        blockingOverlay?.let { overlay ->
            windowManager?.removeView(overlay)
            blockingOverlay = null
        }
    }
    
    override fun onDestroy() {
        super.onDestroy()
        serviceScope.cancel()
        hideBlockingOverlay()
    }
}
