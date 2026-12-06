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
