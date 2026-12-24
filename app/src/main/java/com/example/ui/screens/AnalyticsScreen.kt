package com.example.ui.screens

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowForward
import androidx.compose.material.icons.rounded.ArrowUpward
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.BarChart
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.PieChart
import androidx.compose.material.icons.rounded.TrendingUp
import androidx.compose.material.icons.rounded.VerifiedUser
import androidx.compose.material.icons.rounded.Warning
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.R
import com.example.domain.AnalyticsRange
import com.example.ui.JinawiUiState
import com.example.ui.components.JinawiTopBar
import com.example.ui.theme.EmeraldDark
import com.example.ui.theme.EmeraldPrimary
import com.example.ui.theme.EmeraldSoft
import com.example.ui.theme.GoldTertiary
import com.example.ui.theme.LeafSecondary
import kotlin.math.cos
import kotlin.math.sin

@Composable
fun AnalyticsScreen(
    state: JinawiUiState,
    onSelectRange: (AnalyticsRange) -> Unit,
    onOpenAgentWorkflow: () -> Unit,
    onRequestAiRecommendation: () -> Unit,
    onOpenNotifications: () -> Unit,
    contentPadding: PaddingValues = PaddingValues()
) {
    val snapshot = state.analyticsSnapshot
    var selectedPointIdx by remember(snapshot.range, snapshot.peakIndex) {
        mutableIntStateOf(snapshot.peakIndex.coerceIn(0, (snapshot.trendPoints.size - 1).coerceAtLeast(0)))
    }

    val safePointIdx = selectedPointIdx.coerceIn(0, (snapshot.trendPoints.size - 1).coerceAtLeast(0))
    val selectedPoint = snapshot.trendPoints.getOrNull(safePointIdx)
    val selectedValueLabel = selectedPoint?.let { (_, v) ->
        if (v % 1f == 0f) "Rp${v.toInt()} jt" else "Rp${"%.1f".format(v).replace('.', ',')} jt"
    } ?: snapshot.peakLabel

    val estRevenueLabel = when (snapshot.range) {
        AnalyticsRange.DAYS_7 -> "Rp8,4 jt"
        AnalyticsRange.DAYS_30 -> "Rp34,2 jt"
        AnalyticsRange.MONTHS_3 -> "Rp98,5 jt"
        AnalyticsRange.YEAR_1 -> "Rp384 jt"
    }

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background),
        contentPadding = PaddingValues(
            top = contentPadding.calculateTopPadding(),
            bottom = contentPadding.calculateBottomPadding() + 48.dp
        ),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        item {
            JinawiTopBar(
                unreadCount = state.unreadCount,
                onNotificationClick = onOpenNotifications
            )
        }

        // Unified Segmented Range Filter Track (7 Hari / 30 Hari / 3 Bulan / 1 Tahun)
        item {
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp),
                shape = RoundedCornerShape(50),
                color = MaterialTheme.colorScheme.surface,
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.8f)),
                shadowElevation = 1.dp
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(4.dp),
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    AnalyticsRange.entries.forEach { range ->
                        val selected = state.selectedAnalyticsRange == range
                        Surface(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(50))
                                .clickable { onSelectRange(range) }
                                .testTag("analytics_range_${range.name}"),
                            shape = RoundedCornerShape(50),
                            color = if (selected) MaterialTheme.colorScheme.primary else Color.Transparent,
                            shadowElevation = if (selected) 2.dp else 0.dp
                        ) {
                            Box(
                                modifier = Modifier.padding(vertical = 9.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = range.label,
                                    style = MaterialTheme.typography.labelMedium.copy(
                                        fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
                                        fontSize = 11.5.sp
                                    ),
                                    color = if (selected) MaterialTheme.colorScheme.onPrimary
                                    else MaterialTheme.colorScheme.onSurfaceVariant,
                                    maxLines = 1
                                )
                            }
                        }
                    }
                }
            }
        }

        // Lush Deep-Emerald Gradient Profit Hero Card
        item {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp)
                    .clip(RoundedCornerShape(26.dp))
                    .background(
                        Brush.linearGradient(
                            colors = listOf(EmeraldDark, EmeraldPrimary, EmeraldSoft)
                        )
                    )
            ) {
                // Soft botanical ambient circles
                Canvas(modifier = Modifier.matchParentSize()) {
                    drawCircle(
                        color = Color.White.copy(alpha = 0.06f),
                        radius = size.height * 0.72f,
                        center = Offset(size.width * 0.92f, size.height * 0.14f)
                    )
                    drawCircle(
                        color = LeafSecondary.copy(alpha = 0.16f),
                        radius = size.height * 0.45f,
                        center = Offset(size.width * 0.08f, size.height * 1.05f)
                    )
                }

                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1.3f)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Box(
                                    modifier = Modifier
                                        .size(30.dp)
                                        .clip(CircleShape)
                                        .background(Color.White.copy(alpha = 0.18f)),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Icon(
                                        imageVector = Icons.Rounded.TrendingUp,
                                        contentDescription = null,
                                        tint = Color.White,
                                        modifier = Modifier.size(17.dp)
                                    )
                                }
                                Spacer(modifier = Modifier.width(8.dp))
                                Text(
                                    text = "Keuntungan ${snapshot.range.label}",
                                    style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Medium),
                                    color = Color.White.copy(alpha = 0.88f)
                                )
                            }
                            Spacer(modifier = Modifier.height(8.dp))
                            AnimatedContent(
                                targetState = snapshot.totalProfitLabel,
                                label = "profit_num"
                            ) { profitText ->
                                Text(
                                    text = profitText,
                                    style = MaterialTheme.typography.displaySmall.copy(
                                        fontWeight = FontWeight.ExtraBold,
                                        fontSize = 34.sp,
                                        letterSpacing = (-0.5).sp
                                    ),
                                    color = Color.White
                                )
                            }
                            Spacer(modifier = Modifier.height(8.dp))
                            Surface(
                                shape = RoundedCornerShape(50),
                                color = LeafSecondary.copy(alpha = 0.28f),
                                border = BorderStroke(1.dp, Color.White.copy(alpha = 0.22f))
                            ) {
                                Row(
                                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Icon(
                                        imageVector = Icons.Rounded.ArrowUpward,
                                        contentDescription = null,
                                        tint = Color(0xFFD9FF9E),
                                        modifier = Modifier.size(13.dp)
                                    )
                                    Spacer(modifier = Modifier.width(4.dp))
                                    Text(
                                        text = snapshot.growthLabel,
                                        style = MaterialTheme.typography.labelSmall.copy(
                                            fontWeight = FontWeight.Bold,
                                            fontSize = 10.5.sp
                                        ),
                                        color = Color(0xFFECFFCE),
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                }
                            }
                        }

                        Spacer(modifier = Modifier.width(8.dp))
                        HeroMiniBarsChart(
                            points = snapshot.trendPoints.map { it.second },
                            selectedIndex = safePointIdx,
                            modifier = Modifier
                                .weight(0.75f)
                                .height(88.dp)
                        )
                    }

                    // Frosted 2-stat footer inside hero
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(16.dp))
                            .background(Color.White.copy(alpha = 0.13f))
                            .padding(horizontal = 14.dp, vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = "Estimasi Omzet",
                                style = MaterialTheme.typography.labelSmall,
                                color = Color.White.copy(alpha = 0.78f)
                            )
                            Text(
                                text = estRevenueLabel,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = Color.White
                            )
                        }
                        Box(
                            modifier = Modifier
                                .width(1.dp)
                                .height(26.dp)
                                .background(Color.White.copy(alpha = 0.22f))
                        )
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .padding(start = 14.dp)
                        ) {
                            Text(
                                text = "Target Margin Min.",
                                style = MaterialTheme.typography.labelSmall,
                                color = Color.White.copy(alpha = 0.78f)
                            )
                            Text(
                                text = "${snapshot.targetMarginPct}% / porsi",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = Color(0xFFECFFCE)
                            )
                        }
                    }
                }
            }
        }

        // Interactive Tren Keuntungan Chart Card
        item {
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp),
                shape = RoundedCornerShape(24.dp),
                color = MaterialTheme.colorScheme.surface,
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.75f)),
                shadowElevation = 2.dp
            ) {
                Column(modifier = Modifier.padding(18.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(32.dp)
                                    .clip(RoundedCornerShape(10.dp))
                                    .background(MaterialTheme.colorScheme.primaryContainer),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.BarChart,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Column {
                                Text(
                                    text = "Tren Keuntungan",
                                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                                Text(
                                    text = "Ketuk label waktu di bawah",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                        Surface(
                            shape = RoundedCornerShape(50),
                            color = MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.75f),
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .clickable(onClick = onOpenAgentWorkflow)
                                .testTag("analytics_trend_detail")
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 11.dp, vertical = 6.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = "Detail",
                                    style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                                    color = MaterialTheme.colorScheme.primary
                                )
                                Spacer(modifier = Modifier.width(3.dp))
                                Icon(
                                    imageVector = Icons.AutoMirrored.Rounded.ArrowForward,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.size(14.dp)
                                )
                            }
                        }
                    }

                    Spacer(modifier = Modifier.height(12.dp))

                    // Selected Point Floating Readout Pill
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = selectedPoint?.first?.let { "Periode: $it" } ?: "",
                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Surface(
                            shape = RoundedCornerShape(50),
                            color = EmeraldDark
                        ) {
                            Text(
                                text = selectedValueLabel,
                                style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.ExtraBold),
                                color = Color.White,
                                modifier = Modifier.padding(horizontal = 12.dp, vertical = 4.dp)
                            )
                        }
                    }

                    Spacer(modifier = Modifier.height(10.dp))

                    val maxChartVal = (snapshot.trendPoints.maxOfOrNull { it.second } ?: 1f) * 1.15f
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(146.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        // Subtle Y-Axis Labels
                        Column(
                            modifier = Modifier
                                .fillMaxHeight()
                                .padding(end = 8.dp, top = 4.dp, bottom = 4.dp),
                            verticalArrangement = Arrangement.SpaceBetween,
                            horizontalAlignment = Alignment.End
                        ) {
                            Text(
                                text = "${maxChartVal.toInt()} jt",
                                style = MaterialTheme.typography.labelSmall.copy(fontSize = 9.5.sp),
                                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.72f)
                            )
                            Text(
                                text = "${(maxChartVal / 2f).toInt()} jt",
                                style = MaterialTheme.typography.labelSmall.copy(fontSize = 9.5.sp),
                                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.72f)
                            )
                            Text(
                                text = "0",
                                style = MaterialTheme.typography.labelSmall.copy(fontSize = 9.5.sp),
                                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.72f)
                            )
                        }

                        SmoothProfitChart(
                            points = snapshot.trendPoints,
                            selectedIndex = safePointIdx,
                            maxVal = maxChartVal,
                            modifier = Modifier
                                .weight(1f)
                                .fillMaxHeight()
                        )
                    }

                    Spacer(modifier = Modifier.height(8.dp))

                    // Interactive X-axis pills
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(start = 30.dp),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        snapshot.trendPoints.forEachIndexed { idx, (label, _) ->
                            val isSel = idx == safePointIdx
                            Surface(
                                shape = RoundedCornerShape(50),
                                color = if (isSel) MaterialTheme.colorScheme.primaryContainer else Color.Transparent,
                                modifier = Modifier
                                    .clip(RoundedCornerShape(50))
                                    .clickable { selectedPointIdx = idx }
                            ) {
                                Text(
                                    text = label,
                                    style = MaterialTheme.typography.labelSmall.copy(
                                        fontWeight = if (isSel) FontWeight.ExtraBold else FontWeight.Medium,
                                        fontSize = 10.5.sp
                                    ),
                                    color = if (isSel) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.padding(horizontal = 7.dp, vertical = 3.dp)
                                )
                            }
                        }
                    }
                }
            }
        }

        // Equal-height Side-by-Side: Komposisi Donut & Penjaga Margin Semi-Circle Gauge
        item {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp)
                    .height(IntrinsicSize.Min),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                // Donut Card
                Surface(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight(),
                    shape = RoundedCornerShape(24.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.75f)),
                    shadowElevation = 2.dp
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(14.dp),
                        verticalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(28.dp)
                                    .clip(RoundedCornerShape(8.dp))
                                    .background(MaterialTheme.colorScheme.primaryContainer),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.PieChart,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.size(16.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(7.dp))
                            Text(
                                text = "Komposisi",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = MaterialTheme.colorScheme.onSurface,
                                maxLines = 1
                            )
                        }

                        Box(
                            modifier = Modifier
                                .size(98.dp)
                                .align(Alignment.CenterHorizontally)
                                .padding(vertical = 2.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            DonutChart(
                                rawPct = snapshot.rawMaterialPct,
                                opPct = snapshot.operationalPct,
                                otherPct = snapshot.otherPct,
                                modifier = Modifier.fillMaxSize()
                            )
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Text(
                                    text = "${snapshot.rawMaterialPct}%",
                                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                                Text(
                                    text = "Bahan",
                                    style = MaterialTheme.typography.labelSmall.copy(fontSize = 9.5.sp),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }

                        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            LegendRow(color = EmeraldPrimary, label = "Bahan Baku", value = "${snapshot.rawMaterialPct}%")
                            LegendRow(color = GoldTertiary, label = "Operasional", value = "${snapshot.operationalPct}%")
                            LegendRow(color = LeafSecondary, label = "Lainnya", value = "${snapshot.otherPct}%")
                        }
                    }
                }

                // Fixed & Polished Margin Gauge Card
                Surface(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                        .clip(RoundedCornerShape(24.dp))
                        .clickable(onClick = onOpenAgentWorkflow)
                        .testTag("analytics_margin_card"),
                    shape = RoundedCornerShape(24.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.75f)),
                    shadowElevation = 2.dp
                ) {
                    val onTarget = snapshot.currentMarginPct >= snapshot.targetMarginPct
                    Column(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(14.dp),
                        verticalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(28.dp)
                                    .clip(RoundedCornerShape(8.dp))
                                    .background(
                                        if (onTarget) MaterialTheme.colorScheme.primaryContainer
                                        else MaterialTheme.colorScheme.errorContainer
                                    ),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.VerifiedUser,
                                    contentDescription = null,
                                    tint = if (onTarget) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error,
                                    modifier = Modifier.size(16.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(7.dp))
                            Text(
                                text = "Margin",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = MaterialTheme.colorScheme.onSurface,
                                maxLines = 1
                            )
                        }

                        // Properly centered semicircle with clean inner readout
                        Column(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalAlignment = Alignment.CenterHorizontally
                        ) {
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(82.dp),
                                contentAlignment = Alignment.BottomCenter
                            ) {
                                MarginGaugeArc(
                                    marginPct = snapshot.currentMarginPct,
                                    targetPct = snapshot.targetMarginPct,
                                    isOnTarget = onTarget,
                                    modifier = Modifier.fillMaxSize()
                                )
                                Text(
                                    text = "${snapshot.currentMarginPct}%",
                                    style = MaterialTheme.typography.headlineSmall.copy(
                                        fontWeight = FontWeight.ExtraBold,
                                        fontSize = 26.sp
                                    ),
                                    color = if (onTarget) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error,
                                    modifier = Modifier.padding(bottom = 2.dp)
                                )
                            }
                            Spacer(modifier = Modifier.height(6.dp))
                            Text(
                                text = "Keuntungan bersih\nsaat ini",
                                style = MaterialTheme.typography.labelSmall.copy(lineHeight = 14.sp),
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                textAlign = TextAlign.Center
                            )
                        }

                        Surface(
                            shape = RoundedCornerShape(14.dp),
                            color = if (onTarget) MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.78f)
                            else MaterialTheme.colorScheme.errorContainer,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 9.dp, vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.Center
                            ) {
                                Icon(
                                    imageVector = if (onTarget) Icons.Rounded.CheckCircle else Icons.Rounded.Warning,
                                    contentDescription = null,
                                    tint = if (onTarget) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error,
                                    modifier = Modifier.size(14.dp)
                                )
                                Spacer(modifier = Modifier.width(5.dp))
                                Text(
                                    text = if (onTarget) "Aman • Min ${snapshot.targetMarginPct}%"
                                    else "Waspada < ${snapshot.targetMarginPct}%",
                                    style = MaterialTheme.typography.labelSmall.copy(
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 10.5.sp
                                    ),
                                    color = if (onTarget) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.error,
                                    maxLines = 1
                                )
                            }
                        }
                    }
                }
            }
        }

        // Elevated Rekomendasi Jinawi AI Card
        item {
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp)
                    .clip(RoundedCornerShape(24.dp))
                    .clickable(onClick = onRequestAiRecommendation)
                    .testTag("analytics_ai_recommendation_card"),
                shape = RoundedCornerShape(24.dp),
                color = MaterialTheme.colorScheme.surface,
                border = BorderStroke(1.2.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.3f)),
                shadowElevation = 3.dp
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(
                            Brush.horizontalGradient(
                                listOf(
                                    MaterialTheme.colorScheme.secondaryContainer.copy(alpha = 0.85f),
                                    MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.5f)
                                )
                            )
                        )
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Image(
                        painter = painterResource(id = R.drawable.img_ai_mascot),
                        contentDescription = "Maskot AI Jinawi",
                        modifier = Modifier
                            .size(64.dp)
                            .clip(RoundedCornerShape(18.dp))
                            .border(2.dp, Color.White.copy(alpha = 0.85f), RoundedCornerShape(18.dp)),
                        contentScale = ContentScale.Crop
                    )
                    Spacer(modifier = Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Text(
                                text = snapshot.aiTipTitle,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = MaterialTheme.colorScheme.primary
                            )
                            Surface(
                                shape = RoundedCornerShape(50),
                                color = MaterialTheme.colorScheme.primary.copy(alpha = 0.14f)
                            ) {
                                Row(
                                    modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(2.dp)
                                ) {
                                    Icon(
                                        Icons.Rounded.AutoAwesome,
                                        contentDescription = null,
                                        tint = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.size(10.dp)
                                    )
                                    Text(
                                        text = "AI",
                                        style = MaterialTheme.typography.labelSmall.copy(
                                            fontWeight = FontWeight.ExtraBold,
                                            fontSize = 9.5.sp
                                        ),
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                }
                            }
                        }
                        Text(
                            text = state.aiInsightError?.let { "AI belum terhubung: $it" } ?: snapshot.aiTipBody,
                            style = MaterialTheme.typography.bodySmall.copy(lineHeight = 16.sp),
                            color = if (state.aiInsightError != null) MaterialTheme.colorScheme.error
                            else MaterialTheme.colorScheme.onSecondaryContainer
                        )
                        Text(
                            text = if (state.aiInsightStreaming) "Menyusun analisis…" else "Ketuk untuk analisis terbaru",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                    Spacer(modifier = Modifier.width(8.dp))
                    Box(
                        modifier = Modifier
                            .size(42.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.primary),
                        contentAlignment = Alignment.Center
                    ) {
                        if (state.aiInsightStreaming) {
                            CircularProgressIndicator(
                                color = Color.White,
                                strokeWidth = 2.dp,
                                modifier = Modifier.size(18.dp)
                            )
                        } else {
                            Icon(
                                imageVector = Icons.AutoMirrored.Rounded.ArrowForward,
                                contentDescription = "Minta rekomendasi AI",
                                tint = Color.White,
                                modifier = Modifier.size(19.dp)
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun HeroMiniBarsChart(
    points: List<Float>,
    selectedIndex: Int,
    modifier: Modifier = Modifier
) {
    val maxVal = (points.maxOrNull() ?: 1f).coerceAtLeast(1f)
    val animatedFractions = points.mapIndexed { idx, value ->
        animateFloatAsState(
            targetValue = (value / maxVal).coerceIn(0.2f, 1f),
            animationSpec = tween(durationMillis = 360 + idx * 45),
            label = "hero_bar_$idx"
        ).value
    }

    Canvas(modifier = modifier) {
        if (animatedFractions.isEmpty()) return@Canvas
        val gap = 6.dp.toPx()
        val barWidth = ((size.width - gap * (animatedFractions.size - 1)) / animatedFractions.size)
            .coerceAtLeast(6.dp.toPx())
        animatedFractions.forEachIndexed { idx, frac ->
            val h = size.height * frac
            val x = idx * (barWidth + gap)
            val isHighlighted = idx == selectedIndex
            drawRoundRect(
                color = if (isHighlighted) Color(0xFFD9FF9E) else Color.White.copy(alpha = 0.28f),
                topLeft = Offset(x, size.height - h),
                size = Size(barWidth, h),
                cornerRadius = CornerRadius(barWidth / 2f, barWidth / 2f)
            )
        }
    }
}

@Composable
private fun SmoothProfitChart(
    points: List<Pair<String, Float>>,
    selectedIndex: Int,
    maxVal: Float,
    modifier: Modifier = Modifier
) {
    val lineColor = MaterialTheme.colorScheme.primary
    val fillTop = MaterialTheme.colorScheme.secondary.copy(alpha = 0.34f)
    val fillBottom = MaterialTheme.colorScheme.secondary.copy(alpha = 0.01f)
    val gridColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.7f)
    val guideColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.35f)
    val dashEffect = remember { PathEffect.dashPathEffect(floatArrayOf(10f, 10f), 0f) }

    Canvas(modifier = modifier) {
        if (points.size < 2) return@Canvas
        val safeMax = maxVal.coerceAtLeast(1f)
        val padH = 6.dp.toPx()
        val usableW = size.width - padH * 2
        val stepX = usableW / (points.size - 1)

        // Horizontal dashed gridlines
        for (i in 0..2) {
            val y = 6.dp.toPx() + (size.height - 12.dp.toPx()) * (i / 2f)
            drawLine(
                color = gridColor,
                start = Offset(0f, y),
                end = Offset(size.width, y),
                strokeWidth = 1.dp.toPx(),
                pathEffect = dashEffect
            )
        }

        val coords = points.mapIndexed { idx, (_, v) ->
            Offset(
                x = padH + idx * stepX,
                y = size.height - (v / safeMax) * (size.height - 16.dp.toPx()) - 6.dp.toPx()
            )
        }

        val strokePath = Path().apply {
            moveTo(coords.first().x, coords.first().y)
            for (i in 0 until coords.lastIndex) {
                val p0 = coords[i]
                val p1 = coords[i + 1]
                val cx = (p0.x + p1.x) / 2f
                cubicTo(cx, p0.y, cx, p1.y, p1.x, p1.y)
            }
        }

        val fillPath = Path().apply {
            addPath(strokePath)
            lineTo(coords.last().x, size.height)
            lineTo(coords.first().x, size.height)
            close()
        }

        drawPath(fillPath, Brush.verticalGradient(listOf(fillTop, fillBottom)))
        drawPath(strokePath, color = lineColor, style = Stroke(width = 3.dp.toPx(), cap = StrokeCap.Round))

        // Vertical dashed guide line for selected point
        coords.getOrNull(selectedIndex)?.let { sel ->
            drawLine(
                color = guideColor,
                start = Offset(sel.x, sel.y),
                end = Offset(sel.x, size.height),
                strokeWidth = 1.5.dp.toPx(),
                pathEffect = dashEffect
            )
        }

        coords.forEachIndexed { idx, pt ->
            val isSelected = idx == selectedIndex
            if (isSelected) {
                drawCircle(
                    color = LeafSecondary.copy(alpha = 0.30f),
                    radius = 12.dp.toPx(),
                    center = pt
                )
            }
            drawCircle(
                color = if (isSelected) LeafSecondary else lineColor,
                radius = if (isSelected) 6.5.dp.toPx() else 4.dp.toPx(),
                center = pt
            )
            drawCircle(
                color = Color.White,
                radius = if (isSelected) 3.dp.toPx() else 2.dp.toPx(),
                center = pt
            )
        }
    }
}

@Composable
private fun DonutChart(
    rawPct: Int,
    opPct: Int,
    otherPct: Int,
    modifier: Modifier = Modifier
) {
    Canvas(modifier = modifier) {
        val strokeW = 14.dp.toPx()
        val stroke = Stroke(width = strokeW, cap = StrokeCap.Butt)
        val inset = strokeW / 2f + 2.dp.toPx()
        val arcSize = Size(size.width - inset * 2, size.height - inset * 2)
        val gap = 3f
        val rawSweep = (rawPct / 100f) * 360f - gap
        val opSweep = (opPct / 100f) * 360f - gap
        val otherSweep = (otherPct / 100f) * 360f - gap

        drawArc(
            EmeraldPrimary,
            startAngle = -90f,
            sweepAngle = rawSweep.coerceAtLeast(1f),
            useCenter = false,
            topLeft = Offset(inset, inset),
            size = arcSize,
            style = stroke
        )
        drawArc(
            GoldTertiary,
            startAngle = -90f + rawSweep + gap,
            sweepAngle = opSweep.coerceAtLeast(1f),
            useCenter = false,
            topLeft = Offset(inset, inset),
            size = arcSize,
            style = stroke
        )
        drawArc(
            LeafSecondary,
            startAngle = -90f + rawSweep + gap + opSweep + gap,
            sweepAngle = otherSweep.coerceAtLeast(1f),
            useCenter = false,
            topLeft = Offset(inset, inset),
            size = arcSize,
            style = stroke
        )
    }
}

@Composable
private fun MarginGaugeArc(
    marginPct: Int,
    targetPct: Int,
    isOnTarget: Boolean,
    modifier: Modifier = Modifier
) {
    val trackColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.65f)
    val activeColor = if (isOnTarget) EmeraldPrimary else MaterialTheme.colorScheme.error
    val targetMarkerColor = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f)
    val maxScale = 70f
    val sweep = (marginPct.coerceIn(0, maxScale.toInt()) / maxScale) * 180f
    val animatedSweep by animateFloatAsState(
        targetValue = sweep,
        animationSpec = tween(durationMillis = 550),
        label = "margin_gauge_sweep"
    )

    Canvas(modifier = modifier) {
        val strokeW = 11.dp.toPx()
        val maxRadiusW = (size.width - strokeW * 1.4f) / 2f
        val maxRadiusH = size.height - strokeW
        val radius = minOf(maxRadiusW, maxRadiusH).coerceAtLeast(24.dp.toPx())
        val cx = size.width / 2f
        val cy = size.height - strokeW / 2f
        val topLeft = Offset(cx - radius, cy - radius)
        val arcSize = Size(radius * 2f, radius * 2f)

        // Track
        drawArc(
            color = trackColor,
            startAngle = 180f,
            sweepAngle = 180f,
            useCenter = false,
            topLeft = topLeft,
            size = arcSize,
            style = Stroke(width = strokeW, cap = StrokeCap.Round)
        )
        // Active arc
        drawArc(
            color = activeColor,
            startAngle = 180f,
            sweepAngle = animatedSweep,
            useCenter = false,
            topLeft = topLeft,
            size = arcSize,
            style = Stroke(width = strokeW, cap = StrokeCap.Round)
        )
        // Target marker dot on arc
        val targetAngleDeg = 180.0 + (targetPct.coerceIn(0, maxScale.toInt()) / maxScale) * 180.0
        val rad = Math.toRadians(targetAngleDeg)
        val mx = cx + (radius * cos(rad)).toFloat()
        val my = cy + (radius * sin(rad)).toFloat()
        drawCircle(color = Color.White, radius = 5.dp.toPx(), center = Offset(mx, my))
        drawCircle(color = targetMarkerColor, radius = 3.dp.toPx(), center = Offset(mx, my))
    }
}

@Composable
private fun LegendRow(color: Color, label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                modifier = Modifier
                    .size(8.dp)
                    .clip(CircleShape)
                    .background(color)
            )
            Spacer(modifier = Modifier.width(6.dp))
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 1
            )
        }
        Text(
            text = value,
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
            color = MaterialTheme.colorScheme.onSurface
        )
    }
}
