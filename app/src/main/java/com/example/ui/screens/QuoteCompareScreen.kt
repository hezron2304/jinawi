package com.example.ui.screens

import android.content.Intent
import android.net.Uri
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Chat
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.ExpandLess
import androidx.compose.material.icons.rounded.ExpandMore
import androidx.compose.material.icons.rounded.KeyboardArrowDown
import androidx.compose.material.icons.rounded.KeyboardArrowUp
import androidx.compose.material.icons.rounded.LocalShipping
import androidx.compose.material.icons.rounded.Remove
import androidx.compose.material.icons.rounded.RestaurantMenu
import androidx.compose.material.icons.rounded.Savings
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Storefront
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material.icons.rounded.WarningAmber
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.data.MockStoreSimulator
import com.example.domain.IngredientNeed
import com.example.domain.StoreQuote
import com.example.ui.JinawiUiState
import com.example.ui.components.SubScreenTopBar
import com.example.ui.components.formatHour
import com.example.ui.components.formatKg
import com.example.ui.components.formatRupiah
import com.example.ui.theme.EmeraldDark
import com.example.ui.theme.EmeraldPrimary
import com.example.ui.theme.EmeraldSoft
import com.example.ui.theme.GoldTertiary
import kotlin.math.roundToLong

private val ShippingAccent = Color(0xFF2E86AB)

private data class StrategyLineItem(
    val ingredientName: String,
    val quantityKg: Double,
    val storeName: String,
    val unitPrice: Long,
    val subtotal: Long,
    val shortKg: Double = 0.0
)

private data class BasketStrategy(
    val id: String,
    val title: String,
    val subtitle: String,
    val storeNames: List<String>,
    val primaryPhoneWa: String,
    val isSplit: Boolean,
    val goodsTotal: Long,
    val shippingTotal: Long,
    val grandTotal: Long,
    val deliveryRangeLabel: String,
    val hasLateDelivery: Boolean,
    val hasShortStock: Boolean,
    val missingIngredientsCount: Int,
    val lines: List<StrategyLineItem>,
    val isCheapestComplete: Boolean = false,
    val isMostPractical: Boolean = false,
    val deltaVsCheapest: Long = 0L
)

