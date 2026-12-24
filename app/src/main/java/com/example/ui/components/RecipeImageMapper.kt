package com.example.ui.components

import androidx.annotation.DrawableRes
import com.example.R
import com.example.domain.Recipe

@DrawableRes
fun recipeImageRes(recipe: Recipe): Int {
    val name = recipe.menuName.lowercase()
    return when {
        name.contains("rendang") || name.contains("sapi") -> R.drawable.img_menu_rendang
        name.contains("geprek") || name.contains("pedas") || name.contains("penyet") -> R.drawable.img_menu_geprek
        name.contains("ayam") || name.contains("nasi") || name.contains("goreng") -> R.drawable.img_menu_ayam_goreng
        else -> when (kotlin.math.abs(recipe.id.hashCode()) % 3) {
            0 -> R.drawable.img_menu_ayam_goreng
            1 -> R.drawable.img_menu_rendang
            else -> R.drawable.img_menu_geprek
        }
    }
}
