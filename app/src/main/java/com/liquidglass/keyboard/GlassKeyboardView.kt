package com.liquidglass.keyboard

import android.annotation.SuppressLint
import android.content.Context
import android.content.SharedPreferences
import android.graphics.*
import android.graphics.drawable.Drawable
import android.media.AudioManager
import android.os.*
import android.view.Choreographer
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.inputmethodservice.InputMethodService
import java.util.Locale
import java.util.function.Consumer
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.sin

@SuppressLint("ViewConstructor", "ClickableViewAccessibility")
class GlassKeyboardView(context: Context) : View(context),
    SharedPreferences.OnSharedPreferenceChangeListener {

    companion object {
        const val SHIFT = -1; const val DEL = -2; const val SYM = -3; const val ABC = -4
        const val EMOJI = -5; const val LANG = -6; const val ENTER = -7; const val MORE = -8
        const val LANG_PICK = -9; const val SPACE = -11
    }

    var onText: ((String) -> Unit)? = null
    var onSpecial: ((Int) -> Unit)? = null
    var onCursor: ((Int) -> Unit)? = null

    private val prefs = context.getSharedPreferences(P.FILE, Context.MODE_PRIVATE)
    private var accent = 0; private var haptic = true; private var sound = false
    private var glow = true; private var liveBg = true; private var blurPref = true
    private var heightScale = 1f; private var blurActive = false

    private var lang = 0; private var page = 0; private var shift = 0
    private var lastShiftTap = 0L
    private var enterIcon = R.drawable.ic_enter

    private var rows: List<Row> = emptyList()
    private var kh = 0f
    private val panelRect = RectF()
    private val panelPath = Path()

    private val handler = Handler(Looper.getMainLooper())
    private val vibrator: Vibrator? = context.getSystemService(Vibrator::class.java)
    private val audio: AudioManager? = context.getSystemService(AudioManager::class.java)
    private var blurConsumer: Consumer<Boolean>? = null

    private class Ptr(val id: Int) {
        var key: K? = null
        var downX = 0f; var downY = 0f; var lastX = 0f
        var popupIdx = -1; var swiping = false; var accum = 0f; var dead = false
        var longPress: Runnable? = null; var repeat: Runnable? = null
    }
    private val ptrs = HashMap<Int, Ptr>()

    private class Popup(val ptrId: Int, val key: K, val rect: RectF, val cellW: Float, var idx: Int)
    private var popup: Popup? = null

    private class Ripple(val x: Float, val y: Float, val t: Long)
    private val ripples = mutableListOf<Ripple>()
    private var spaceSwipe = false

    private val panelPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val specPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val bevelPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeWidth = dp(1.1f)
    }
    private val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeWidth = dp(1.2f)
    }
    private val ripplePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        textAlign = Paint.Align.CENTER
        color = 0xFFF0F2FF.toInt()
    }
    private val icons = HashMap<Int, Drawable>()
    private val gCache = HashMap<String, LinearGradient>()

    init { loadPrefs(); rebuild() }

    private fun dp(v: Float) = v * resources.displayMetrics.density
    private fun withAlpha(c: Int, a: Float) =
        (c and 0x00FFFFFF) or ((a.coerceIn(0f, 1f) * 255).toInt() shl 24)

    private fun loadPrefs() {
        accent = prefs.getInt(P.ACCENT, 0).coerceIn(0, Themes.all.size - 1)
        haptic = prefs.getBoolean(P.HAPTIC, true)
        sound = prefs.getBoolean(P.SOUND, false)
        glow = prefs.getBoolean(P.GLOW, true)
        liveBg = prefs.getBoolean(P.LIVE, true)
        blurPref = prefs.getBoolean(P.BLUR, true)
        heightScale = prefs.getFloat(P.HEIGHT, 1f)
        lang = prefs.getInt(P.LANG, 0)
    }

    fun setShiftIfOff() { if (shift == 0) { shift = 1; invalidate() } }
    fun setEnterIcon(res: Int) { if (enterIcon != res) { enterIcon = res; rebuild(); invalidate() } }

    private fun rebuild() {
        rows = Layouts.rows(page, lang, enterIcon)
        if (width > 0) computeRects()
    }

    private fun setPage(p: Int) { page = p; rebuild(); requestLayout(); invalidate() }

    private fun rowH(i: Int): Float =
        kh * (if (page == 3 && i < rows.size - 1) 0.8f else if (i == rows.size - 1) 0.92f else 1f)

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val base = dp(54f) * heightScale
        var h = dp(4f) + dp(8f) + dp(5f) * 2
        rows.forEachIndexed { i, _ ->
            h += base * (if (page == 3 && i < rows.size - 1) 0.8f else if (i == rows.size - 1) 0.92f else 1f)
            if (i > 0) h += dp(5f)
        }
        setMeasuredDimension(MeasureSpec.getSize(widthMeasureSpec), ceil(h).toInt())
    }

    override fun onSizeChanged(w: Int, h: Int, ow: Int, oh: Int) {
        panelRect.set(dp(6f), dp(4f), w - dp(6f), h - dp(8f))
        panelPath.reset()
        panelPath.addRoundRect(panelRect, dp(26f), dp(26f), Path.Direction.CW)
        computeRects()
    }

    private fun computeRects() {
        if (width == 0 || rows.isEmpty()) return
        kh = dp(54f) * heightScale
        val gap = dp(5f); val pad = dp(5f)
        var y = panelRect.top + pad
        rows.forEachIndexed { i, row ->
            val rh = rowH(i)
            val sum = row.keys.sumOf { it.w.toDouble() }.toFloat() + row.indent * 2
            val kw = (panelRect.width() - pad * 2 - gap * (row.keys.size - 1)) / sum
            var x = panelRect.left + pad + kw * row.indent
            for (k in row.keys) {
                k.rect.set(x, y, x + kw * k.w, y + rh)
                x += kw * k.w + gap
            }
            y += rh + gap
        }
    }

    private fun findKey(x: Float, y: Float): K? {
        val tol = dp(3f)
        for (row in rows) for (k in row.keys)
            if (x >= k.rect.left - tol && x <= k.rect.right + tol &&
                y >= k.rect.top - tol && y <= k.rect.bottom + tol) return k
        return null
    }

    override fun onTouchEvent(e: MotionEvent): Boolean {
        when (e.actionMasked) {
            MotionEvent.ACTION_DOWN, MotionEvent.ACTION_POINTER_DOWN -> {
                val i = e.actionIndex
                val p = Ptr(e.getPointerId(i))
                ptrs[p.id] = p
                findKey(e.getX(i), e.getY(i))?.let { press(p, it, e.getX(i), e.getY(i)) }
            }
            MotionEvent.ACTION_MOVE -> {
                for (i in 0 until e.pointerCount)
                    ptrs[e.getPointerId(i)]?.let { move(it, e.getX(i), e.getY(i)) }
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_POINTER_UP -> {
                val i = e.actionIndex
                ptrs.remove(e.getPointerId(i))?.let { release(it, e.getX(i), e.getY(i)) }
            }
            MotionEvent.ACTION_CANCEL -> { ptrs.values.forEach { cancelPtr(it) }; ptrs.clear() }
        }
        kick()
        return true
    }

    private fun press(p: Ptr, k: K, x: Float, y: Float) {
        p.key = k; p.downX = x; p.downY = y; p.lastX = x
        k.target = 1f
        buzz(false); playSound(k)
        when {
            k.code == DEL -> {
                onSpecial?.invoke(DEL)
                ripple(k.rect.centerX(), k.rect.centerY())
                val rep = object : Runnable {
                    override fun run() {
                        val cur = ptrs[p.id] ?: return
                        if (cur.dead || cur.key !== k) return
                        onSpecial?.invoke(DEL); buzz(true)
                        handler.postDelayed(this, 45)
                    }
                }
                p.repeat = rep
                handler.postDelayed(rep, 350)
            }
            k.code == LANG || k.pop.isNotEmpty() -> {
                val lp = Runnable {
                    val cur = ptrs[p.id] ?: return@Runnable
                    if (cur.dead || cur.key !== k) return@Runnable
                    if (k.code == LANG) {
                        onSpecial?.invoke(LANG_PICK); cur.dead = true; k.target = 0f
                    } else {
                        openPopup(cur, k); cur.popupIdx = 0; buzz(false)
                    }
                    invalidate()
                }
                p.longPress = lp
                handler.postDelayed(lp, 320)
            }
        }
    }

    private fun move(p: Ptr, x: Float, y: Float) {
        val k = p.key ?: return
        if (p.dead) { p.lastX = x; return }
        val pp = popup
        if (pp != null && pp.ptrId == p.id) {
            if (y > pp.key.rect.bottom + dp(48f)) {
                pp.key.target = 0f; p.dead = true; popup = null
            } else {
                val i = ((x - pp.rect.left - dp(6f)) / pp.cellW).toInt()
                    .coerceIn(0, pp.key.pop.size - 1)
                if (i != pp.idx) { pp.idx = i; p.popupIdx = i; buzz(true) }
            }
            p.lastX = x; return
        }
        if (k.code == SPACE) {
            if (!p.swiping && abs(x - p.downX) > dp(10f) && abs(x - p.downX) > abs(y - p.downY)) {
                p.swiping = true; k.target = 0f; p.accum = 0f
            }
            if (p.swiping) {
                p.accum += x - p.lastX
                val step = dp(18f)
                while (p.accum >= step) { onCursor?.invoke(1); p.accum -= step; buzz(true) }
                while (p.accum <= -step) { onCursor?.invoke(-1); p.accum += step; buzz(true) }
            }
            p.lastX = x; return
        }
        if (x < k.rect.left - dp(8f) || x > k.rect.right + dp(8f) ||
            y < k.rect.top - dp(12f) || y > k.rect.bottom + dp(12f)) {
            p.dead = true; k.target = 0f
            p.longPress?.let { handler.removeCallbacks(it) }
        }
        p.lastX = x
    }

    private fun release(p: Ptr, x: Float, y: Float) {
        p.longPress?.let { handler.removeCallbacks(it) }
        p.repeat?.let { handler.removeCallbacks(it) }
        val k = p.key
        k?.target = 0f
        if (k == null || p.dead) { if (popup?.ptrId == p.id) popup = null; return }
        val pp = popup
        if (pp != null && pp.ptrId == p.id && p.popupIdx >= 0) {
            var ch = k.pop[pp.idx.coerceIn(0, k.pop.size - 1)]
            if (ch.length == 1 && ch[0].isLetter() && shift > 0) ch = ch.uppercase(Locale.getDefault())
            onText?.invoke(ch)
            if (ch.length == 1 && ch[0].isLetter() && shift == 1) shift = 0
            ripple(k.rect.centerX(), k.rect.top)
            popup = null
            return
        }
        if (p.swiping || k.code == DEL) return
        commit(k, x, y)
    }

    private fun cancelPtr(p: Ptr) {
        p.dead = true
        p.key?.target = 0f
        p.longPress?.let { handler.removeCallbacks(it) }
        p.repeat?.let { handler.removeCallbacks(it) }
        if (popup?.ptrId == p.id) popup = null
    }

    private fun commit(k: K, x: Float, y: Float) {
        ripple(x, y)
        when (k.code) {
            0 -> {
                var t = k.label
                if (k.isLetter && shift > 0) t = t.uppercase(Locale.getDefault())
                onText?.invoke(t)
                if (k.isLetter && shift == 1) shift = 0
            }
            SPACE -> onText?.invoke(" ")
            SHIFT -> {
                val now = SystemClock.uptimeMillis()
                shift = if (shift == 1 && now - lastShiftTap < 300) 2
                        else if (shift == 0) 1 else 0
                lastShiftTap = now
            }
            SYM -> setPage(1)
            ABC -> setPage(0)
            EMOJI -> setPage(3)
            MORE -> setPage(if (page == 1) 2 else 1)
            LANG -> {
                lang = 1 - lang
                prefs.edit().putInt(P.LANG, lang).apply()
                rebuild(); invalidate()
            }
            ENTER -> onSpecial?.invoke(ENTER)
        }
    }

    private fun openPopup(p: Ptr, k: K) {
        val n = k.pop.size
        val cellW = minOf(maxOf(k.rect.width(), dp(38f)), (panelRect.width() - dp(24f)) / n)
        val w = cellW * n + dp(12f)
        val h = kh * 0.95f
        val left = (k.rect.centerX() - w / 2)
            .coerceIn(panelRect.left + dp(4f), panelRect.right - dp(4f) - w)
        var top = k.rect.top - h - dp(8f)
        if (top < panelRect.top + dp(4f)) top = panelRect.top + dp(4f)
        popup = Popup(p.id, k, RectF(left, top, left + w, top + h), cellW, 0)
    }

    private fun ripple(x: Float, y: Float) {
        ripples.add(Ripple(x, y, SystemClock.uptimeMillis()))
        if (ripples.size > 14) ripples.removeAt(0)
    }

    private var running = false
    private val frame = object : Choreographer.FrameCallback {
        override fun doFrame(frameTimeNanos: Long) {
            running = false
            update()
            invalidate()
            if (needsAnim()) kick()
        }
    }

    private fun kick() {
        if (!running && isAttachedToWindow) {
            running = true
            Choreographer.getInstance().postFrameCallback(frame)
        }
    }

    private fun needsAnim(): Boolean =
        liveBg || ripples.isNotEmpty() || ptrs.isNotEmpty() ||
        rows.any { r -> r.keys.any { abs(it.press - it.target) > 0.001f } }

    private fun update() {
        for (row in rows) for (k in row.keys) {
            k.press += (k.target - k.press) * 0.28f
            if (abs(k.target - k.press) < 0.01f) k.press = k.target
        }
        val now = SystemClock.uptimeMillis()
        ripples.removeAll { now - it.t > 380 }
        spaceSwipe = ptrs.values.any { it.swiping }
    }

    private fun grad(key: String, h: Float, build: (Float) -> LinearGradient) =
        gCache.getOrPut(key + (h * 10).toInt()) { build(h) }

    private fun normGrad(h: Float) = grad("n", h) {
        LinearGradient(0f, 0f, 0f, it, 0x24FFFFFF, 0x0DFFFFFF, Shader.TileMode.CLAMP)
    }
    private fun dimGrad(h: Float) = grad("d", h) {
        LinearGradient(0f, 0f, 0f, it, 0x14FFFFFF, 0x08FFFFFF, Shader.TileMode.CLAMP)
    }
    private fun accentGrad(h: Float, th: GlassTheme) = grad("a$accent", h) {
        LinearGradient(0f, 0f, 0f, it, withAlpha(th.c1, 0.92f), withAlpha(th.c2, 0.85f), Shader.TileMode.CLAMP)
    }
    private fun specGrad(h: Float) = grad("s", h) {
        LinearGradient(0f, 0f, 0f, it * 0.55f, 0x1FFFFFFF, 0x00FFFFFF, Shader.TileMode.CLAMP)
    }
    private fun bevelGrad(h: Float) = grad("b", h) {
        LinearGradient(0f, 0f, 0f, it,
            intArrayOf(0x66FFFFFF, 0x10FFFFFF, 0x2E000000),
            floatArrayOf(0f, 0.45f, 1f), Shader.TileMode.CLAMP)
    }

    private fun icon(res: Int): Drawable = icons.getOrPut(res) { context.getDrawable(res)!!.mutate() }

    override fun onDraw(c: Canvas) {
        val W = width.toFloat(); val H = height.toFloat()
        if (W <= 0 || rows.isEmpty()) return
        val t = if (liveBg) SystemClock.uptimeMillis() else 0L
        val th = Themes.all[accent]

        panelPaint.shader = LinearGradient(0f, panelRect.top, 0f, panelRect.bottom,
            withAlpha(0xFF1B2140.toInt(), if (blurActive) 0.60f else 0.96f),
            withAlpha(0xFF0D1122.toInt(), if (blurActive) 0.66f else 0.97f),
            Shader.TileMode.CLAMP)
        c.drawPath(panelPath, panelPaint)

        c.save()
        c.clipPath(panelPath)

        blob(c, W * (0.28 + 0.22 * sin(t / 8000.0)).toFloat(),
                H * (0.35 + 0.30 * cos(t / 6500.0)).toFloat(), W * 0.45f, withAlpha(th.c1, 0.20f))
        blob(c, W * (0.75 + 0.20 * cos(t / 9000.0)).toFloat(),
                H * (0.65 + 0.25 * sin(t / 7500.0)).toFloat(), W * 0.50f, withAlpha(th.c2, 0.16f))

        if (liveBg) {
            val phase = (t % 7000L) / 7000f
            val x = W * (-0.3f + 1.6f * phase); val band = W * 0.22f
            glowPaint.shader = LinearGradient(x - band, 0f, x + band, H,
                intArrayOf(0x00FFFFFF, 0x0DFFFFFF, 0x00FFFFFF),
                floatArrayOf(0f, 0.5f, 1f), Shader.TileMode.CLAMP)
            c.drawRect(panelRect, glowPaint)
        }

        for (row in rows) for (k in row.keys) drawKey(c, k, th)

        if (glow) for (p in ptrs.values) {
            val k = p.key ?: continue
            if (k.press < 0.05f || p.dead) continue
            val r = kh * 1.15f
            glowPaint.shader = RadialGradient(p.lastX, k.rect.centerY(), r,
                withAlpha(th.c2, 0.28f * k.press), withAlpha(th.c2, 0f), Shader.TileMode.CLAMP)
            c.drawCircle(p.lastX, k.rect.centerY(), r, glowPaint)
        }

        val now = SystemClock.uptimeMillis()
        for (r in ripples) {
            val age = (now - r.t) / 380f
            ripplePaint.color = withAlpha(th.c2, (1 - age) * 0.35f)
            ripplePaint.strokeWidth = dp(2.5f) * (1 - age) + 0.4f
            c.drawCircle(r.x, r.y, kh * (0.35f + 1.15f * age), ripplePaint)
        }
        c.restore()

        borderPaint.shader = LinearGradient(0f, panelRect.top, 0f, panelRect.bottom,
            0x59FFFFFF, 0x0DFFFFFF, Shader.TileMode.CLAMP)
        c.drawPath(panelPath, borderPaint)

        popup?.let { drawPopup(c, it, th) }
    }

    private fun blob(c: Canvas, cx: Float, cy: Float, r: Float, color: Int) {
        glowPaint.shader = RadialGradient(cx, cy, r, color, color and 0x00FFFFFF, Shader.TileMode.CLAMP)
        c.drawCircle(cx, cy, r, glowPaint)
    }

    private fun drawKey(c: Canvas, k: K, th: GlassTheme) {
        val r = k.rect
        if (r.isEmpty) return
        val w = r.width(); val h = r.height(); val rad = h * 0.30f
        val p = k.press
        val accentKey = k.accent || (k.code == SHIFT && shift > 0)
        val dim = k.code != 0

        c.save()
        c.translate(r.left, r.top)
        val s = 1f - 0.07f * p
        c.scale(s, s, w / 2, h / 2)

        fillPaint.shader = when { accentKey -> accentGrad(h, th); dim -> dimGrad(h); else -> normGrad(h) }
        c.drawRoundRect(0f, 0f, w, h, rad, rad, fillPaint)

        c.save()
        c.clipRect(0f, 0f, w, h * 0.55f)
        specPaint.shader = specGrad(h)
        c.drawRoundRect(0f, 0f, w, h, rad, rad, specPaint)
        c.restore()

        if (p > 0.01f) {
            fillPaint.shader = null
            fillPaint.color = withAlpha(0xFFFFFF, 0.20f * p)
            c.drawRoundRect(0f, 0f, w, h, rad, rad, fillPaint)
        }

        bevelPaint.shader = bevelGrad(h)
        c.drawRoundRect(0.6f, 0.6f, w - 0.6f, h - 0.6f, rad, rad, bevelPaint)

        if (k.icon != 0) {
            val d = icon(k.icon)
            val sz = (h * 0.42f).toInt()
            val l = ((w - sz) / 2).toInt(); val tp = ((h - sz) / 2).toInt()
            d.setBounds(l, tp, l + sz, tp + sz)
            d.setTint(if (accentKey) Color.WHITE else 0xFFF0F2FF.toInt())
            d.alpha = if (k.code == SHIFT && shift == 0) 210 else 255
            d.draw(c)
            if (k.code == SHIFT && shift == 2) {
                fillPaint.shader = null; fillPaint.color = th.c2
                c.drawRoundRect(w / 2 - w * 0.14f, h * 0.80f, w / 2 + w * 0.14f,
                    h * 0.80f + dp(2.5f), dp(2f), dp(2f), fillPaint)
            }
        } else {
            var label = k.label
            if (k.isLetter && shift > 0) label = label.uppercase(Locale.getDefault())
            textPaint.textSize = h * (when {
                k.small -> 0.26f
                page == 3 && k.code == 0 -> 0.46f
                k.isLetter -> 0.40f
                else -> 0.38f
            })
            textPaint.color = when {
                accentKey -> Color.WHITE
                k.code == SPACE -> withAlpha(0xFFF0F2FF.toInt(), 0.6f)
                else -> 0xFFF0F2FF.toInt()
            }
            textPaint.setShadowLayer(
                if (glow && !accentKey && !k.small) dp(5f) else 0f, 0f, 0f,
                withAlpha(th.c1, 0.55f))
            val fm = textPaint.fontMetrics
            c.drawText(label, w / 2, h / 2 - (fm.ascent + fm.descent) / 2, textPaint)
        }

        if (k.code == SPACE && spaceSwipe) {
            textPaint.setShadowLayer(0f, 0f, 0f, 0)
            textPaint.textSize = h * 0.34f
            textPaint.color = withAlpha(0xFFFFFF, 0.65f)
            val fm = textPaint.fontMetrics
            val base = h / 2 - (fm.ascent + fm.descent) / 2
            c.drawText("<", dp(14f), base, textPaint)
            c.drawText(">", w - dp(14f), base, textPaint)
        }
        c.restore()
    }

    private fun drawPopup(c: Canvas, pp: Popup, th: GlassTheme) {
        val r = pp.rect; val rad = dp(18f)
        val path = Path()
        path.addRoundRect(r, rad, rad, Path.Direction.CW)
        fillPaint.shader = LinearGradient(0f, r.top, 0f, r.bottom,
            0xF01C2240.toInt(), 0xF0101527.toInt(), Shader.TileMode.CLAMP)
        c.drawPath(path, fillPaint)
        fillPaint.shader = null
        fillPaint.color = withAlpha(th.c1, 0.10f)
        c.drawPath(path, fillPaint)
        borderPaint.shader = LinearGradient(0f, r.top, 0f, r.bottom, 0x66FFFFFF, 0x14FFFFFF, Shader.TileMode.CLAMP)
        c.drawPath(path, borderPaint)

        for (i in pp.key.pop.indices) {
            val cx = r.left + dp(6f) + pp.cellW * (i + 0.5f)
            if (i == pp.idx) {
                val pr = RectF(cx - pp.cellW / 2 + dp(3f), r.top + dp(4f),
                    cx + pp.cellW / 2 - dp(3f), r.bottom - dp(4f))
                fillPaint.shader = LinearGradient(0f, pr.top, 0f, pr.bottom,
                    withAlpha(th.c1, 0.95f), withAlpha(th.c2, 0.9f), Shader.TileMode.CLAMP)
                c.drawRoundRect(pr, dp(12f), dp(12f), fillPaint)
            }
            var ch = pp.key.pop[i]
            if (ch.length == 1 && ch[0].isLetter() && shift > 0) ch = ch.uppercase(Locale.getDefault())
            textPaint.textSize = r.height() * 0.38f
            textPaint.color = Color.WHITE
            textPaint.setShadowLayer(0f, 0f, 0f, 0)
            val fm = textPaint.fontMetrics
            c.drawText(ch, cx, r.centerY() - (fm.ascent + fm.descent) / 2, textPaint)
        }
    }

    private fun buzz(light: Boolean) {
        if (!haptic) return
        val v = vibrator ?: return
        try {
            if (Build.VERSION.SDK_INT >= 29)
                v.vibrate(VibrationEffect.createPredefined(
                    if (light) VibrationEffect.EFFECT_TICK else VibrationEffect.EFFECT_CLICK))
            else if (Build.VERSION.SDK_INT >= 26)
                v.vibrate(VibrationEffect.createOneShot(if (light) 6L else 12L, VibrationEffect.DEFAULT_AMPLITUDE))
            else @Suppress("DEPRECATION") v.vibrate(if (light) 6L else 12L)
        } catch (ignored: Exception) {}
    }

    private fun playSound(k: K) {
        if (!sound) return
        audio?.playSoundEffect(when (k.code) {
            DEL -> AudioManager.FX_KEYPRESS_DELETE
            SPACE -> AudioManager.FX_KEYPRESS_SPACEBAR
            else -> AudioManager.FX_KEYPRESS_STANDARD
        })
    }

    private fun applyBlur() {
        blurActive = false
        if (Build.VERSION.SDK_INT >= 31) {
            val wm = context.getSystemService(WindowManager::class.java)
            val enabled = blurPref && wm.isCrossWindowBlurEnabled
            (context as? InputMethodService)?.window?.window
                ?.setBackgroundBlurRadius(if (enabled) dp(60f).toInt() else 0)
            blurActive = enabled
        }
        invalidate()
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        prefs.registerOnSharedPreferenceChangeListener(this)
        applyBlur()
        if (Build.VERSION.SDK_INT >= 31) {
            val consumer = Consumer<Boolean> { applyBlur() }
            blurConsumer = consumer
            context.getSystemService(WindowManager::class.java)
                .addCrossWindowBlurEnabledListener(consumer)
        }
        kick()
    }

    override fun onDetachedFromWindow() {
        super.onDetachedFromWindow()
        prefs.unregisterOnSharedPreferenceChangeListener(this)
        handler.removeCallbacksAndMessages(null)
        Choreographer.getInstance().removeFrameCallback(frame)
        running = false
        ptrs.clear(); popup = null
        if (Build.VERSION.SDK_INT >= 31) blurConsumer?.let {
            context.getSystemService(WindowManager::class.java).removeCrossWindowBlurEnabledListener(it)
        }
    }

    override fun onWindowVisibilityChanged(visibility: Int) {
        super.onWindowVisibilityChanged(visibility)
        if (visibility == VISIBLE) kick()
        else { Choreographer.getInstance().removeFrameCallback(frame); running = false }
    }

    override fun onSharedPreferenceChanged(sp: SharedPreferences?, key: String?) {
        val oldH = heightScale
        loadPrefs()
        if (oldH != heightScale) requestLayout()
        rebuild()
        applyBlur()
        kick()
    }
}
