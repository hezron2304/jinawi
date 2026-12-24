package com.example.ui.screens

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.automirrored.rounded.TrendingDown
import androidx.compose.material.icons.automirrored.rounded.TrendingFlat
import androidx.compose.material.icons.automirrored.rounded.TrendingUp
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Chat
import androidx.compose.material.icons.rounded.LocalShipping
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Storefront
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.data.MockStoreSimulator
import com.example.domain.IngredientCatalogItem
import com.example.ui.components.formatHour
import com.example.ui.components.formatRupiah
import com.example.ui.components.ingredientImageRes
import com.example.ui.theme.CoralError
import com.example.ui.theme.EmeraldDark
import com.example.ui.theme.EmeraldPrimary
import com.example.ui.theme.GoldTertiary

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.rounded.FilterAlt
import androidx.compose.material.icons.rounded.Inventory2
import androidx.compose.material.icons.rounded.Refresh
import androidx.compose.material3.OutlinedTextField
import androidx.compose.ui.text.input.KeyboardType

private enum class StoreSortMode(val label: String) {
    CHEAPEST("Termurah"),
    FASTEST("Tercepat"),
    PRICE_DROP("Harga Turun")
}

@Composable
fun IngredientStoresScreen(
    item: IngredientCatalogItem,
    onBack: () -> Unit,
    onOpenAgentWorkflow: () -> Unit,
    deadlineHour: Double = 6.0,
    contentPadding: PaddingValues = PaddingValues()
) {
    val context = LocalContext.current
    var sortMode by remember { mutableStateOf(StoreSortMode.CHEAPEST) }
    var onlyFreeShipping by remember { mutableStateOf(false) }
    var onlyOnTime by remember { mutableStateOf(false) }
    var onlyInStock by remember { mutableStateOf(false) }
    var showBudgetLimit by remember { mutableStateOf(false) }
    var maxPriceInput by remember { mutableStateOf("") }
    var maxShippingInput by remember { mutableStateOf("") }

    val maxUnitPrice = maxPriceInput.filter { it.isDigit() }.toLongOrNull()
    val maxShippingFee = maxShippingInput.filter { it.isDigit() }.toLongOrNull()
    val hasActiveFilters = onlyFreeShipping || onlyOnTime || onlyInStock || maxUnitPrice != null || maxShippingFee != null

    val rawOffers = remember(item.key) { MockStoreSimulator.storeOffersFor(item) }
    val cheapestInStockPrice = remember(rawOffers) { rawOffers.firstOrNull { it.inStock }?.price }

    val sortedOffers = remember(
        rawOffers,
        sortMode,
        onlyFreeShipping,
        onlyOnTime,
        onlyInStock,
        maxUnitPrice,
        maxShippingFee,
        deadlineHour
    ) {
        val filtered = rawOffers.filter { offer ->
            val stockOk = !onlyInStock || offer.inStock
            val shipOk = !onlyFreeShipping || offer.store.defaultShippingFee == 0L
            val timeOk = !onlyOnTime || offer.store.defaultDeliveryHour <= deadlineHour
            val priceOk = maxUnitPrice == null || offer.price <= maxUnitPrice
            val maxShipOk = maxShippingFee == null || offer.store.defaultShippingFee <= maxShippingFee
            stockOk && shipOk && timeOk && priceOk && maxShipOk
        }
        when (sortMode) {
            StoreSortMode.CHEAPEST -> filtered.sortedWith(
                compareByDescending<MockStoreSimulator.IngredientStoreOffer> { it.inStock }.thenBy { it.price }
            )
            StoreSortMode.FASTEST -> filtered.sortedWith(
                compareByDescending<MockStoreSimulator.IngredientStoreOffer> { it.inStock }.thenBy { it.store.defaultDeliveryHour }
            )
            StoreSortMode.PRICE_DROP -> filtered.sortedWith(
                compareByDescending<MockStoreSimulator.IngredientStoreOffer> { it.inStock }.thenBy { it.changePercent }
            )
        }
    }

    val availableCount = remember(rawOffers) { rawOffers.count { it.inStock } }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
    ) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(bottom = contentPadding.calculateBottomPadding() + 92.dp)
        ) {
            // Full-bleed hero ingredient photo
            item {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(252.dp)
                ) {
                    Image(
                        painter = painterResource(id = ingredientImageRes(item.key)),
                        contentDescription = item.name,
                        modifier = Modifier.fillMaxSize(),
                        contentScale = ContentScale.Crop
                    )
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(
                                Brush.verticalGradient(
                                    0.0f to Color.Black.copy(alpha = 0.35f),
                                    0.38f to Color.Transparent,
                                    1.0f to Color.Black.copy(alpha = 0.78f)
                                )
                            )
                    )

                    // Floating Back Button
                    IconButton(
                        onClick = onBack,
                        modifier = Modifier
                            .align(Alignment.TopStart)
                            .padding(
                                top = contentPadding.calculateTopPadding() + 10.dp,
                                start = 12.dp
                            )
                            .clip(CircleShape)
                            .background(Color.White.copy(alpha = 0.90f))
                            .testTag("ingredient_stores_back")
                    ) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Rounded.ArrowBack,
                            contentDescription = "Kembali",
                            tint = EmeraldDark
                        )
                    }

                    // Bottom Overlay Info
                    Column(
                        modifier = Modifier
                            .align(Alignment.BottomStart)
                            .padding(horizontal = 20.dp, vertical = 18.dp),
                        verticalArrangement = Arrangement.spacedBy(5.dp)
                    ) {
                        Surface(
                            shape = RoundedCornerShape(50),
                            color = Color.White.copy(alpha = 0.92f)
                        ) {
                            Text(
                                text = item.category.label,
                                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                color = EmeraldDark,
                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 3.dp)
                            )
                        }
                        Text(
                            text = item.name,
                            style = MaterialTheme.typography.headlineSmall.copy(
                                fontWeight = FontWeight.ExtraBold,
                                color = Color.White
                            )
                        )
                        Text(
                            text = "Rata-rata hari ini ${formatRupiah(item.todayAvgPrice)}/${item.unit}",
                            style = MaterialTheme.typography.bodyMedium,
                            color = Color.White.copy(alpha = 0.92f)
                        )
                    }
                }
            }

            // 3-stat quick summary strip
            item {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 14.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    SummaryStatCard(
                        label = "Termurah",
                        value = formatRupiah(cheapestInStockPrice ?: item.todayAvgPrice),
                        valueColor = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.weight(1.25f)
                    )
                    SummaryStatCard(
                        label = "Toko Ready",
                        value = "$availableCount toko",
                        valueColor = MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.weight(0.95f)
                    )
                    val trendText = when {
                        item.changePercent > 0 -> "Naik +${item.changePercent}%"
                        item.changePercent < 0 -> "Turun ${item.changePercent}%"
                        else -> "Stabil"
                    }
                    val trendColor = when {
                        item.changePercent > 0 -> CoralError
                        item.changePercent < 0 -> EmeraldPrimary
                        else -> MaterialTheme.colorScheme.onSurfaceVariant
                    }
                    SummaryStatCard(
                        label = "Tren Pasar",
                        value = trendText,
                        valueColor = trendColor,
                        modifier = Modifier.weight(1.1f)
                    )
                }
            }

            // Sort pills & Header
            item {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Daftar Toko Penyedia",
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                            color = MaterialTheme.colorScheme.onBackground
                        )
                        Text(
                            text = "vs harga kemarin",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        StoreSortMode.entries.forEach { mode ->
                            val selected = sortMode == mode
                            FilterChip(
                                selected = selected,
                                onClick = { sortMode = mode },
                                label = { Text(mode.label, fontWeight = FontWeight.Bold) },
                                colors = FilterChipDefaults.filterChipColors(
                                    selectedContainerColor = MaterialTheme.colorScheme.primary,
                                    selectedLabelColor = MaterialTheme.colorScheme.onPrimary
                                ),
                                border = FilterChipDefaults.filterChipBorder(
                                    enabled = true,
                                    selected = selected,
                                    borderColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.25f)
                                ),
                                modifier = Modifier.testTag("store_sort_${mode.name.lowercase()}")
                            )
                        }
                    }

                    // Real-world filter chips consolidated from QuoteCompareScreen
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        FilterChip(
                            selected = onlyFreeShipping,
                            onClick = { onlyFreeShipping = !onlyFreeShipping },
                            label = { Text("Gratis Ongkir") },
                            leadingIcon = {
                                Icon(Icons.Rounded.LocalShipping, contentDescription = null, modifier = Modifier.size(16.dp))
                            },
                            colors = FilterChipDefaults.filterChipColors(
                                selectedContainerColor = MaterialTheme.colorScheme.primaryContainer,
                                selectedLabelColor = MaterialTheme.colorScheme.primary,
                                selectedLeadingIconColor = MaterialTheme.colorScheme.primary
                            ),
                            modifier = Modifier.testTag("store_filter_free_shipping")
                        )
                        FilterChip(
                            selected = onlyOnTime,
                            onClick = { onlyOnTime = !onlyOnTime },
                            label = { Text("Sebelum ${formatHour(deadlineHour)}") },
                            leadingIcon = {
                                Icon(Icons.Rounded.Schedule, contentDescription = null, modifier = Modifier.size(16.dp))
                            },
                            colors = FilterChipDefaults.filterChipColors(
                                selectedContainerColor = MaterialTheme.colorScheme.primaryContainer,
                                selectedLabelColor = MaterialTheme.colorScheme.primary,
                                selectedLeadingIconColor = MaterialTheme.colorScheme.primary
                            ),
                            modifier = Modifier.testTag("store_filter_on_time")
                        )
                        FilterChip(
                            selected = onlyInStock,
                            onClick = { onlyInStock = !onlyInStock },
                            label = { Text("Stok Ready") },
                            leadingIcon = {
                                Icon(Icons.Rounded.Inventory2, contentDescription = null, modifier = Modifier.size(16.dp))
                            },
                            colors = FilterChipDefaults.filterChipColors(
                                selectedContainerColor = MaterialTheme.colorScheme.primaryContainer,
                                selectedLabelColor = MaterialTheme.colorScheme.primary,
                                selectedLeadingIconColor = MaterialTheme.colorScheme.primary
                            ),
                            modifier = Modifier.testTag("store_filter_in_stock")
                        )
                        FilterChip(
                            selected = showBudgetLimit || maxUnitPrice != null || maxShippingFee != null,
                            onClick = { showBudgetLimit = !showBudgetLimit },
                            label = { Text("Batas Rupiah") },
                            leadingIcon = {
                                Icon(Icons.Rounded.FilterAlt, contentDescription = null, modifier = Modifier.size(16.dp))
                            },
                            colors = FilterChipDefaults.filterChipColors(
                                selectedContainerColor = MaterialTheme.colorScheme.primaryContainer,
                                selectedLabelColor = MaterialTheme.colorScheme.primary,
                                selectedLeadingIconColor = MaterialTheme.colorScheme.primary
                            ),
                            modifier = Modifier.testTag("store_filter_budget")
                        )
                    }

                    AnimatedVisibility(visible = showBudgetLimit) {
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = MaterialTheme.colorScheme.surface,
                            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.75f))
                        ) {
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(10.dp),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                OutlinedTextField(
                                    value = maxPriceInput,
                                    onValueChange = { maxPriceInput = it.filter { c -> c.isDigit() }.take(7) },
                                    label = { Text("Maks /${item.unit}") },
                                    placeholder = { Text("cth 40000") },
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                    shape = RoundedCornerShape(12.dp),
                                    modifier = Modifier.weight(1f)
                                )
                                OutlinedTextField(
                                    value = maxShippingInput,
                                    onValueChange = { maxShippingInput = it.filter { c -> c.isDigit() }.take(6) },
                                    label = { Text("Maks ongkir") },
                                    placeholder = { Text("cth 10000") },
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                    shape = RoundedCornerShape(12.dp),
                                    modifier = Modifier.weight(1f)
                                )
                            }
                        }
                    }
                    Spacer(modifier = Modifier.height(2.dp))
                }
            }

            // Store Offer Cards or Empty Filter State
            if (sortedOffers.isEmpty()) {
                item {
                    Surface(
                        shape = RoundedCornerShape(18.dp),
                        color = MaterialTheme.colorScheme.surface,
                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.7f)),
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp, vertical = 10.dp)
                    ) {
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(20.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            Text(
                                text = "Belum ada toko yang cocok dengan filter",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                            )
                            Text(
                                text = "Coba longgarkan batas harga, ongkir, atau jam antar.",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            if (hasActiveFilters) {
                                Button(
                                    onClick = {
                                        onlyFreeShipping = false
                                        onlyOnTime = false
                                        onlyInStock = false
                                        maxPriceInput = ""
                                        maxShippingInput = ""
                                    },
                                    shape = RoundedCornerShape(50)
                                ) {
                                    Icon(Icons.Rounded.Refresh, contentDescription = null, modifier = Modifier.size(16.dp))
                                    Spacer(modifier = Modifier.width(6.dp))
                                    Text("Reset Filter")
                                }
                            }
                        }
                    }
                }
            } else {
                itemsIndexed(
                    items = sortedOffers,
                    key = { _, offer -> "${item.key}_${offer.store.id}" }
                ) { _, offer ->
                    val isCheapest = offer.inStock && offer.price == cheapestInStockPrice
                    Box(modifier = Modifier.padding(horizontal = 16.dp, vertical = 5.dp)) {
                        StorePriceOfferCard(
                            item = item,
                            offer = offer,
                            isCheapest = isCheapest,
                            isLate = offer.store.defaultDeliveryHour > deadlineHour,
                            onChatWhatsApp = {
                                val msg = "Halo ${offer.store.name}, saya mau tanya stok ${item.name} harga ${formatRupiah(offer.price)}/${item.unit} untuk besok pagi."
                                val uri = Uri.parse("https://wa.me/${offer.store.phoneWa}?text=${Uri.encode(msg)}")
                                runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, uri)) }
                            }
                        )
                    }
                }
            }
        }

        // Sticky Bottom Action Bar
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
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(50.dp)
                        .testTag("ingredient_stores_open_agent")
                ) {
                    Icon(Icons.Rounded.AutoAwesome, contentDescription = null, modifier = Modifier.size(18.dp))
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Hitung Margin & Pesan via Agen",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                    )
                }
            }
        }
    }
}

