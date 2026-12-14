package com.assetly.home

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.ValueAnimator
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import android.util.DisplayMetrics
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewOutlineProvider
import android.view.WindowInsets
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.view.animation.LinearInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import kotlin.math.abs

/**
 * Displays a system-wide floating medication reminder card over the launcher
 * and other apps using Android's standard `TYPE_APPLICATION_OVERLAY` window.
 *
 * Only runs when the user explicitly grants "Display over other apps"
 * (`Settings.canDrawOverlays`). Automatically dismisses after user action,
 * upward swipe, or a 5-second timeout while keeping the notification active.
 */
class MedicationOverlayService : Service() {
    companion object {
        const val ACTION_SHOW_OVERLAY = "com.assetly.home.action.SHOW_REMINDER_OVERLAY"
        const val ACTION_DISMISS_OVERLAY = "com.assetly.home.action.DISMISS_REMINDER_OVERLAY"
        private const val AUTO_DISMISS_MS = 5_000L

        fun canDrawOverlays(context: Context): Boolean =
            Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context)

        fun show(
            context: Context,
            notificationId: Int,
            medicineId: String,
            medicineName: String,
            body: String,
            slotTime: String,
            isTest: Boolean,
        ) {
            if (!canDrawOverlays(context)) return
            val intent = Intent(context, MedicationOverlayService::class.java).apply {
                action = ACTION_SHOW_OVERLAY
                putExtra(MedicationReminderEngine.EXTRA_NOTIFICATION_ID, notificationId)
                putExtra(MedicationReminderEngine.EXTRA_MEDICINE_ID, medicineId)
                putExtra(MedicationReminderEngine.EXTRA_MEDICINE_NAME, medicineName)
                putExtra(MedicationReminderEngine.EXTRA_BODY, body)
                putExtra(MedicationReminderEngine.EXTRA_SLOT_TIME, slotTime)
                putExtra(MedicationReminderEngine.EXTRA_IS_TEST, isTest)
            }
            try {
                context.startService(intent)
            } catch (_: IllegalStateException) {
                // Background start restrictions on certain OEMs: notification still alerts user.
            } catch (_: SecurityException) {
                // Overlay permission revoked concurrently.
            }
        }