@Composable
fun QuoteCompareScreen(
    state: JinawiUiState,
    @Suppress("UNUSED_PARAMETER") onUpdateWeights: (Float, Float, Float, Float) -> Unit,
    onBack: () -> Unit,
    onOpenAgentWorkflow: () -> Unit = {},
    contentPadding: PaddingValues = PaddingValues()
) {
    val context = LocalContext.current
    val recipes = state.recipes.ifEmpty { MockStoreSimulator.defaultRecipes }
    val initialRecipeId = remember(state.activeRun?.menuName, recipes) {
        recipes.firstOrNull { it.menuName.equals(state.activeRun?.menuName, ignoreCase = true) }?.id
            ?: recipes.first().id
    }
    var selectedRecipeId by remember(initialRecipeId) { mutableStateOf(initialRecipeId) }
    var recipeMenuExpanded by remember { mutableStateOf(false) }
    var portions by remember(state.activeRun?.portions) {
        mutableIntStateOf(state.activeRun?.portions ?: 150)
    }

    val activeRecipe = recipes.firstOrNull { it.id == selectedRecipeId } ?: recipes.first()
    val deadlineHour = state.profile.deliveryDeadlineHour

    val needs = remember(activeRecipe, portions) {
        activeRecipe.ingredients.map { ing ->
            IngredientNeed(
                key = ing.key,
                name = ing.displayName,
                category = ing.category,
                quantityKg = (ing.gramsPerPortion * portions) / 1000.0
            )
        }
    }

    val priceBands = remember(state.selectedScenario) {
        MockStoreSimulator.referencePriceBands(state.selectedScenario)
    }

    val allQuotes = remember(needs, priceBands, deadlineHour, state.profile.weights, state.selectedScenario) {
        MockStoreSimulator.generateQuotes(
            needs = needs,
            priceBands = priceBands,
            deadlineHour = deadlineHour,
            weights = state.profile.weights,
            scenario = state.selectedScenario
        )
    }

    // Build honest multi-ingredient strategies: Split (optimal across stores) vs Single-Store full baskets
    val strategies = remember(needs, allQuotes) {
        val built = mutableListOf<BasketStrategy>()

        // 1. Optimal Split Basket (cheapest on-time store per ingredient, shipping charged once per store)
        val splitLines = mutableListOf<StrategyLineItem>()
        val splitShippingMap = linkedMapOf<String, Long>()
        val splitHours = mutableListOf<Double>()
        var splitFirstPhone = ""
        var splitShort = false
        var splitLate = false

        for (need in needs) {
            val candidates = allQuotes
                .filter { it.ingredientKey == need.key && it.availableKg > 0.0 }
                .sortedWith(
                    compareBy<StoreQuote> { it.isLate }
                        .thenBy { it.unitPrice }
                        .thenBy { it.shippingFee }
                )
            var remaining = need.quantityKg
            for (q in candidates) {
                if (remaining <= 0.001) break
                val take = minOf(remaining, q.availableKg)
                val sub = (take * q.unitPrice).roundToLong()
                splitLines.add(
                    StrategyLineItem(
                        ingredientName = need.name,
                        quantityKg = take,
                        storeName = q.store.name,
                        unitPrice = q.unitPrice,
                        subtotal = sub
                    )
                )
                splitShippingMap.putIfAbsent(q.store.name, q.shippingFee)
                splitHours.add(q.deliveryHour)
                if (splitFirstPhone.isEmpty()) splitFirstPhone = q.store.phoneWa
                if (q.isLate) splitLate = true
                remaining -= take
            }
            if (remaining > 0.01) splitShort = true
        }
        val splitGoods = splitLines.sumOf { it.subtotal }
        val splitShip = splitShippingMap.values.sum()
        val splitStores = splitShippingMap.keys.toList()
        val splitMinHr = splitHours.minOrNull() ?: 5.0
        val splitMaxHr = splitHours.maxOrNull() ?: 5.0
        val splitRange = if (splitMinHr == splitMaxHr) formatHour(splitMinHr)
        else "${formatHour(splitMinHr)}–${formatHour(splitMaxHr)}"

        built.add(
            BasketStrategy(
                id = "split_optimal",
                title = if (splitStores.size > 1) "Pecah ${splitStores.size} Toko" else "Paket Terbaik (${splitStores.firstOrNull().orEmpty()})",
                subtitle = splitStores.joinToString(" + "),
                storeNames = splitStores,
                primaryPhoneWa = splitFirstPhone,
                isSplit = splitStores.size > 1,
                goodsTotal = splitGoods,
                shippingTotal = splitShip,
                grandTotal = splitGoods + splitShip,
                deliveryRangeLabel = splitRange,
                hasLateDelivery = splitLate,
                hasShortStock = splitShort,
                missingIngredientsCount = 0,
                lines = splitLines
            )
        )

        // 2. Single-Store Full-Basket Options (only stores that quote every ingredient in this recipe)
        val storesWithQuotes = allQuotes.map { it.store }.distinctBy { it.id }
        for (store in storesWithQuotes) {
            val storeQuotes = allQuotes.filter { it.store.id == store.id }
            val coveredKeys = storeQuotes.map { it.ingredientKey }.toSet()
            val missing = needs.count { it.key !in coveredKeys }
            if (missing > 0) continue

            val sLines = needs.mapNotNull { need ->
                val q = storeQuotes.firstOrNull { it.ingredientKey == need.key } ?: return@mapNotNull null
                val take = minOf(need.quantityKg, q.availableKg)
                val shortKg = (need.quantityKg - q.availableKg).coerceAtLeast(0.0)
                StrategyLineItem(
                    ingredientName = need.name,
                    quantityKg = take,
                    storeName = store.name,
                    unitPrice = q.unitPrice,
                    subtotal = (take * q.unitPrice).roundToLong(),
                    shortKg = shortKg
                )
            }
            val sGoods = sLines.sumOf { it.subtotal }
            val sShip = store.defaultShippingFee
            val sShort = sLines.any { it.shortKg > 0.01 }
            val sLate = storeQuotes.any { it.isLate }

            built.add(
                BasketStrategy(
                    id = "single_${store.id}",
                    title = "1 Toko: ${store.name}",
                    subtitle = "1x pengiriman • 1x chat WhatsApp",
                    storeNames = listOf(store.name),
                    primaryPhoneWa = store.phoneWa,
                    isSplit = false,
                    goodsTotal = sGoods,
                    shippingTotal = sShip,
                    grandTotal = sGoods + sShip,
                    deliveryRangeLabel = formatHour(store.defaultDeliveryHour),
                    hasLateDelivery = sLate,
                    hasShortStock = sShort,
                    missingIngredientsCount = missing,
                    lines = sLines
                )
            )
        }

        val complete = built.filter { !it.hasShortStock && !it.hasLateDelivery }
        val cheapestCompleteTotal = complete.minOfOrNull { it.grandTotal }
            ?: built.minOfOrNull { it.grandTotal }
            ?: 0L
        val mostPracticalId = complete.filter { !it.isSplit }.minByOrNull { it.grandTotal }?.id

        built.map { s ->
            s.copy(
                isCheapestComplete = !s.hasShortStock && !s.hasLateDelivery && s.grandTotal == cheapestCompleteTotal,
                isMostPractical = s.id == mostPracticalId,
                deltaVsCheapest = (s.grandTotal - cheapestCompleteTotal).coerceAtLeast(0L)
            )
        }.sortedWith(
            compareBy<BasketStrategy> { it.hasShortStock }
                .thenBy { it.hasLateDelivery }
                .thenBy { it.grandTotal }
        )
    }

    val bestStrategy = strategies.firstOrNull { !it.hasShortStock && !it.hasLateDelivery } ?: strategies.firstOrNull()
    val bestSingleStore = strategies.firstOrNull { !it.isSplit && !it.hasShortStock && !it.hasLateDelivery }
    val splitVsSingleSavings = if (bestStrategy != null && bestSingleStore != null && bestStrategy.isSplit) {
        (bestSingleStore.grandTotal - bestStrategy.grandTotal).coerceAtLeast(0L)
    } else 0L

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(top = contentPadding.calculateTopPadding())
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            SubScreenTopBar(
                title = "Bandingkan Paket Belanja",
                subtitle = "1 toko vs pecah toko untuk 1 keranjang menu",
                onBack = onBack
            )

            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    start = 16.dp,
                    end = 16.dp,
                    top = 6.dp,
                    bottom = contentPadding.calculateBottomPadding() + 98.dp
                ),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                // 1. Recipe & Portion Picker Card
                item {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = MaterialTheme.colorScheme.surface,
                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.8f)),
                        shadowElevation = 1.dp
                    ) {
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(14.dp),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            // Full-width Dropdown Menu Bar for Recipe Selection
                            Box(modifier = Modifier.fillMaxWidth()) {
                                Surface(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .heightIn(min = 52.dp)
                                        .clip(RoundedCornerShape(14.dp))
                                        .clickable { recipeMenuExpanded = true }
                                        .testTag("basket_recipe_dropdown"),
                                    shape = RoundedCornerShape(14.dp),
                                    color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.42f),
                                    border = BorderStroke(
                                        1.dp,
                                        if (recipeMenuExpanded) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.outline.copy(alpha = 0.85f)
                                    )
                                ) {
                                    Row(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .padding(horizontal = 12.dp, vertical = 10.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                                    ) {
                                        Box(
                                            modifier = Modifier
                                                .size(34.dp)
                                                .clip(RoundedCornerShape(10.dp))
                                                .background(MaterialTheme.colorScheme.primaryContainer),
                                            contentAlignment = Alignment.Center
                                        ) {
                                            Icon(
                                                imageVector = Icons.Rounded.RestaurantMenu,
                                                contentDescription = null,
                                                tint = MaterialTheme.colorScheme.primary,
                                                modifier = Modifier.size(18.dp)
                                            )
                                        }
                                        Column(modifier = Modifier.weight(1f)) {
                                            Text(
                                                text = "Pilih Menu",
                                                style = MaterialTheme.typography.labelSmall,
                                                color = MaterialTheme.colorScheme.onSurfaceVariant
                                            )
                                            Text(
                                                text = activeRecipe.menuName,
                                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                                                color = MaterialTheme.colorScheme.primary,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                        }
                                        Icon(
                                            imageVector = if (recipeMenuExpanded) Icons.Rounded.KeyboardArrowUp
                                            else Icons.Rounded.KeyboardArrowDown,
                                            contentDescription = "Buka pilihan menu",
                                            tint = MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.size(22.dp)
                                        )
                                    }
                                }

                                DropdownMenu(
                                    expanded = recipeMenuExpanded,
                                    onDismissRequest = { recipeMenuExpanded = false },
                                    modifier = Modifier.fillMaxWidth(0.84f)
                                ) {
                                    recipes.forEach { recipe ->
                                        val isSelected = recipe.id == activeRecipe.id
                                        DropdownMenuItem(
                                            text = {
                                                Column {
                                                    Text(
                                                        text = recipe.menuName,
                                                        style = MaterialTheme.typography.bodyMedium.copy(
                                                            fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium
                                                        ),
                                                        color = if (isSelected) MaterialTheme.colorScheme.primary
                                                        else MaterialTheme.colorScheme.onSurface
                                                    )
                                                    Text(
                                                        text = "${recipe.ingredients.size} bahan",
                                                        style = MaterialTheme.typography.labelSmall,
                                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                                    )
                                                }
                                            },
                                            trailingIcon = if (isSelected) {
                                                {
                                                    Icon(
                                                        imageVector = Icons.Rounded.Check,
                                                        contentDescription = "Dipilih",
                                                        tint = MaterialTheme.colorScheme.primary,
                                                        modifier = Modifier.size(18.dp)
                                                    )
                                                }
                                            } else null,
                                            onClick = {
                                                selectedRecipeId = recipe.id
                                                recipeMenuExpanded = false
                                            },
                                            modifier = Modifier.testTag("basket_recipe_${recipe.id}")
                                        )
                                    }
                                }
                            }

                            HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.45f))

                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Column {
                                    Text(
                                        text = "Jumlah Porsi",
                                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                                        color = MaterialTheme.colorScheme.onSurface
                                    )
                                    Text(
                                        text = "${needs.size} bahan • batas tiba ${formatHour(deadlineHour)}",
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                                ) {
                                    IconButton(
                                        onClick = { portions = (portions - 25).coerceAtLeast(25) },
                                        modifier = Modifier.testTag("basket_portions_minus")
                                    ) {
                                        Box(
                                            modifier = Modifier
                                                .size(32.dp)
                                                .clip(CircleShape)
                                                .background(MaterialTheme.colorScheme.surfaceVariant),
                                            contentAlignment = Alignment.Center
                                        ) {
                                            Icon(
                                                Icons.Rounded.Remove,
                                                contentDescription = "Kurangi porsi",
                                                modifier = Modifier.size(16.dp)
                                            )
                                        }
                                    }
                                    Text(
                                        text = "$portions",
                                        style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                    IconButton(
                                        onClick = { portions = (portions + 25).coerceAtMost(1000) },
                                        modifier = Modifier.testTag("basket_portions_plus")
                                    ) {
                                        Box(
                                            modifier = Modifier
                                                .size(32.dp)
                                                .clip(CircleShape)
                                                .background(MaterialTheme.colorScheme.primaryContainer),
                                            contentAlignment = Alignment.Center
                                        ) {
                                            Icon(
                                                Icons.Rounded.Add,
                                                contentDescription = "Tambah porsi",
                                                tint = MaterialTheme.colorScheme.primary,
                                                modifier = Modifier.size(16.dp)
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 2. Hero Savings Summary Card (Split vs Single-Store)
                if (bestStrategy != null) {
                    item {
                        Surface(
                            shape = RoundedCornerShape(22.dp),
                            color = Color.Transparent,
                            shadowElevation = 4.dp
                        ) {
                            Column(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .background(Brush.linearGradient(listOf(EmeraldDark, EmeraldPrimary, EmeraldSoft)))
                                    .padding(16.dp),
                                verticalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                                ) {
                                    Box(
                                        modifier = Modifier
                                            .size(34.dp)
                                            .clip(CircleShape)
                                            .background(Color.White.copy(alpha = 0.18f)),
                                        contentAlignment = Alignment.Center
                                    ) {
                                        Icon(
                                            imageVector = Icons.Rounded.Savings,
                                            contentDescription = null,
                                            tint = Color.White,
                                            modifier = Modifier.size(19.dp)
                                        )
                                    }
                                    Text(
                                        text = if (splitVsSingleSavings > 0L) "Pecah Toko Lebih Hemat"
                                        else "Cukup Beli di 1 Toko",
                                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                                        color = Color.White.copy(alpha = 0.92f)
                                    )
                                }

                                Text(
                                    text = if (splitVsSingleSavings > 0L) {
                                        "Hemat ${formatRupiah(splitVsSingleSavings)}"
                                    } else {
                                        formatRupiah(bestStrategy.grandTotal)
                                    },
                                    style = MaterialTheme.typography.headlineMedium.copy(
                                        fontWeight = FontWeight.ExtraBold,
                                        color = Color.White
                                    )
                                )

                                Text(
                                    text = if (splitVsSingleSavings > 0L && bestSingleStore != null) {
                                        "Dibanding beli semua di ${bestSingleStore.storeNames.first()} (${formatRupiah(bestSingleStore.grandTotal)}). Setara ±${formatRupiah(splitVsSingleSavings * 30L)}/bulan."
                                    } else {
                                        "Pilihan terbaik: ${bestStrategy.title} — sudah termasuk ongkir & tiba ${bestStrategy.deliveryRangeLabel}."
                                    },
                                    style = MaterialTheme.typography.bodySmall,
                                    color = Color.White.copy(alpha = 0.9f)
                                )
                            }
                        }
                    }
                }

                // 3. Section Header
                item {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Pilihan Strategi (${strategies.size})",
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold)
                        )
                        Text(
                            text = "Sudah termasuk ongkir",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }

                // 4. Strategy Cards
                itemsIndexed(strategies, key = { _, s -> s.id }) { index, strategy ->
                    BasketStrategyCard(
                        rank = index + 1,
                        strategy = strategy,
                        onChatWhatsApp = {
                            val summary = strategy.lines.joinToString(", ") {
                                "${it.ingredientName} ${formatKg(it.quantityKg)}"
                            }
                            val msg = "Halo, saya mau pesan kebutuhan $portions ${activeRecipe.menuName}: $summary untuk besok pagi."
                            val uri = Uri.parse("https://wa.me/${strategy.primaryPhoneWa}?text=${Uri.encode(msg)}")
                            runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, uri)) }
                        }
                    )
                }
            }
        }

        // Sticky Bottom CTA
        Surface(
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth(),
            color = MaterialTheme.colorScheme.surface,
            shadowElevation = 12.dp,
            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.55f))
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(
                        start = 16.dp,
                        end = 16.dp,
                        top = 12.dp,
                        bottom = contentPadding.calculateBottomPadding() + 14.dp
                    )
            ) {
                Button(
                    onClick = onOpenAgentWorkflow,
                    shape = RoundedCornerShape(50),
                    colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.primary),
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(50.dp)
                        .testTag("basket_compare_open_agent")
                ) {
                    Icon(Icons.Rounded.AutoAwesome, contentDescription = null, modifier = Modifier.size(18.dp))
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Cek Margin & Setujui di Alur Agen",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                    )
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun BasketStrategyCard(
    rank: Int,
    strategy: BasketStrategy,
    onChatWhatsApp: () -> Unit
) {
    var expanded by remember { mutableStateOf(false) }

    val groupedByStore = remember(strategy.lines) {
        strategy.lines.groupBy { it.storeName }
    }

    Surface(
        shape = RoundedCornerShape(22.dp),
        color = if (strategy.hasShortStock) MaterialTheme.colorScheme.surface.copy(alpha = 0.78f)
        else MaterialTheme.colorScheme.surface,
        border = BorderStroke(
            width = if (strategy.isCheapestComplete) 1.6.dp else 1.dp,
            color = when {
                strategy.hasShortStock -> MaterialTheme.colorScheme.error.copy(alpha = 0.55f)
                strategy.isCheapestComplete -> MaterialTheme.colorScheme.primary
                else -> MaterialTheme.colorScheme.outline.copy(alpha = 0.75f)
            }
        ),
        shadowElevation = if (strategy.isCheapestComplete) 3.dp else 1.dp,
        modifier = Modifier
            .fillMaxWidth()
            .testTag("strategy_card_${strategy.id}")
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // Header: Rank + Title & inline badge + WA action
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    modifier = Modifier.weight(1f),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(34.dp)
                            .clip(CircleShape)
                            .background(
                                if (strategy.isCheapestComplete) {
                                    Brush.linearGradient(listOf(EmeraldDark, EmeraldPrimary, EmeraldSoft))
                                } else {
                                    Brush.linearGradient(
                                        listOf(
                                            MaterialTheme.colorScheme.surfaceVariant,
                                            MaterialTheme.colorScheme.surfaceVariant
                                        )
                                    )
                                }
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = "#$rank",
                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.ExtraBold),
                            color = if (strategy.isCheapestComplete) Color.White
                            else MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Spacer(modifier = Modifier.width(12.dp))
                    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        FlowRow(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalArrangement = Arrangement.spacedBy(4.dp),
                            itemVerticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = strategy.title,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = MaterialTheme.colorScheme.onSurface,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                            if (strategy.isCheapestComplete) {
                                StrategyBadge("Hemat", EmeraldPrimary, showCheck = true)
                            } else if (strategy.isMostPractical) {
                                StrategyBadge("Praktis", ShippingAccent)
                            }
                            if (strategy.hasShortStock) {
                                StrategyBadge("Stok Kurang", MaterialTheme.colorScheme.error, isWarning = true)
                            }
                            if (strategy.hasLateDelivery) {
                                StrategyBadge("Telat", MaterialTheme.colorScheme.error, isWarning = true)
                            }
                        }
                        Text(
                            text = strategy.subtitle,
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }

                IconButton(
                    onClick = onChatWhatsApp,
                    enabled = !strategy.hasShortStock,
                    modifier = Modifier.testTag("strategy_wa_${strategy.id}")
                ) {
                    Box(
                        modifier = Modifier
                            .size(36.dp)
                            .clip(CircleShape)
                            .background(
                                if (strategy.hasShortStock) MaterialTheme.colorScheme.surfaceVariant
                                else MaterialTheme.colorScheme.primaryContainer
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Chat,
                            contentDescription = "Chat WhatsApp",
                            tint = if (strategy.hasShortStock) MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.45f)
                            else MaterialTheme.colorScheme.primary,
                            modifier = Modifier.size(17.dp)
                        )
                    }
                }
            }

            // Crisp Total Summary Box
            Surface(
                shape = RoundedCornerShape(16.dp),
                color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.36f)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 14.dp, vertical = 12.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                            Text(
                                text = "Total belanja",
                                style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            if (strategy.deltaVsCheapest > 0L && !strategy.hasShortStock) {
                                Text(
                                    text = "+${formatRupiah(strategy.deltaVsCheapest)} dari termurah",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                        Text(
                            text = formatRupiah(strategy.grandTotal),
                            style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.ExtraBold),
                            color = MaterialTheme.colorScheme.primary,
                            maxLines = 1,
                            softWrap = false
                        )
                    }

                    HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.45f))

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Barang ${formatRupiah(strategy.goodsTotal)}",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                            softWrap = false
                        )
                        Text(
                            text = if (strategy.shippingTotal == 0L) "Gratis ongkir"
                            else "Ongkir +${formatRupiah(strategy.shippingTotal)} (${strategy.storeNames.size}x)",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                            color = if (strategy.shippingTotal == 0L) MaterialTheme.colorScheme.primary
                            else ShippingAccent,
                            maxLines = 1,
                            softWrap = false
                        )
                    }
                }
            }

            // Quiet footer row: Delivery info on left + Expand toggle on right
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(min = 48.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .clickable { expanded = !expanded }
                    .padding(horizontal = 4.dp, vertical = 6.dp)
                    .testTag("strategy_toggle_${strategy.id}"),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            Icons.Rounded.Schedule,
                            contentDescription = null,
                            tint = if (strategy.hasLateDelivery) MaterialTheme.colorScheme.error
                            else MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(14.dp)
                        )
                        Text(
                            text = strategy.deliveryRangeLabel,
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                            color = if (strategy.hasLateDelivery) MaterialTheme.colorScheme.error
                            else MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            Icons.Rounded.Storefront,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(14.dp)
                        )
                        Text(
                            text = "${strategy.storeNames.size} toko",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }

                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(2.dp)
                ) {
                    Text(
                        text = if (expanded) "Tutup rincian" else "Rincian (${strategy.lines.size})",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = MaterialTheme.colorScheme.primary
                    )
                    Icon(
                        imageVector = if (expanded) Icons.Rounded.ExpandLess else Icons.Rounded.ExpandMore,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(18.dp)
                    )
                }
            }

            // Expanded Breakdown grouped cleanly by store (no repeated store names!)
            AnimatedVisibility(visible = expanded) {
                Column(
                    modifier = Modifier.padding(top = 2.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    groupedByStore.forEach { (storeName, storeLines) ->
                        Surface(
                            shape = RoundedCornerShape(14.dp),
                            color = MaterialTheme.colorScheme.surface,
                            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.55f))
                        ) {
                            Column(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(horizontal = 12.dp, vertical = 10.dp),
                                verticalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                                ) {
                                    Box(
                                        modifier = Modifier
                                            .size(6.dp)
                                            .clip(CircleShape)
                                            .background(MaterialTheme.colorScheme.primary)
                                    )
                                    Text(
                                        text = storeName,
                                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.ExtraBold),
                                        color = MaterialTheme.colorScheme.onSurface,
                                        modifier = Modifier.weight(1f)
                                    )
                                    Text(
                                        text = "${storeLines.size} bahan",
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }

                                storeLines.forEachIndexed { idx, line ->
                                    if (idx > 0) {
                                        HorizontalDivider(
                                            color = MaterialTheme.colorScheme.outline.copy(alpha = 0.35f)
                                        )
                                    }
                                    Row(
                                        modifier = Modifier.fillMaxWidth(),
                                        horizontalArrangement = Arrangement.SpaceBetween,
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        Column(
                                            modifier = Modifier.weight(1f),
                                            verticalArrangement = Arrangement.spacedBy(1.dp)
                                        ) {
                                            Text(
                                                text = line.ingredientName,
                                                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                                                color = MaterialTheme.colorScheme.onSurface
                                            )
                                            val metaText = if (line.shortKg > 0.01) {
                                                "${formatKg(line.quantityKg)} · kurang ${formatKg(line.shortKg)}"
                                            } else {
                                                "${formatKg(line.quantityKg)} × ${formatRupiah(line.unitPrice)}"
                                            }
                                            Text(
                                                text = metaText,
                                                style = MaterialTheme.typography.labelSmall,
                                                color = if (line.shortKg > 0.01) MaterialTheme.colorScheme.error
                                                else MaterialTheme.colorScheme.onSurfaceVariant
                                            )
                                        }
                                        Spacer(modifier = Modifier.width(8.dp))
                                        Text(
                                            text = formatRupiah(line.subtotal),
                                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                                            color = MaterialTheme.colorScheme.onSurface,
                                            maxLines = 1,
                                            softWrap = false
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun StrategyBadge(
    label: String,
    tint: Color,
    showCheck: Boolean = false,
    isWarning: Boolean = false
) {
    Surface(
        shape = RoundedCornerShape(50),
        color = tint.copy(alpha = 0.13f)
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(3.dp)
        ) {
            when {
                showCheck -> Icon(
                    Icons.Rounded.Verified,
                    contentDescription = null,
                    tint = tint,
                    modifier = Modifier.size(12.dp)
                )
                isWarning -> Icon(
                    Icons.Rounded.WarningAmber,
                    contentDescription = null,
                    tint = tint,
                    modifier = Modifier.size(12.dp)
                )
            }
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall.copy(
                    fontWeight = FontWeight.Bold,
                    fontSize = 10.5.sp
                ),
                color = tint
            )
        }
    }
}
