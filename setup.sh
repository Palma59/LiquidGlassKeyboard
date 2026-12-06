#!/usr/bin/env bash
set -e
P=app/src/main/java/com/liquidglass/keyboard
mkdir -p "$P" app/src/main/res/xml app/src/main/res/values app/src/main/res/drawable

cat > .gitignore <<'EOF'
build/
.gradle/
local.properties
*.iml
EOF

cat > settings.gradle.kts <<'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "LiquidGlassKeyboard"
include(":app")
EOF

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2560m -Dfile.encoding=UTF-8
android.useAndroidX=true
EOF

cat > app/build.gradle.kts <<'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.liquidglass.keyboard"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.liquidglass.keyboard"
        minSdk = 24
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.VIBRATE" />
    <application
        android:label="@string/app_name"
        android:icon="@drawable/ic_launcher"
        android:theme="@style/Theme.Liquid"
        android:allowBackup="true"
        android:supportsRtl="true">
        <activity android:name=".SettingsActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <service
            android:name=".LiquidIME"
            android:label="@string/ime_name"
            android:permission="android.permission.BIND_INPUT_METHOD"
            android:exported="true">
            <intent-filter>
                <action android:name="android.view.InputMethod" />
            </intent-filter>
            <meta-data android:name="android.view.im" android:resource="@xml/method" />
        </service>
    </application>
</manifest>
EOF

cat > app/src/main/res/xml/method.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<input-method xmlns:android="http://schemas.android.com/apk/res/android"
    android:settingsActivity="com.liquidglass.keyboard.SettingsActivity"
    android:supportsSwitchingToNextInputMethod="true">
    <subtype android:label="@string/subtype_en"
        android:imeSubtypeLocale="en_US" android:imeSubtypeMode="keyboard" />
    <subtype android:label="@string/subtype_ru"
        android:imeSubtypeLocale="ru_RU" android:imeSubtypeMode="keyboard" />
</input-method>
EOF

cat > app/src/main/res/values/strings.xml <<'EOF'
<resources>
    <string name="app_name">Liquid Glass Keyboard</string>
    <string name="ime_name">Liquid Glass Keyboard</string>
    <string name="subtype_en">English</string>
    <string name="subtype_ru">Русский</string>
</resources>
EOF

cat > app/src/main/res/values/themes.xml <<'EOF'
<resources>
    <style name="Theme.Liquid" parent="android:Theme.Material.NoActionBar">
        <item name="android:windowBackground">@drawable/bg_settings</item>
        <item name="android:colorAccent">#8B5CF6</item>
        <item name="android:statusBarColor">#070A14</item>
        <item name="android:navigationBarColor">#070A14</item>
        <item name="android:windowLightStatusBar">false</item>
    </style>
</resources>
EOF

cat > app/src/main/res/drawable/bg_settings.xml <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="270" android:startColor="#171D33" android:endColor="#070A14" />
</shape>
EOF

cat > app/src/main/res/drawable/ic_launcher.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="48dp" android:height="48dp"
    android:viewportWidth="48" android:viewportHeight="48">
    <path android:fillColor="#7C5CF6"
        android:pathData="M14,2L34,2A12,12 0 0 1 46,14L46,34A12,12 0 0 1 34,46L14,46A12,12 0 0 1 2,34L2,14A12,12 0 0 1 14,2Z"/>
    <path android:fillColor="#E6FFFFFF"
        android:pathData="M10,14h7v7h-7z M20.5,14h7v7h-7z M31,14h7v7h-7z M14,24h7v7h-7z M27,24h7v7h-7z M14,34h20v4h-20z"/>
</vector>
EOF

vec() {
cat > "app/src/main/res/drawable/$1.xml" <<EOF
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFFFF" android:pathData="$2"/>
</vector>
EOF
}

