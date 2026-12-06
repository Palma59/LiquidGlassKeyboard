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
