package com.example.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.domain.IngredientCategory

@Composable
fun CategoryIllustration(
    category: IngredientCategory,
    modifier: Modifier = Modifier,
    size: Dp = 56.dp
) {
    val primaryColor = MaterialTheme.colorScheme.primary
    Canvas(modifier = modifier.size(size)) {
        val w = this.size.width
        val h = this.size.height

        when (category) {
            IngredientCategory.SAYUR -> {
                // Soft shadow
                drawOval(Color(0x18000000), Offset(w * 0.16f, h * 0.80f), Size(w * 0.68f, h * 0.12f))
                // Left leaf
                val leftLeaf = Path().apply {
                    moveTo(w * 0.42f, h * 0.80f)
                    cubicTo(w * 0.08f, h * 0.68f, w * 0.08f, h * 0.28f, w * 0.42f, h * 0.18f)
                    cubicTo(w * 0.56f, h * 0.34f, w * 0.54f, h * 0.62f, w * 0.42f, h * 0.80f)
                    close()
                }
                drawPath(leftLeaf, Brush.verticalGradient(listOf(Color(0xFF91D84C), Color(0xFF3E9C32))))
                // Right leaf
                val rightLeaf = Path().apply {
                    moveTo(w * 0.48f, h * 0.82f)
                    cubicTo(w * 0.46f, h * 0.42f, w * 0.68f, h * 0.16f, w * 0.88f, h * 0.26f)
                    cubicTo(w * 0.94f, h * 0.56f, w * 0.72f, h * 0.78f, w * 0.48f, h * 0.82f)
                    close()
                }
                drawPath(rightLeaf, Brush.verticalGradient(listOf(Color(0xFFA7E85B), Color(0xFF4CAF3B))))
                // Stems
                drawLine(Color(0xFFDCF5B8), Offset(w * 0.40f, h * 0.76f), Offset(w * 0.32f, h * 0.34f), strokeWidth = w * 0.04f, cap = StrokeCap.Round)
                drawLine(Color(0xFFDCF5B8), Offset(w * 0.54f, h * 0.78f), Offset(w * 0.74f, h * 0.38f), strokeWidth = w * 0.04f, cap = StrokeCap.Round)
            }
            IngredientCategory.DAGING -> {
                drawOval(Color(0x18000000), Offset(w * 0.14f, h * 0.74f), Size(w * 0.72f, h * 0.14f))
                val steakOuter = Path().apply {
                    moveTo(w * 0.18f, h * 0.48f)
                    cubicTo(w * 0.14f, h * 0.24f, w * 0.58f, h * 0.12f, w * 0.82f, h * 0.34f)
                    cubicTo(w * 0.96f, h * 0.52f, w * 0.82f, h * 0.78f, w * 0.54f, h * 0.78f)
                    cubicTo(w * 0.26f, h * 0.78f, w * 0.20f, h * 0.64f, w * 0.18f, h * 0.48f)
                    close()
                }
                drawPath(steakOuter, Color(0xFFE54D46))
                val steakSide = Path().apply {
                    moveTo(w * 0.18f, h * 0.48f)
                    cubicTo(w * 0.20f, h * 0.64f, w * 0.26f, h * 0.78f, w * 0.54f, h * 0.78f)
                    cubicTo(w * 0.82f, h * 0.78f, w * 0.90f, h * 0.62f, w * 0.88f, h * 0.50f)
                    lineTo(w * 0.88f, h * 0.58f)
                    cubicTo(w * 0.86f, h * 0.74f, w * 0.76f, h * 0.84f, w * 0.52f, h * 0.84f)
                    cubicTo(w * 0.26f, h * 0.84f, w * 0.18f, h * 0.70f, w * 0.18f, h * 0.54f)
                    close()
                }
                drawPath(steakSide, Color(0xFFC23530))
                val inner = Path().apply {
                    moveTo(w * 0.28f, h * 0.48f)
                    cubicTo(w * 0.26f, h * 0.30f, w * 0.58f, h * 0.22f, w * 0.74f, h * 0.38f)
                    cubicTo(w * 0.84f, h * 0.50f, w * 0.72f, h * 0.68f, w * 0.52f, h * 0.68f)
                    cubicTo(w * 0.34f, h * 0.68f, w * 0.30f, h * 0.58f, w * 0.28f, h * 0.48f)
                    close()
                }
                drawPath(inner, Color(0xFFFF8F85), style = Stroke(width = w * 0.06f))
                drawCircle(Color(0xFFFFF4EF), radius = w * 0.08f, center = Offset(w * 0.46f, h * 0.46f))
            }
            IngredientCategory.TELUR -> {
                drawOval(Color(0x18000000), Offset(w * 0.14f, h * 0.76f), Size(w * 0.72f, h * 0.13f))
                // Back egg
                drawOval(
                    brush = Brush.radialGradient(
                        listOf(Color(0xFFFFE5B8), Color(0xFFDFAD6B)),
                        center = Offset(w * 0.58f, h * 0.34f),
                        radius = w * 0.36f
                    ),
                    topLeft = Offset(w * 0.42f, h * 0.18f),
                    size = Size(w * 0.42f, h * 0.56f)
                )
                // Front egg
                drawOval(
                    brush = Brush.radialGradient(
                        listOf(Color(0xFFFFF0D2), Color(0xFFE8BC7B)),
                        center = Offset(w * 0.34f, h * 0.44f),
                        radius = w * 0.38f
                    ),
                    topLeft = Offset(w * 0.16f, h * 0.28f),
                    size = Size(w * 0.44f, h * 0.54f)
                )
            }
            IngredientCategory.BERAS -> {
                drawOval(Color(0x18000000), Offset(w * 0.18f, h * 0.80f), Size(w * 0.64f, h * 0.12f))
                // White rice mound
                drawOval(Color(0xFFFFFCF0), Offset(w * 0.28f, h * 0.14f), Size(w * 0.44f, h * 0.24f))
                // Sack body
                val sack = Path().apply {
                    moveTo(w * 0.28f, h * 0.28f)
                    quadraticTo(w * 0.12f, h * 0.58f, w * 0.22f, h * 0.82f)
                    quadraticTo(w * 0.50f, h * 0.90f, w * 0.78f, h * 0.82f)
                    quadraticTo(w * 0.88f, h * 0.58f, w * 0.72f, h * 0.28f)
                    close()
                }
                drawPath(sack, Brush.verticalGradient(listOf(Color(0xFFF3CF88), Color(0xFFD5A550))))
                // Folded collar
                drawRoundRect(
                    color = Color(0xFFE6BE72),
                    topLeft = Offset(w * 0.24f, h * 0.24f),
                    size = Size(w * 0.52f, h * 0.12f),
                    cornerRadius = CornerRadius(w * 0.06f, w * 0.06f)
                )
                // Grains accent
                drawCircle(Color(0xFFE7DFCB), w * 0.025f, Offset(w * 0.42f, h * 0.20f))
                drawCircle(Color(0xFFE7DFCB), w * 0.025f, Offset(w * 0.55f, h * 0.18f))
                drawCircle(Color(0xFFE7DFCB), w * 0.022f, Offset(w * 0.49f, h * 0.22f))
            }
            IngredientCategory.MINYAK -> {
                drawOval(Color(0x18000000), Offset(w * 0.24f, h * 0.82f), Size(w * 0.52f, h * 0.10f))
                // Cap
                drawRoundRect(Color(0xFF4CAF50), Offset(w * 0.39f, h * 0.08f), Size(w * 0.22f, h * 0.10f), CornerRadius(w * 0.04f))
                // Neck
                drawRoundRect(Color(0xFFFFE57F), Offset(w * 0.38f, h * 0.18f), Size(w * 0.24f, h * 0.12f), CornerRadius(w * 0.04f))
                // Bottle body
                drawRoundRect(
                    brush = Brush.horizontalGradient(listOf(Color(0xFFFFE042), Color(0xFFF4B41A))),
                    topLeft = Offset(w * 0.26f, h * 0.28f),
                    size = Size(w * 0.48f, h * 0.56f),
                    cornerRadius = CornerRadius(w * 0.12f, w * 0.12f)
                )
                // Gloss highlight
                drawRoundRect(
                    color = Color(0x66FFFFFF),
                    topLeft = Offset(w * 0.32f, h * 0.34f),
                    size = Size(w * 0.09f, h * 0.40f),
                    cornerRadius = CornerRadius(w * 0.05f, w * 0.05f)
                )
                // Label band
                drawRoundRect(
                    color = Color(0xFFFFF7D1),
                    topLeft = Offset(w * 0.28f, h * 0.48f),
                    size = Size(w * 0.44f, h * 0.18f),
                    cornerRadius = CornerRadius(w * 0.04f, w * 0.04f)
                )
            }
            IngredientCategory.LAINNYA -> {
                drawCircle(primaryColor, radius = w * 0.085f, center = Offset(w * 0.24f, h * 0.50f))
                drawCircle(primaryColor, radius = w * 0.085f, center = Offset(w * 0.50f, h * 0.50f))
                drawCircle(primaryColor, radius = w * 0.085f, center = Offset(w * 0.76f, h * 0.50f))
            }
        }
    }
}

