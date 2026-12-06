package com.liquidglass.keyboard

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.provider.Settings
import android.view.View
import android.view.inputmethod.InputMethodManager
import android.widget.*

class SettingsActivity : Activity() {

    private val prefs by lazy { getSharedPreferences(P.FILE, MODE_PRIVATE) }
    private val swatches = mutableListOf<GradientDrawable>()
    private val buttons = mutableListOf<GradientDrawable>()
    private lateinit var status: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(30), dp(20), dp(40))
        }
        setContentView(ScrollView(this).apply { addView(root) })

        root.addView(tv("Liquid Glass", 34f, Color.WHITE, true), lp())
        root.addView(tv("Клавиатура «жидкое стекло»", 15f, 0xFF9AA3C7.toInt()), lp(bottom = dp(18)))

        val c1 = card()
        status = tv("", 15f, 0xFFE8EAF6.toInt())
        c1.addView(status, lp())
        c1.addView(btn("1 · Включить клавиатуру") {
            startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS))
        }, lp(top = dp(14)))
        c1.addView(btn("2 · Выбрать клавиатуру") {
            getSystemService(InputMethodManager::class.java).showInputMethodPicker()
        }, lp(top = dp(10)))
        root.addView(c1, lp(bottom = dp(14)))

        val c2 = card()
        c2.addView(tv("Тема стекла", 17f, Color.WHITE, true), lp())
        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        Themes.all.forEachIndexed { i, t ->
            val g = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                orientation = GradientDrawable.Orientation.TL_BR
                colors = intArrayOf(t.c1, t.c2)
            }
            swatches.add(g)
            val v = View(this).apply {
                background = g
                setOnClickListener { prefs.edit().putInt(P.ACCENT, i).apply(); refreshAccents() }
            }
            row.addView(v, LinearLayout.LayoutParams(dp(46), dp(46)).apply { marginEnd = dp(14) })
        }
        c2.addView(row, lp(top = dp(14)))
        root.addView(c2, lp(bottom = dp(14)))

        val c3 = card()
        c3.addView(tv("Эффекты", 17f, Color.WHITE, true), lp())
        c3.addView(switch("Вибрация", P.HAPTIC, true), lp(top = dp(6)))
        c3.addView(switch("Звук клавиш", P.SOUND, false), lp(top = dp(6)))
        c3.addView(switch("Свечение клавиш", P.GLOW, true), lp(top = dp(6)))
        c3.addView(switch("Живой фон «аврора»", P.LIVE, true), lp(top = dp(6)))
        c3.addView(switch("Размытие фона (Android 12+)", P.BLUR, true), lp(top = dp(6)))
        root.addView(c3, lp(bottom = dp(14)))

        val c4 = card()
        c4.addView(tv("Высота клавиатуры", 17f, Color.WHITE, true), lp())
        c4.addView(SeekBar(this).apply {
            max = 50
            progress = ((prefs.getFloat(P.HEIGHT, 1f) - 0.8f) * 100).toInt().coerceIn(0, 50)
            setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(s: SeekBar?, p: Int, u: Boolean) {
                    prefs.edit().putFloat(P.HEIGHT, (80 + p) / 100f).apply()
                }
                override fun onStartTrackingTouch(s: SeekBar?) {}
                override fun onStopTrackingTouch(s: SeekBar?) {}
            })
        }, lp(top = dp(10)))
        root.addView(c4, lp(bottom = dp(18)))

        root.addView(tv("Жесты: свайп по пробелу — курсор · двойной пробел — точка · " +
                "долгое нажатие на букву — доп. символы · долгое нажатие на глобус — выбор " +
                "клавиатуры · двойной тап по Shift — Caps Lock.", 13f, 0xFF8A93B8.toInt()), lp(bottom = dp(10)))
        root.addView(tv("Настоящее размытие фона работает на Android 12+, если оно включено " +
                "производителем устройства. Иначе используется плотное стекло.", 13f, 0xFF8A93B8.toInt()), lp())
    }

    override fun onResume() { super.onResume(); refreshAccents(); refreshStatus() }

    private fun refreshAccents() {
        val sel = prefs.getInt(P.ACCENT, 0).coerceIn(0, Themes.all.size - 1)
        swatches.forEachIndexed { i, g ->
            g.setStroke(if (i == sel) dp(3) else dp(1), if (i == sel) Color.WHITE else 0x33FFFFFF)
        }
        val t = Themes.all[sel]
        buttons.forEach { it.colors = intArrayOf(t.c1, t.c2) }
    }

    private fun refreshStatus() {
        val imm = getSystemService(InputMethodManager::class.java)
        val enabled = imm.enabledInputMethodList.any { it.packageName == packageName }
        val def = Settings.Secure.getString(contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD) ?: ""
        val active = def.startsWith("$packageName/")
        status.text = when {
            active -> "Клавиатура активна — можно печатать"
            enabled -> "Клавиатура включена, но не выбрана. Нажмите кнопку 2."
            else -> "Клавиатура не включена. Нажмите кнопку 1 и активируйте тумблер."
        }
        status.setTextColor(if (active) 0xFF34D399.toInt() else 0xFFE8EAF6.toInt())
    }

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun lp(top: Int = 0, bottom: Int = 0) =
        LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT).apply { topMargin = top; bottomMargin = bottom }

    private fun tv(s: String, size: Float, color: Int, bold: Boolean = false) =
        TextView(this).apply {
            text = s; textSize = size; setTextColor(color)
            if (bold) typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
        }

    private fun card() = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        setPadding(dp(18), dp(18), dp(18), dp(18))
        background = GradientDrawable().apply {
            cornerRadius = dp(24).toFloat()
            setColor(0x14FFFFFF)
            setStroke(dp(1), 0x24FFFFFF)
        }
    }

    private fun btn(text: String, onClick: () -> Unit): Button {
        val t = Themes.all[prefs.getInt(P.ACCENT, 0).coerceIn(0, Themes.all.size - 1)]
        val g = GradientDrawable().apply {
            cornerRadius = dp(14).toFloat()
            orientation = GradientDrawable.Orientation.LEFT_RIGHT
            colors = intArrayOf(t.c1, t.c2)
        }
        buttons.add(g)
        return Button(this).apply {
            this.text = text; textSize = 15f; setTextColor(Color.WHITE)
            isAllCaps = false; background = g; stateListAnimator = null
            setOnClickListener { onClick() }
        }
    }

    private fun switch(title: String, key: String, def: Boolean) = Switch(this).apply {
        text = title; textSize = 15f
        setTextColor(0xFFE8EAF6.toInt())
        isChecked = prefs.getBoolean(key, def)
        setOnCheckedChangeListener { _, v -> prefs.edit().putBoolean(key, v).apply() }
    }
}