vec ic_shift 'M12,4L4,12h4v8h8v-8h4L12,4z'
vec ic_enter 'M19,7v4H5.83l3.58,-3.59L8,6l-6,6 6,6 1.41,-1.41L5.83,13H21V7z'
vec ic_send 'M2.01,21L23,12 2.01,3 2,10l15,2 -15,2z'
vec ic_check 'M9,16.17L4.83,12l-1.42,1.41L9,19 21,7l-1.41,-1.41z'
vec ic_arrow_forward 'M12,4l-1.41,1.41L16.17,11H4v2h12.17l-5.58,5.59L12,20l8,-8z'
vec ic_backspace 'M22,3H7c-0.69,0 -1.23,0.35 -1.59,0.88L0,12l5.41,8.11c0.36,0.53 0.9,0.89 1.59,0.89h15c1.1,0 2,-0.9 2,-2V5c0,-1.1 -0.9,-2 -2,-2zM19,15.59L17.59,17 14,13.41 10.41,17 9,15.59 12.59,12 9,8.41 10.41,7 14,10.59 17.59,7 19,8.41 15.41,12 19,15.59z'
vec ic_search 'M15.5,14h-0.79l-0.28,-0.27C15.41,12.59 16,11.11 16,9.5 16,5.91 13.09,3 9.5,3S3,5.91 3,9.5 5.91,16 9.5,16c1.61,0 3.09,-0.59 4.23,-1.57l0.27,0.28v0.79l5,4.99L20.49,19l-4.99,-5zM9.5,14C7.01,14 5,11.99 5,9.5S7.01,5 9.5,5 14,7.01 14,9.5 11.99,14 9.5,14z'
vec ic_emoji 'M11.99,2C6.47,2 2,6.48 2,12s4.47,10 9.99,10C17.52,22 22,17.52 22,12S17.52,2 11.99,2zM12,20c-4.42,0 -8,-3.58 -8,-8s3.58,-8 8,-8 8,3.58 8,8 -3.58,8 -8,8zM15.5,11c0.83,0 1.5,-0.67 1.5,-1.5S16.33,8 15.5,8 14,8.67 14,9.5s0.67,1.5 1.5,1.5zM8.5,11c0.83,0 1.5,-0.67 1.5,-1.5S9.33,8 8.5,8 7,8.67 7,9.5 7.67,11 8.5,11zM12,17.5c2.33,0 4.31,-1.46 5.11,-3.5H6.89c0.8,2.04 2.78,3.5 5.11,3.5z'
vec ic_globe 'M11.99,2C6.47,2 2,6.48 2,12s4.47,10 9.99,10C17.52,22 22,17.52 22,12S17.52,2 11.99,2zM18.92,8h-2.95c-0.32,-1.25 -0.78,-2.45 -1.38,-3.56 1.84,0.63 3.37,1.91 4.33,3.56zM12,4.04c0.83,1.2 1.48,2.53 1.91,3.96h-3.82c0.43,-1.43 1.08,-2.76 1.91,-3.96zM4.26,14C4.1,13.36 4,12.69 4,12s0.1,-1.36 0.26,-2h3.38c-0.08,0.66 -0.14,1.32 -0.14,2 0,0.68 0.06,1.34 0.14,2H4.26zM5.08,16h2.95c0.32,1.25 0.78,2.45 1.38,3.56 -1.84,-0.63 -3.37,-1.9 -4.33,-3.56zM8.03,8H5.08c0.96,-1.66 2.49,-2.93 4.33,-3.56C8.81,5.55 8.35,6.75 8.03,8zM12,19.96c-0.83,-1.2 -1.48,-2.53 -1.91,-3.96h3.82c-0.43,1.43 -1.08,2.76 -1.91,3.96zM14.34,14H9.66c-0.09,-0.66 -0.16,-1.32 -0.16,-2 0,-0.68 0.07,-1.35 0.16,-2h4.68c0.09,0.65 0.16,1.32 0.16,2 0,0.68 -0.07,1.34 -0.16,2zM14.59,19.56c0.6,-1.11 1.06,-2.31 1.38,-3.56h2.95c-0.96,1.65 -2.49,2.93 -4.33,3.56zM16.36,14c0.08,-0.66 0.14,-1.32 0.14,-2 0,-0.68 -0.06,-1.34 -0.14,-2h3.38c0.16,0.64 0.26,1.31 0.26,2s-0.1,1.36 -0.26,2h-3.38z'

cat > "$P/Prefs.kt" <<'EOF'
package com.liquidglass.keyboard

object P {
    const val FILE = "lgk_prefs"
    const val ACCENT = "accent"
    const val HAPTIC = "haptic"
    const val SOUND = "sound"
    const val GLOW = "glow"
    const val LIVE = "live"
    const val BLUR = "blur"
    const val HEIGHT = "height"
    const val LANG = "lang"
}
EOF