@Composable
private fun SummaryStatCard(
    label: String,
    value: String,
    valueColor: Color,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(16.dp),
        color = MaterialTheme.colorScheme.surface,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.72f))
    ) {
        Column(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 10.dp),
            verticalArrangement = Arrangement.spacedBy(2.dp)
        ) {
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 1
            )
            Text(
                text = value,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                color = valueColor,
                maxLines = 1
            )
        }
    }
}

@Composable
private fun StorePriceOfferCard(
    item: IngredientCatalogItem,
    offer: MockStoreSimulator.IngredientStoreOffer,
    isCheapest: Boolean,
    isLate: Boolean,
    onChatWhatsApp: () -> Unit
) {
    val isUp = offer.changePercent > 0
    val isDown = offer.changePercent < 0

    val trendBg = when {
        isUp -> MaterialTheme.colorScheme.errorContainer
        isDown -> MaterialTheme.colorScheme.primaryContainer
        else -> MaterialTheme.colorScheme.surfaceVariant
    }
    val trendFg = when {
        isUp -> MaterialTheme.colorScheme.error
        isDown -> EmeraldPrimary
        else -> MaterialTheme.colorScheme.onSurfaceVariant
    }
    val trendIcon = when {
        isUp -> Icons.AutoMirrored.Rounded.TrendingUp
        isDown -> Icons.AutoMirrored.Rounded.TrendingDown
        else -> Icons.AutoMirrored.Rounded.TrendingFlat
    }
    val trendLabel = when {
        isUp -> "Naik +${offer.changePercent}%"
        isDown -> "Turun ${offer.changePercent}%"
        else -> "Stabil"
    }

    val stockBg = when {
        !offer.inStock -> MaterialTheme.colorScheme.errorContainer.copy(alpha = 0.85f)
        offer.stockLabel.contains("Terbatas") -> GoldTertiary.copy(alpha = 0.25f)
        else -> MaterialTheme.colorScheme.secondaryContainer.copy(alpha = 0.7f)
    }
    val stockFg = when {
        !offer.inStock -> MaterialTheme.colorScheme.error
        offer.stockLabel.contains("Terbatas") -> Color(0xFF7A5600)
        else -> MaterialTheme.colorScheme.primary
    }

    Surface(
        shape = RoundedCornerShape(20.dp),
        color = if (offer.inStock) MaterialTheme.colorScheme.surface
        else MaterialTheme.colorScheme.surface.copy(alpha = 0.65f),
        border = BorderStroke(
            width = if (isCheapest) 1.5.dp else 1.dp,
            color = if (isCheapest) MaterialTheme.colorScheme.primary
            else MaterialTheme.colorScheme.outline.copy(alpha = 0.75f)
        ),
        shadowElevation = if (isCheapest) 3.dp else 1.dp,
        modifier = Modifier
            .fillMaxWidth()
            .testTag("store_offer_card_${offer.store.id}")
    ) {
        Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.Top
            ) {
                Row(
                    modifier = Modifier.weight(1f),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(RoundedCornerShape(12.dp))
                            .background(
                                if (isCheapest) MaterialTheme.colorScheme.primaryContainer
                                else MaterialTheme.colorScheme.surfaceVariant
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Storefront,
                            contentDescription = null,
                            tint = if (isCheapest) MaterialTheme.colorScheme.primary
                            else MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(21.dp)
                        )
                    }
                    Spacer(modifier = Modifier.width(10.dp))
                    Column {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Text(
                                text = offer.store.name,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold),
                                color = MaterialTheme.colorScheme.onSurface
                            )
                            if (isCheapest) {
                                Surface(
                                    shape = RoundedCornerShape(50),
                                    color = MaterialTheme.colorScheme.primary
                                ) {
                                    Row(
                                        modifier = Modifier.padding(horizontal = 7.dp, vertical = 2.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(2.dp)
                                    ) {
                                        Icon(
                                            Icons.Rounded.Verified,
                                            contentDescription = null,
                                            tint = Color.White,
                                            modifier = Modifier.size(11.dp)
                                        )
                                        Text(
                                            text = "Termurah",
                                            style = MaterialTheme.typography.labelSmall.copy(
                                                fontWeight = FontWeight.Bold,
                                                fontSize = 9.5.sp
                                            ),
                                            color = Color.White
                                        )
                                    }
                                }
                            }
                        }
                        Spacer(modifier = Modifier.height(2.dp))
                        Surface(shape = RoundedCornerShape(50), color = stockBg) {
                            Text(
                                text = offer.stockLabel,
                                style = MaterialTheme.typography.labelSmall.copy(
                                    fontWeight = FontWeight.SemiBold,
                                    fontSize = 10.sp
                                ),
                                color = stockFg,
                                modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                            )
                        }
                    }
                }

                // Price + Trend Status Pill
                Column(horizontalAlignment = Alignment.End) {
                    Text(
                        text = "${formatRupiah(offer.price)}/${item.unit}",
                        style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                        color = if (isCheapest) MaterialTheme.colorScheme.primary
                        else MaterialTheme.colorScheme.onSurface
                    )
                    Spacer(modifier = Modifier.height(3.dp))
                    Surface(shape = RoundedCornerShape(50), color = trendBg) {
                        Row(
                            modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(3.dp)
                        ) {
                            Icon(
                                imageVector = trendIcon,
                                contentDescription = null,
                                tint = trendFg,
                                modifier = Modifier.size(13.dp)
                            )
                            Text(
                                text = trendLabel,
                                style = MaterialTheme.typography.labelSmall.copy(
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 10.5.sp
                                ),
                                color = trendFg
                            )
                        }
                    }
                }
            }

            HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.55f))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                Icons.Rounded.Schedule,
                                contentDescription = null,
                                tint = if (isLate) MaterialTheme.colorScheme.error
                                else MaterialTheme.colorScheme.onSurfaceVariant,
                                modifier = Modifier.size(13.dp)
                            )
                            Spacer(modifier = Modifier.width(3.dp))
                            Text(
                                text = "Antar ${formatHour(offer.store.defaultDeliveryHour)}" + if (isLate) " (Telat)" else "",
                                style = MaterialTheme.typography.labelSmall.copy(
                                    fontWeight = if (isLate) FontWeight.Bold else FontWeight.Normal
                                ),
                                color = if (isLate) MaterialTheme.colorScheme.error
                                else MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                Icons.Rounded.LocalShipping,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.onSurfaceVariant,
                                modifier = Modifier.size(13.dp)
                            )
                            Spacer(modifier = Modifier.width(3.dp))
                            Text(
                                text = if (offer.store.defaultShippingFee == 0L) "Gratis ongkir"
                                else "Ongkir ${formatRupiah(offer.store.defaultShippingFee)}",
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                    if (offer.previousPrice != offer.price) {
                        Text(
                            text = "Harga kemarin: ${formatRupiah(offer.previousPrice)}/${item.unit}",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.85f)
                        )
                    }
                }

                IconButton(
                    onClick = onChatWhatsApp,
                    enabled = offer.inStock,
                    modifier = Modifier.testTag("store_offer_wa_${offer.store.id}")
                ) {
                    Box(
                        modifier = Modifier
                            .size(36.dp)
                            .clip(CircleShape)
                            .background(
                                if (offer.inStock) MaterialTheme.colorScheme.primaryContainer
                                else MaterialTheme.colorScheme.surfaceVariant
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Chat,
                            contentDescription = "Chat WhatsApp ${offer.store.name}",
                            tint = if (offer.inStock) MaterialTheme.colorScheme.primary
                            else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f),
                            modifier = Modifier.size(18.dp)
                        )
                    }
                }
            }
        }
    }
}
