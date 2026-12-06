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