@Composable
fun BalanceScaleIllustration(modifier: Modifier = Modifier) {
    Canvas(modifier = modifier.size(64.dp)) {
        val w = size.width
        val h = size.height
        val mainGreen = Color(0xFF289C4E)
        val lightGreen = Color(0xFF66C96E)

        // Base
        drawRoundRect(mainGreen, Offset(w * 0.28f, h * 0.78f), Size(w * 0.44f, h * 0.12f), CornerRadius(w * 0.06f))
        // Pillar
        drawRoundRect(mainGreen, Offset(w * 0.45f, h * 0.18f), Size(w * 0.10f, h * 0.64f), CornerRadius(w * 0.04f))
        // Crossbar
        drawLine(lightGreen, Offset(w * 0.16f, h * 0.28f), Offset(w * 0.84f, h * 0.34f), strokeWidth = w * 0.06f, cap = StrokeCap.Round)
        // Left strings & pan
        drawLine(mainGreen, Offset(w * 0.16f, h * 0.28f), Offset(w * 0.08f, h * 0.58f), strokeWidth = w * 0.03f)
        drawLine(mainGreen, Offset(w * 0.16f, h * 0.28f), Offset(w * 0.26f, h * 0.58f), strokeWidth = w * 0.03f)
        drawArc(lightGreen, 0f, 180f, true, Offset(w * 0.04f, h * 0.48f), Size(w * 0.26f, h * 0.20f))
        // Right strings & pan
        drawLine(mainGreen, Offset(w * 0.84f, h * 0.34f), Offset(w * 0.74f, h * 0.64f), strokeWidth = w * 0.03f)
        drawLine(mainGreen, Offset(w * 0.84f, h * 0.34f), Offset(w * 0.92f, h * 0.64f), strokeWidth = w * 0.03f)
        drawArc(lightGreen, 0f, 180f, true, Offset(w * 0.70f, h * 0.54f), Size(w * 0.26f, h * 0.20f))
        // Pivot gem
        drawCircle(Color(0xFFF3B731), radius = w * 0.065f, center = Offset(w * 0.50f, h * 0.22f))
    }
}

