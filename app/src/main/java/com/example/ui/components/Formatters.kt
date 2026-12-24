package com.example.ui.components

import java.text.NumberFormat
import java.util.Locale
import kotlin.math.roundToInt

private val idLocale = Locale("id", "ID")

fun formatRupiah(amount: Long): String {
    val formatter = NumberFormat.getNumberInstance(idLocale)
    return "Rp${formatter.format(amount)}"
}

fun formatKg(kg: Double): String =
    if (kg % 1.0 == 0.0) "${kg.toInt()} kg" else "${"%.1f".format(idLocale, kg)} kg"

fun formatHour(hour: Double): String {
    val h = hour.toInt()
    val m = ((hour - h) * 60).roundToInt()
    return "%02d.%02d".format(h, m)
}

fun formatPercent(ratio: Double): String = "${"%.1f".format(idLocale, ratio * 100)}%"
