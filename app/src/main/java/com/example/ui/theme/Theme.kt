package com.example.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

private val JinawiLightColorScheme = lightColorScheme(
    primary = EmeraldPrimary,
    onPrimary = Color.White,
    primaryContainer = MintContainer,
    onPrimaryContainer = EmeraldDark,
    secondary = LeafSecondary,
    onSecondary = Color.White,
    secondaryContainer = LimePastel,
    onSecondaryContainer = InkPrimary,
    tertiary = GoldTertiary,
    onTertiary = InkPrimary,
    tertiaryContainer = GoldContainer,
    onTertiaryContainer = Color(0xFF5A4000),
    background = CreamBackground,
    onBackground = InkPrimary,
    surface = PureCard,
    onSurface = InkPrimary,
    surfaceVariant = SageSurface,
    onSurfaceVariant = InkSecondary,
    outline = CardStrokeLight,
    outlineVariant = Color(0xFFEFF3E8),
    error = CoralError,
    onError = Color.White,
    errorContainer = CoralContainer,
    onErrorContainer = Color(0xFF8C1D18)
)

private val JinawiDarkColorScheme = darkColorScheme(
    primary = DarkPrimary,
    onPrimary = Color(0xFF062112),
    primaryContainer = DarkPrimaryContainer,
    onPrimaryContainer = Color(0xFFBDF2CF),
    secondary = DarkSecondary,
    onSecondary = Color(0xFF102405),
    secondaryContainer = Color(0xFF213C1B),
    onSecondaryContainer = DarkInkPrimary,
    tertiary = DarkTertiary,
    onTertiary = Color(0xFF332300),
    tertiaryContainer = Color(0xFF47360A),
    onTertiaryContainer = Color(0xFFFFE59E),
    background = DarkBackground,
    onBackground = DarkInkPrimary,
    surface = DarkSurface,
    onSurface = DarkInkPrimary,
    surfaceVariant = DarkSurfaceVariant,
    onSurfaceVariant = DarkInkSecondary,
    outline = DarkStroke,
    outlineVariant = Color(0xFF20362B),
    error = DarkError,
    onError = Color(0xFF3B0907),
    errorContainer = DarkErrorContainer,
    onErrorContainer = Color(0xFFFFB4AB)
)

val JinawiShapes = Shapes(
    small = RoundedCornerShape(12.dp),
    medium = RoundedCornerShape(18.dp),
    large = RoundedCornerShape(24.dp),
    extraLarge = RoundedCornerShape(30.dp)
)

@Composable
fun JinawiTheme(
    darkTheme: Boolean = false,
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) JinawiDarkColorScheme else JinawiLightColorScheme
    MaterialTheme(
        colorScheme = colorScheme,
        typography = JinawiTypography,
        shapes = JinawiShapes,
        content = content
    )
}