cat > "$P/Themes.kt" <<'EOF'
package com.liquidglass.keyboard

data class GlassTheme(val name: String, val c1: Int, val c2: Int)

object Themes {
    val all = listOf(
        GlassTheme("Аврора",  0xFF8B5CF6.toInt(), 0xFF38BDF8.toInt()),
        GlassTheme("Закат",   0xFFFB7185.toInt(), 0xFFF59E0B.toInt()),
        GlassTheme("Изумруд", 0xFF34D399.toInt(), 0xFF22D3EE.toInt()),
        GlassTheme("Неон",    0xFFF472B6.toInt(), 0xFF818CF8.toInt())
    )
}
EOF

cat > "$P/Layouts.kt" <<'EOF'
package com.liquidglass.keyboard

import android.graphics.RectF
import com.liquidglass.keyboard.GlassKeyboardView.Companion.ABC
import com.liquidglass.keyboard.GlassKeyboardView.Companion.DEL
import com.liquidglass.keyboard.GlassKeyboardView.Companion.EMOJI
import com.liquidglass.keyboard.GlassKeyboardView.Companion.ENTER
import com.liquidglass.keyboard.GlassKeyboardView.Companion.LANG
import com.liquidglass.keyboard.GlassKeyboardView.Companion.MORE
import com.liquidglass.keyboard.GlassKeyboardView.Companion.SHIFT
import com.liquidglass.keyboard.GlassKeyboardView.Companion.SPACE
import com.liquidglass.keyboard.GlassKeyboardView.Companion.SYM

class K(
    val label: String,
    val code: Int = 0,
    val w: Float = 1f,
    val icon: Int = 0,
    val pop: List<String> = emptyList(),
    val accent: Boolean = false,
    val small: Boolean = false
) {
    val rect = RectF()
    var press = 0f
    var target = 0f
    val isLetter get() = code == 0 && label.length == 1 && label[0].isLetter()
}

class Row(val keys: List<K>, val indent: Float = 0f)

object Layouts {

    private val periodPop = listOf(",", "?", "!", ";", ":", "…", "-")
    private val commaPop = listOf("'", "\"", "«", "»", "„")

    private val enPop = mapOf(
        "q" to listOf("1"), "w" to listOf("2"),
        "e" to listOf("3", "è", "é", "ê", "ë"), "r" to listOf("4"),
        "t" to listOf("5", "þ"), "y" to listOf("6", "ý"),
        "u" to listOf("7", "ù", "ú", "û", "ü"), "i" to listOf("8", "ì", "í", "î", "ï"),
        "o" to listOf("9", "ò", "ó", "ô", "ö", "õ", "ø"), "p" to listOf("0"),
        "a" to listOf("à", "á", "â", "ä", "æ", "ã", "å"), "s" to listOf("ß", "ś", "š"),
        "d" to listOf("ð", "ď"), "g" to listOf("ğ"), "l" to listOf("ł"),
        "z" to listOf("ž", "ź", "ż"), "c" to listOf("ç", "ć", "č"),
        "n" to listOf("ñ", "ń"), "x" to listOf("×")
    )

    private val ruPop = mapOf(
        "й" to listOf("1"), "ц" to listOf("2"), "у" to listOf("3", "ў"),
        "к" to listOf("4"), "е" to listOf("5", "ё"), "н" to listOf("6"),
        "г" to listOf("7", "ґ"), "ш" to listOf("8"), "щ" to listOf("9"),
        "з" to listOf("0", "₽"), "х" to listOf("×"),
        "ь" to listOf("ъ"), "э" to listOf("€")
    )

    private val emojiRows = listOf(
        listOf("😀", "😂", "😅", "😊", "😍", "🥰", "😘", "😎"),
        listOf("🤔", "🙃", "😴", "😭", "😡", "🤯", "🥳", "😇"),
        listOf("👍", "👎", "👏", "🙏", "💪", "🤝", "✌", "🤞"),
        listOf("❤", "🧡", "💛", "💚", "💙", "💜", "🖤", "💔"),
        listOf("🔥", "✨", "⭐", "🎉", "💯", "🙈", "🌚", "☀")
    )

