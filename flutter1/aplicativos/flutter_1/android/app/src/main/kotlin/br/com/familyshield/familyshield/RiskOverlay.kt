package br.com.familyshield.familyshield

import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/** Explicit opt-in warning, no message content, input fields or hidden interaction. */
object RiskOverlay {
    private var view: View? = null
    private var manager: WindowManager? = null
    private val dismiss = Runnable { hide() }
    fun granted(context: Context) = Settings.canDrawOverlays(context)
    fun enabled(context: Context) = CaptureRuntime.preferences(context).getBoolean("overlay", false)
    fun hide() {
        CaptureRuntime.main.removeCallbacks(dismiss)
        view?.let { try { manager?.removeView(it) } catch (_: RuntimeException) {} }
        view = null
        manager = null
    }
    fun show(context: Context, score: Int, demo: Boolean) {
        CaptureRuntime.main.post {
            if (!enabled(context) || !granted(context)) return@post
            if (context.getSystemService(KeyguardManager::class.java).isKeyguardLocked) return@post
            hide()
            val panel = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(32, 36, 32, 24)
                setBackgroundColor(Color.rgb(153, 12, 27))
            }
            fun text(value: String, size: Float) {
                panel.addView(TextView(context).apply {
                    text = value; textSize = size; setTextColor(Color.WHITE)
                    gravity = Gravity.CENTER; setPadding(0, 8, 0, 12)
                })
            }
            text("FAMILY SHIELD", 16f)
            text(if (demo) "TESTE DE ALERTA" else "PARE!\nPOSSÍVEL GOLPE", 30f)
            text(if (demo) "Este aviso é uma demonstração." else "Indicador de risco: $score/100\nNão pague nem envie dados. Confirme por outro canal.", 19f)
            panel.addView(Button(context).apply {
                text = "ABRIR FAMILY SHIELD"
                setOnClickListener {
                    hide()
                    try { context.startActivity(Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)) } catch (_: RuntimeException) {}
                }
            })
            panel.addView(Button(context).apply { text = "FECHAR AVISO"; setOnClickListener { hide() } })
            val width = (context.resources.displayMetrics.widthPixels * 0.94).toInt()
            val type = if (Build.VERSION.SDK_INT >= 26) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE
            val params = WindowManager.LayoutParams(width, WindowManager.LayoutParams.WRAP_CONTENT, type,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL, PixelFormat.TRANSLUCENT)
            params.gravity = Gravity.CENTER
            try {
                manager = context.getSystemService(WindowManager::class.java)
                manager?.addView(panel, params)
                view = panel
                CaptureRuntime.main.postDelayed(dismiss, 30000)
            } catch (_: RuntimeException) { hide() }
        }
    }
}