@Composable
fun RisingBarsIllustration(modifier: Modifier = Modifier) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val heights = listOf(0.24f, 0.38f, 0.52f, 0.66f, 0.84f)
        val barWidth = w / 7.5f
        val gap = barWidth * 0.38f
        var x = w * 0.06f
        heights.forEachIndexed { idx, frac ->
            val bh = h * frac
            val top = h - bh
            val startColor = if (idx % 2 == 0) Color(0xFFB5E67A) else Color(0xFF66B951)
            val endColor = if (idx % 2 == 0) Color(0xFF72BA4A) else Color(0xFF287D3D)
            drawRoundRect(
                brush = Brush.verticalGradient(listOf(startColor, endColor), startY = top, endY = h),
                topLeft = Offset(x, top),
                size = Size(barWidth, bh),
                cornerRadius = CornerRadius(barWidth * 0.24f, barWidth * 0.24f)
            )
            x += barWidth + gap
        }
        // Curved arrow
        val arrowPath = Path().apply {
            moveTo(w * 0.08f, h * 0.66f)
            quadraticTo(w * 0.50f, h * 0.44f, w * 0.84f, h * 0.14f)
        }
        drawPath(arrowPath, color = Color(0xFF9EE067), style = Stroke(width = w * 0.055f, cap = StrokeCap.Round))
        val tip = Path().apply {
            moveTo(w * 0.88f, h * 0.09f)
            lineTo(w * 0.72f, h * 0.12f)
            lineTo(w * 0.84f, h * 0.26f)
            close()
        }
        drawPath(tip, color = Color(0xFF7AC94F))
    }
}