    fun rows(page: Int, lang: Int, enterIcon: Int): List<Row> = when (page) {
        1 -> sym(false, lang, enterIcon)
        2 -> sym(true, lang, enterIcon)
        3 -> emoji(lang, enterIcon)
        else -> if (lang == 0) en(enterIcon) else ru(enterIcon)
    }

    private fun letters(chars: String, pops: Map<String, List<String>>) =
        chars.map { val s = it.toString(); K(s, pop = pops[s] ?: emptyList()) }

    private fun row(chars: String, pops: Map<String, List<String>>, indent: Float = 0f) =
        Row(letters(chars, pops), indent)

    private fun space(lang: Int, w: Float = 4f) =
        K(if (lang == 0) "English" else "Русский", code = SPACE, w = w, small = true)

    private fun enter(icon: Int) = K("", code = ENTER, w = 1.5f, icon = icon, accent = true)
    private fun del(w: Float = 1.5f) = K("", code = DEL, w = w, icon = R.drawable.ic_backspace)
    private fun shift(w: Float = 1.5f) = K("", code = SHIFT, w = w, icon = R.drawable.ic_shift)

    private fun en(e: Int) = listOf(
        row("qwertyuiop", enPop),
        row("asdfghjkl", enPop, 0.5f),
        Row(listOf(shift()) + letters("zxcvbnm", enPop) + del()),
        Row(listOf(
            K("?123", code = SYM, w = 1.5f, small = true),
            K("", code = EMOJI, w = 1f, icon = R.drawable.ic_emoji),
            K("", code = LANG, w = 1f, icon = R.drawable.ic_globe),
            space(0),
            K(".", pop = periodPop),
            enter(e)
        ))
    )

    private fun ru(e: Int) = listOf(
        row("йцукенгшщзх", ruPop),
        row("фывапролджэ", ruPop),
        Row(listOf(shift(1f)) + letters("ячсмитьбю", ruPop) + del(1f)),
        Row(listOf(
            K("?123", code = SYM, w = 1.5f, small = true),
            K("", code = EMOJI, w = 1f, icon = R.drawable.ic_emoji),
            K("", code = LANG, w = 1f, icon = R.drawable.ic_globe),
            space(1),
            K(".", pop = periodPop),
            enter(e)
        ))
    )

    private fun sym(second: Boolean, lang: Int, e: Int): List<Row> {
        val r1 = if (!second) row("1234567890", emptyMap()) else row("~`|•√π÷×¶§", emptyMap())
        val r2 = if (!second) row("@#₽\$&_+-()", emptyMap()) else row("£¢€°^¬±{}=", emptyMap())
        val first = if (!second) K("=\\<", code = MORE, w = 1.5f, small = true)
                    else K("?123", code = SYM, w = 1.5f, small = true)
        val rest = if (!second) "*\"':;!?" else "\\<>[]«»"
        return listOf(
            r1, r2,
            Row(listOf(first) + letters(rest, emptyMap()) + del()),
            Row(listOf(
                K("ABC", code = ABC, w = 1.5f, small = true),
                K("", code = EMOJI, w = 1f, icon = R.drawable.ic_emoji),
                K(",", pop = commaPop),
                space(lang),
                K(".", pop = periodPop),
                enter(e)
            ))
        )
    }

    private fun emoji(lang: Int, e: Int): List<Row> =
        emojiRows.map { r -> Row(r.map { K(it) }) } + listOf(
            Row(listOf(
                K("ABC", code = ABC, w = 1.6f, small = true),
                space(lang, 5.4f),
                del(),
                enter(e)
            ))
        )
}
EOF

cat > "$P/LiquidIME.kt" <<'EOF'
package com.liquidglass.keyboard

import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.inputmethodservice.InputMethodService
import android.os.SystemClock
import android.text.InputType
import android.text.TextUtils
import android.view.KeyEvent
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import android.view.inputmethod.InputMethodManager
import com.liquidglass.keyboard.GlassKeyboardView.Companion.DEL
import com.liquidglass.keyboard.GlassKeyboardView.Companion.ENTER
import com.liquidglass.keyboard.GlassKeyboardView.Companion.LANG_PICK
import kotlin.math.abs

class LiquidIME : InputMethodService() {

    private var keyboard: GlassKeyboardView? = null
    private var lastSpace = 0L