        fun dismiss(context: Context) {
            try {
                context.startService(
                    Intent(context, MedicationOverlayService::class.java).apply {
                        action = ACTION_DISMISS_OVERLAY
                    },
                )
            } catch (_: Exception) {
                // Service is not running.
            }
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private var windowManager: WindowManager? = null
    private var overlayRoot: View? = null
    private var overlayLayoutParams: WindowManager.LayoutParams? = null
    private var countdownBarView: CountdownBarView? = null
    private var countdownAnimator: ValueAnimator? = null
    private var isDismissing = false
    private val autoDismissRunnable = Runnable { dismissAndStop(animated = true) }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WindowManager::class.java)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_DISMISS_OVERLAY -> {
                dismissAndStop(animated = true)
                return START_NOT_STICKY
            }
            ACTION_SHOW_OVERLAY -> {
                if (!canDrawOverlays(this)) {
                    stopSelf()
                    return START_NOT_STICKY
                }
                val notificationId = intent.getIntExtra(
                    MedicationReminderEngine.EXTRA_NOTIFICATION_ID,
                    -1,
                )
                val medicineId = intent.getStringExtra(
                    MedicationReminderEngine.EXTRA_MEDICINE_ID,
                ).orEmpty()
                val medicineName = intent.getStringExtra(
                    MedicationReminderEngine.EXTRA_MEDICINE_NAME,
                ).orEmpty().ifBlank { "服药提醒" }
                val body = intent.getStringExtra(
                    MedicationReminderEngine.EXTRA_BODY,
                ).orEmpty()
                val slotTime = intent.getStringExtra(
                    MedicationReminderEngine.EXTRA_SLOT_TIME,
                ).orEmpty()
                val isTest = intent.getBooleanExtra(
                    MedicationReminderEngine.EXTRA_IS_TEST,
                    false,
                )
                presentCard(
                    notificationId = notificationId,
                    medicineId = medicineId,
                    medicineName = medicineName,
                    body = body,
                    slotTime = slotTime,
                    isTest = isTest,
                )
            }
            else -> stopSelf()
        }
        return START_NOT_STICKY
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        val view = overlayRoot ?: return
        val params = overlayLayoutParams ?: return
        if (isDismissing) return
        val metrics = computeOverlayMetrics()
        params.width = metrics.windowWidthPx
        params.y = metrics.topMarginPx
        try {
            windowManager?.updateViewLayout(view, params)
        } catch (_: Exception) {
            // View detached concurrently.
        }
    }

    override fun onDestroy() {
        cancelAutoDismissCountdown()
        removeOverlayView()
        super.onDestroy()
    }

    private data class OverlayMetrics(
        val windowWidthPx: Int,
        val topMarginPx: Int,
        val compact: Boolean,
    )

    private fun presentCard(
        notificationId: Int,
        medicineId: String,
        medicineName: String,
        body: String,
        slotTime: String,
        isTest: Boolean,
    ) {
        cancelAutoDismissCountdown()
        removeOverlayView()
        isDismissing = false

        val metrics = computeOverlayMetrics()
        val cardView = buildCardView(
            notificationId = notificationId,
            medicineId = medicineId,
            medicineName = medicineName,
            body = body,
            slotTime = slotTime,
            isTest = isTest,
            compact = metrics.compact,
        )

        val windowType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            metrics.windowWidthPx,
            WindowManager.LayoutParams.WRAP_CONTENT,
            windowType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = metrics.topMarginPx
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }

        try {
            windowManager?.addView(cardView, params)
            overlayRoot = cardView
            overlayLayoutParams = params
            cardView.alpha = 0f
            cardView.translationY = -dp(28).toFloat()
            cardView.animate()
                .alpha(1f)
                .translationY(0f)
                .setDuration(260)
                .setInterpolator(DecelerateInterpolator())
                .start()
            cardView.post {
                if (overlayRoot === cardView && !isDismissing) {
                    startAutoDismissCountdown()
                }
            }
        } catch (_: Exception) {
            stopSelf()
        }
    }

    private fun computeOverlayMetrics(): OverlayMetrics {
        val (screenWidthPx, screenHeightPx) = currentDisplaySizePx()
        val isLandscape = screenWidthPx > screenHeightPx
        // Keep landscape cards compact and centered so side controls (e.g. games) remain clear
        // and touches outside the card pass straight through to the foreground app.
        val windowWidthPx = if (isLandscape) {
            val horizontalAllowance = (screenWidthPx - dp(32)).coerceAtLeast(dp(280))
            minOf(horizontalAllowance, dp(404))
        } else {
            minOf(screenWidthPx, dp(436))
        }
        val visibleStatusTop = visibleStatusBarTopPx()
        val topMarginPx = if (isLandscape) {
            if (visibleStatusTop > 0) minOf(visibleStatusTop, dp(36)) + dp(6) else dp(10)
        } else {
            maxOf(visibleStatusTop, statusBarHeightPx()) + dp(8)
        }
        return OverlayMetrics(
            windowWidthPx = windowWidthPx,
            topMarginPx = topMarginPx,
            compact = isLandscape,
        )
    }

    private fun currentDisplaySizePx(): Pair<Int, Int> {
        val wm = windowManager
        if (wm != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bounds = wm.currentWindowMetrics.bounds
            if (bounds.width() > 0 && bounds.height() > 0) {
                return bounds.width() to bounds.height()
            }
        }
        if (wm != null) {
            val dm = DisplayMetrics()
            @Suppress("DEPRECATION")
            wm.defaultDisplay?.getRealMetrics(dm)
            if (dm.widthPixels > 0 && dm.heightPixels > 0) {
                return dm.widthPixels to dm.heightPixels
            }
        }
        val fallback = resources.displayMetrics
        return fallback.widthPixels to fallback.heightPixels
    }

    private fun visibleStatusBarTopPx(): Int {
        val wm = windowManager ?: return 0
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val insets = wm.currentWindowMetrics.windowInsets
            val statusTop = insets.getInsets(WindowInsets.Type.statusBars()).top
            val cutoutTop = insets.displayCutout?.safeInsetTop ?: 0
            return maxOf(statusTop, cutoutTop)
        }
        return 0
    }

    private fun startAutoDismissCountdown() {
        cancelAutoDismissCountdown()
        handler.postDelayed(autoDismissRunnable, AUTO_DISMISS_MS)
        val bar = countdownBarView ?: return
        bar.setProgress(1f)
        countdownAnimator = ValueAnimator.ofFloat(1f, 0f).apply {
            duration = AUTO_DISMISS_MS
            interpolator = LinearInterpolator()
            addUpdateListener { animator ->
                bar.setProgress(animator.animatedValue as Float)
            }
            start()
        }
    }

    private fun cancelAutoDismissCountdown() {
        handler.removeCallbacks(autoDismissRunnable)
        countdownAnimator?.cancel()
        countdownAnimator = null
    }

    private fun buildCardView(
        notificationId: Int,
        medicineId: String,
        medicineName: String,
        body: String,
        slotTime: String,
        isTest: Boolean,
        compact: Boolean,
    ): View {
        val horizontalOuterPad = dp(if (compact) 12 else 14)
        val outer = FrameLayout(this).apply {
            setPadding(horizontalOuterPad, 0, horizontalOuterPad, dp(8))
            clipChildren = false
            clipToPadding = false
        }

        val cardShell = FrameLayout(this).apply {
            elevation = dp(if (compact) 12 else 14).toFloat()
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF0B0B0E"))
                cornerRadius = dp(if (compact) 20 else 26).toFloat()
                setStroke(dp(1), Color.parseColor("#26FFFFFF"))
            }
            outlineProvider = ViewOutlineProvider.BACKGROUND
            clipToOutline = true
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            if (compact) {
                setPadding(dp(14), dp(11), dp(12), dp(8))
            } else {
                setPadding(dp(18), dp(16), dp(16), dp(12))
            }
        }

        // Top row: medicine title + dosage summary + icon badge
        val headerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        val titleCol = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }

        val titleText = TextView(this).apply {
            text = medicineName
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, if (compact) 15.5f else 18f)
            setTypeface(Typeface.DEFAULT, Typeface.BOLD)
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
        titleCol.addView(titleText)

        if (body.isNotBlank()) {
            val bodyText = TextView(this).apply {
                text = body
                setTextColor(Color.parseColor("#A6FFFFFF"))
                setTextSize(TypedValue.COMPLEX_UNIT_SP, if (compact) 11.5f else 12.5f)
                maxLines = 1
                ellipsize = TextUtils.TruncateAt.END
                setPadding(0, dp(if (compact) 2 else 3), 0, 0)
            }
            titleCol.addView(bodyText)
        }

        val iconBoxSize = dp(if (compact) 34 else 42)
        val iconBox = FrameLayout(this).apply {
            layoutParams = LinearLayout.LayoutParams(iconBoxSize, iconBoxSize).apply {
                marginStart = dp(if (compact) 10 else 12)
            }
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1AFFFFFF"))
                cornerRadius = dp(if (compact) 10 else 12).toFloat()
            }
        }
        val iconView = ImageView(this).apply {
            setImageResource(R.drawable.ic_stat_medication)
            setColorFilter(Color.parseColor("#FF10B981"))
            val iconSize = dp(if (compact) 18 else 22)
            layoutParams = FrameLayout.LayoutParams(iconSize, iconSize, Gravity.CENTER)
        }
        iconBox.addView(iconView)

        headerRow.addView(titleCol)
        headerRow.addView(iconBox)
        card.addView(headerRow)

        // Hairline divider
        val dividerMargin = dp(if (compact) 8 else 12)
        val divider = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                maxOf(1, dp(1) / 2),
            ).apply {
                topMargin = dividerMargin
                bottomMargin = dividerMargin
            }
            setBackgroundColor(Color.parseColor("#22FFFFFF"))
        }
        card.addView(divider)

        // Bottom row: time label + value on left, action pills on right
        val footerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        val timeCol = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        timeCol.addView(
            TextView(this).apply {
                text = if (isTest) "测试提醒" else "时间"
                setTextColor(Color.parseColor("#FF60A5FA"))
                setTextSize(TypedValue.COMPLEX_UNIT_SP, if (compact) 11f else 12f)
                setTypeface(Typeface.DEFAULT, Typeface.BOLD)
            },
        )
        timeCol.addView(
            TextView(this).apply {
                text = slotTime.ifBlank { "现在" }
                setTextColor(Color.WHITE)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, if (compact) 17.5f else 21f)
                setTypeface(Typeface.DEFAULT, Typeface.BOLD)
                fontFeatureSettings = "tnum"
            },
        )
        footerRow.addView(timeCol)

        val snoozeButton = buildPillButton(
            label = "稍后提醒",
            backgroundHex = "#26FFFFFF",
            textColor = Color.WHITE,
            compact = compact,
        ) {
            if (notificationId != -1) {
                MedicationReminderEngine.cancelNotification(applicationContext, notificationId)
            }
            if (medicineId.isNotBlank()) {
                if (isTest) {
                    MedicationReminderEngine.scheduleSnooze(
                        context = applicationContext,
                        medicineId = medicineId,
                        medicineName = medicineName,
                        body = body,
                        slotTime = slotTime,
                        delaySeconds = 10,
                        isTest = true,
                    )
                    Toast.makeText(
                        applicationContext,
                        "测试稍后提醒：10 秒后将再次弹出",
                        Toast.LENGTH_SHORT,
                    ).show()
                } else {
                    val triggerMillis = System.currentTimeMillis() + 5 * 60_000L
                    MedicationReminderEngine.scheduleSnooze(
                        context = applicationContext,
                        medicineId = medicineId,
                        medicineName = medicineName,
                        body = body,
                        slotTime = slotTime,
                        delayMinutes = 5,
                        isTest = false,
                    )
                    val targetTime = MedicationReminderEngine.formatClockTime(triggerMillis)
                    Toast.makeText(
                        applicationContext,
                        "已推迟，将在 $targetTime（5 分钟后）再次提醒",
                        Toast.LENGTH_SHORT,
                    ).show()
                }
            }
            dismissAndStop(animated = true)
        }
        footerRow.addView(snoozeButton)

        val takeButton = buildPillButton(
            label = if (isTest) "知道了" else "已服用",
            backgroundHex = "#FF10B981",
            textColor = Color.WHITE,
            compact = compact,
        ) {
            if (notificationId != -1) {
                MedicationReminderEngine.cancelNotification(applicationContext, notificationId)
            }
            if (!isTest && medicineId.isNotBlank()) {
                MedicationReminderEngine.enqueuePendingDose(
                    context = applicationContext,
                    medicineId = medicineId,
                    slotTime = slotTime,
                )
            }
            dismissAndStop(animated = true)
        }.apply {
            (layoutParams as LinearLayout.LayoutParams).marginStart = dp(if (compact) 6 else 8)
        }
        footerRow.addView(takeButton)
        card.addView(footerRow)

        // Subtle drag handle at bottom: tap or swipe up to dismiss
        val handleContainer = FrameLayout(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply {
                topMargin = dp(if (compact) 5 else 8)
            }
            setPadding(dp(24), dp(if (compact) 3 else 4), dp(24), dp(2))
            setOnClickListener { dismissAndStop(animated = true) }
        }
        val handleBar = View(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                dp(if (compact) 32 else 38),
                dp(if (compact) 3 else 4),
                Gravity.CENTER,
            )
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#4DFFFFFF"))
                cornerRadius = dp(99).toFloat()
            }
        }
        handleContainer.addView(handleBar)
        card.addView(handleContainer)

        cardShell.addView(
            card,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        // Subtle 5-second auto-dismiss countdown hairline along the bottom edge.
        val countdownBar = CountdownBarView(
            context = this,
            trackColor = Color.parseColor("#1F10B981"),
            fillColor = Color.parseColor("#FF10B981"),
        ).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                dp(3),
                Gravity.BOTTOM,
            )
            setLayerType(View.LAYER_TYPE_HARDWARE, null)
        }
        cardShell.addView(countdownBar)
        countdownBarView = countdownBar

        // Swipe up anywhere on the card to dismiss smoothly.
        var startY = 0f
        var dragging = false
        cardShell.setOnTouchListener { view, event ->
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    startY = event.rawY
                    dragging = false
                    cancelAutoDismissCountdown()
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dy = event.rawY - startY
                    if (dy < -dp(8)) {
                        dragging = true
                        view.translationY = dy
                    }
                    true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    if (dragging && abs(view.translationY) > dp(42)) {
                        dismissAndStop(animated = true)
                    } else {
                        if (dragging) {
                            view.animate().translationY(0f).setDuration(160).start()
                        }
                        startAutoDismissCountdown()
                    }
                    true
                }
                else -> false
            }
        }

        val cardLp = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER_HORIZONTAL,
        )
        outer.addView(cardShell, cardLp)
        return outer
    }

    private fun buildPillButton(
        label: String,
        backgroundHex: String,
        textColor: Int,
        compact: Boolean,
        onClick: () -> Unit,
    ): TextView = TextView(this).apply {
        text = label
        setTextColor(textColor)
        setTextSize(TypedValue.COMPLEX_UNIT_SP, if (compact) 12.5f else 13.5f)
        setTypeface(Typeface.DEFAULT, Typeface.BOLD)
        gravity = Gravity.CENTER
        minHeight = dp(if (compact) 36 else 44)
        val hPad = dp(if (compact) 12 else 14)
        val vPad = dp(if (compact) 6 else 8)
        setPadding(hPad, vPad, hPad, vPad)
        background = GradientDrawable().apply {
            setColor(Color.parseColor(backgroundHex))
            cornerRadius = dp(999).toFloat()
        }
        layoutParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        )
        isClickable = true
        isFocusable = false
        setOnClickListener { onClick() }
    }

    private fun dismissAndStop(animated: Boolean) {
        if (isDismissing) return
        isDismissing = true
        cancelAutoDismissCountdown()
        val view = overlayRoot
        if (view == null) {
            stopSelf()
            return
        }
        if (!animated) {
            removeOverlayView()
            stopSelf()
            return
        }
        view.animate()
            .alpha(0f)
            .translationY(-dp(32).toFloat())
            .setDuration(180)
            .setListener(
                object : AnimatorListenerAdapter() {
                    override fun onAnimationEnd(animation: Animator) {
                        removeOverlayView()
                        stopSelf()
                    }
                },
            )
            .start()
    }

    private fun removeOverlayView() {
        countdownBarView = null
        overlayLayoutParams = null
        val view = overlayRoot ?: return
        overlayRoot = null
        try {
            windowManager?.removeViewImmediate(view)
        } catch (_: Exception) {
            // Already detached.
        }
    }

    private fun statusBarHeightPx(): Int {
        val resId = resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resId > 0) resources.getDimensionPixelSize(resId) else dp(28)
    }

    private fun dp(value: Int): Int =
        TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            resources.displayMetrics,
        ).toInt()

    private class CountdownBarView(
        context: Context,
        trackColor: Int,
        fillColor: Int,
    ) : View(context) {
        private val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = trackColor
            style = Paint.Style.FILL
        }
        private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = fillColor
            style = Paint.Style.FILL
        }
        private var progress: Float = 1f

        fun setProgress(value: Float) {
            val clamped = value.coerceIn(0f, 1f)
            if (clamped == progress) return
            progress = clamped
            postInvalidateOnAnimation()
        }

        override fun onDraw(canvas: Canvas) {
            val w = width.toFloat()
            val h = height.toFloat()
            if (w <= 0f || h <= 0f) return
            canvas.drawRect(0f, 0f, w, h, trackPaint)
            val fillWidth = w * progress
            if (fillWidth > 0f) {
                canvas.drawRect(0f, 0f, fillWidth, h, fillPaint)
            }
        }
    }
}
