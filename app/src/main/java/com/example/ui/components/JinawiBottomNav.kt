package com.example.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.ReceiptLong
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.outlined.ShoppingCart
import androidx.compose.material.icons.rounded.BarChart
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.ReceiptLong
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.material.icons.rounded.ShoppingCart
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.ripple
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.ui.theme.EmeraldDark
import com.example.ui.theme.EmeraldPrimary
import com.example.ui.theme.LeafSecondary

enum class JinawiTab(
    val route: String,
    val label: String,
    val selectedIcon: ImageVector,
    val unselectedIcon: ImageVector,
    val testTag: String
) {
    HOME("home", "Beranda", Icons.Rounded.Home, Icons.Outlined.Home, "nav_home"),
    ANALYTICS("analytics", "Analitik", Icons.Rounded.BarChart, Icons.Outlined.BarChart, "nav_analytics"),
    PROCUREMENT("procurement", "Pengadaan", Icons.Rounded.ShoppingCart, Icons.Outlined.ShoppingCart, "nav_procurement"),
    HISTORY("history", "Riwayat", Icons.Rounded.ReceiptLong, Icons.Outlined.ReceiptLong, "nav_history"),
    SETTINGS("settings", "Pengaturan", Icons.Rounded.Settings, Icons.Outlined.Settings, "nav_settings")
}

@Composable
fun JinawiBottomNav(
    currentRoute: String?,
    onTabSelected: (JinawiTab) -> Unit,
    modifier: Modifier = Modifier
) {
    val isCenterSelected = currentRoute == JinawiTab.PROCUREMENT.route
    val centerScale by animateFloatAsState(
        targetValue = if (isCenterSelected) 1.08f else 1.0f,
        animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessMediumLow),
        label = "center_fab_scale"
    )

    Box(
        modifier = modifier
            .fillMaxWidth()
            .background(Color.Transparent),
        contentAlignment = Alignment.BottomCenter
    ) {
        // Bottom white bar with soft rounded top corners
        Surface(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp),
            color = MaterialTheme.colorScheme.surface,
            tonalElevation = 8.dp,
            shadowElevation = 16.dp
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .padding(horizontal = 6.dp, vertical = 6.dp),
                horizontalArrangement = Arrangement.SpaceEvenly,
                verticalAlignment = Alignment.CenterVertically
            ) {
                RegularNavItem(JinawiTab.HOME, currentRoute == JinawiTab.HOME.route, { onTabSelected(JinawiTab.HOME) }, Modifier.weight(1f))
                RegularNavItem(JinawiTab.ANALYTICS, currentRoute == JinawiTab.ANALYTICS.route, { onTabSelected(JinawiTab.ANALYTICS) }, Modifier.weight(1f))

                // Center slot label spacer matching raised Pengadaan circle
                Column(
                    modifier = Modifier
                        .weight(1.08f)
                        .height(58.dp)
                        .clickable(
                            interactionSource = remember { MutableInteractionSource() },
                            indication = null,
                            onClick = { onTabSelected(JinawiTab.PROCUREMENT) }
                        ),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Bottom
                ) {
                    Text(
                        text = JinawiTab.PROCUREMENT.label,
                        style = MaterialTheme.typography.labelMedium.copy(
                            fontWeight = if (isCenterSelected) FontWeight.ExtraBold else FontWeight.SemiBold,
                            fontSize = 10.5.sp
                        ),
                        color = if (isCenterSelected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant,
                        maxLines = 1
                    )
                    Spacer(modifier = Modifier.height(6.dp))
                }

                RegularNavItem(JinawiTab.HISTORY, currentRoute == JinawiTab.HISTORY.route, { onTabSelected(JinawiTab.HISTORY) }, Modifier.weight(1f))
                RegularNavItem(JinawiTab.SETTINGS, currentRoute == JinawiTab.SETTINGS.route, { onTabSelected(JinawiTab.SETTINGS) }, Modifier.weight(1f))
            }
        }

        // Raised circular emerald Pengadaan button (DANA-style)
        Box(
            modifier = Modifier
                .align(Alignment.TopCenter)
                .windowInsetsPadding(WindowInsets.navigationBars)
                .offset(y = (-24).dp)
                .scale(centerScale)
                .size(64.dp)
                .shadow(
                    elevation = if (isCenterSelected) 14.dp else 10.dp,
                    shape = CircleShape,
                    ambientColor = EmeraldPrimary.copy(alpha = 0.45f),
                    spotColor = EmeraldPrimary.copy(alpha = 0.55f)
                )
                .clip(CircleShape)
                .background(
                    Brush.linearGradient(
                        colors = if (isCenterSelected) {
                            listOf(LeafSecondary, EmeraldPrimary, EmeraldDark)
                        } else {
                            listOf(EmeraldPrimary, EmeraldDark)
                        }
                    )
                )
                .border(4.dp, MaterialTheme.colorScheme.surface, CircleShape)
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = ripple(bounded = true, color = Color.White.copy(alpha = 0.28f)),
                    onClick = { onTabSelected(JinawiTab.PROCUREMENT) }
                )
                .testTag(JinawiTab.PROCUREMENT.testTag),
            contentAlignment = Alignment.Center
        ) {
            Icon(
                imageVector = if (isCenterSelected) Icons.Rounded.ShoppingCart else Icons.Outlined.ShoppingCart,
                contentDescription = JinawiTab.PROCUREMENT.label,
                tint = Color.White,
                modifier = Modifier.size(28.dp)
            )
        }
    }
}

@Composable
private fun RegularNavItem(
    tab: JinawiTab,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val tint by animateColorAsState(
        targetValue = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.72f),
        animationSpec = spring(stiffness = Spring.StiffnessMediumLow),
        label = "nav_tint"
    )
    val barWidth by animateDpAsState(
        targetValue = if (selected) 34.dp else 0.dp,
        animationSpec = spring(stiffness = Spring.StiffnessMedium),
        label = "nav_bar_width"
    )

    Column(
        modifier = modifier
            .height(58.dp)
            .clip(RoundedCornerShape(14.dp))
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = ripple(bounded = true, color = MaterialTheme.colorScheme.primary.copy(alpha = 0.14f)),
                onClick = onClick
            )
            .testTag(tab.testTag),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        Icon(
            imageVector = if (selected) tab.selectedIcon else tab.unselectedIcon,
            contentDescription = tab.label,
            tint = tint,
            modifier = Modifier.size(24.dp)
        )
        Spacer(modifier = Modifier.height(3.dp))
        Text(
            text = tab.label,
            style = MaterialTheme.typography.labelMedium.copy(
                fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
                fontSize = 10.5.sp
            ),
            color = tint,
            maxLines = 1
        )
        Spacer(modifier = Modifier.height(3.dp))
        Box(
            modifier = Modifier
                .width(barWidth)
                .height(3.dp)
                .clip(RoundedCornerShape(50))
                .background(MaterialTheme.colorScheme.primary)
        )
    }
}