    override fun onCreateInputView(): View {
        window.window?.setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
        window.window?.navigationBarColor = Color.TRANSPARENT
        val v = GlassKeyboardView(this)
        v.onText = { t -> onText(t) }
        v.onSpecial = { c -> onSpecial(c) }
        v.onCursor = { steps -> moveCursor(steps) }
        keyboard = v
        return v
    }

    override fun onEvaluateFullscreenMode(): Boolean = false

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        val ei = info ?: return
        val action = ei.imeOptions and EditorInfo.IME_MASK_ACTION
        val multiline = ei.inputType and InputType.TYPE_MASK_CLASS == InputType.TYPE_CLASS_TEXT &&
                ei.inputType and InputType.TYPE_TEXT_FLAG_MULTI_LINE != 0
        val noAction = ei.imeOptions and EditorInfo.IME_FLAG_NO_ENTER_ACTION != 0
        val icon = when {
            multiline || noAction || action == EditorInfo.IME_ACTION_NONE -> R.drawable.ic_enter
            action == EditorInfo.IME_ACTION_SEARCH -> R.drawable.ic_search
            action == EditorInfo.IME_ACTION_SEND -> R.drawable.ic_send
            action == EditorInfo.IME_ACTION_DONE -> R.drawable.ic_check
            action == EditorInfo.IME_ACTION_GO || action == EditorInfo.IME_ACTION_NEXT -> R.drawable.ic_arrow_forward
            else -> R.drawable.ic_enter
        }
        keyboard?.setEnterIcon(icon)
        currentInputConnection?.let { autoCaps(it) }
    }

    private fun onText(t: String) {
        val ic = currentInputConnection ?: return
        if (t == " ") {
            val now = SystemClock.uptimeMillis()
            val before = ic.getTextBeforeCursor(2, 0)
            if (now - lastSpace < 320 && before != null && before.length == 2 &&
                before[1] == ' ' && before[0] != ' ' && before[0] != '\n') {
                ic.deleteSurroundingText(1, 0)
                ic.commitText(". ", 1)
                lastSpace = 0
                autoCaps(ic)
                return
            }
            lastSpace = now
        }
        ic.commitText(t, 1)
        if (t == "." || t == "!" || t == "?" || t == "\n") autoCaps(ic)
    }

    private fun autoCaps(ic: InputConnection) {
        if (ic.getCursorCapsMode(TextUtils.CAP_MODE_SENTENCES) != 0) keyboard?.setShiftIfOff()
    }

    private fun onSpecial(code: Int) {
        val ic = currentInputConnection ?: return
        when (code) {
            DEL -> {
                val sel = ic.getSelectedText(0)
                if (!sel.isNullOrEmpty()) ic.commitText("", 1)
                else sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL)
            }
            ENTER -> {
                val ei = currentInputEditorInfo
                val action = ei?.imeOptions?.and(EditorInfo.IME_MASK_ACTION) ?: EditorInfo.IME_ACTION_NONE
                val noAction = ei == null || ei.imeOptions and EditorInfo.IME_FLAG_NO_ENTER_ACTION != 0
                val multiline = ei != null &&
                        ei.inputType and InputType.TYPE_MASK_CLASS == InputType.TYPE_CLASS_TEXT &&
                        ei.inputType and InputType.TYPE_TEXT_FLAG_MULTI_LINE != 0
                if (action == EditorInfo.IME_ACTION_NONE || noAction || multiline)
                    sendDownUpKeyEvents(KeyEvent.KEYCODE_ENTER)
                else ic.performEditorAction(action)
                autoCaps(ic)
            }
            LANG_PICK -> getSystemService(InputMethodManager::class.java).showInputMethodPicker()
        }
    }

    private fun moveCursor(steps: Int) {
        repeat(abs(steps)) {
            sendDownUpKeyEvents(
                if (steps > 0) KeyEvent.KEYCODE_DPAD_RIGHT else KeyEvent.KEYCODE_DPAD_LEFT)
        }
    }
}
EOF

cat > "$P/GlassKeyboardView.kt" <<'EOF'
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
import android.view.inputmethod.InputMethodService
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
        } catch (_: Exception) {}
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
EOF

cat > "$P/SettingsActivity.kt" <<'EOF'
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
EOF

echo "Project generated OK"
