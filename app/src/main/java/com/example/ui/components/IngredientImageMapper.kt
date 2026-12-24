package com.example.ui.components

import com.example.R

fun ingredientImageRes(ingredientKey: String): Int {
    return when (ingredientKey.lowercase()) {
        "cabai_rawit" -> R.drawable.img_ing_cabai_rawit
        "cabai_keriting" -> R.drawable.img_ing_cabai_keriting
        "sawi_hijau" -> R.drawable.img_ing_sawi_hijau
        "ayam" -> R.drawable.img_ing_ayam_potong
        "daging_sapi" -> R.drawable.img_ing_daging_sapi
        "telur_ayam" -> R.drawable.img_ing_telur_ayam
        "beras" -> R.drawable.img_ing_beras_medium
        "minyak_goreng" -> R.drawable.img_ing_minyak_goreng
        "bawang_merah" -> R.drawable.img_ing_bawang_merah
        "kemasan_box" -> R.drawable.img_ing_kemasan_box
        else -> R.drawable.img_ing_sawi_hijau
    }
}
