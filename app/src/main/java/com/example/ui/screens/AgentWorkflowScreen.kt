package com.example.ui.screens

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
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
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Chat
import androidx.compose.material.icons.rounded.ContentCopy
import androidx.compose.material.icons.rounded.ExpandLess
import androidx.compose.material.icons.rounded.ExpandMore
import androidx.compose.material.icons.rounded.GppMaybe
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material.icons.rounded.PlayArrow
import androidx.compose.material.icons.rounded.Science
import androidx.compose.material.icons.rounded.Security
import androidx.compose.material.icons.rounded.Share
import androidx.compose.material.icons.rounded.Storefront
import androidx.compose.material.icons.rounded.VerifiedUser
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.domain.ApprovalStatus
import com.example.domain.DeterministicEngine
import com.example.domain.ScenarioType
import com.example.ui.JinawiUiState
import com.example.ui.JinawiViewModel
import com.example.ui.components.SubScreenTopBar
import com.example.ui.components.formatHour
import com.example.ui.components.formatKg
import com.example.ui.components.formatPercent
import com.example.ui.components.formatRupiah
import com.example.ui.theme.EmeraldPrimary

@Composable
fun AgentWorkflowScreen(
    state: JinawiUiState,
    viewModel: JinawiViewModel,
    onBack: () -> Unit,
    onOpenCompare: () -> Unit,
    contentPadding: PaddingValues = PaddingValues()
) {
    val context = LocalContext.current
    val run = state.activeRun
    var scenarioExpanded by remember { mutableStateOf(false) }
    var waParserExpanded by remember { mutableStateOf(false) }
    var traceExpanded by remember { mutableStateOf(false) }
    var chatExpanded by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(top = contentPadding.calculateTopPadding())
    ) {
        SubScreenTopBar(
            title = "Penjaga Margin & Agen",
            subtitle = "Alur 2 gerbang • G1 hubungi toko • G2 pesan final",
            onBack = onBack
        )

        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = 16.dp,
                end = 16.dp,
                top = 6.dp,
                bottom = contentPadding.calculateBottomPadding() + 36.dp
            ),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            // STEP 1: Tulis Pesananmu
            item {
                Surface(
                    shape = RoundedCornerShape(22.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.85f)),
                    shadowElevation = 2.dp
                ) {
                    Column(
                        modifier = Modifier.padding(16.dp),
                        verticalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        StepHeader(
                            number = 1,
                            title = "Tulis Pesananmu",
                            subtitle = "Agen otomatis menghitung bahan dari resep tersimpan"
                        )

                        OutlinedTextField(
                            value = state.orderPromptText,
                            onValueChange = viewModel::updateOrderPrompt,
                            placeholder = { Text("Contoh: Besok 150 nasi kotak ayam goreng, sebelum jam 06.00") },
                            maxLines = 3,
                            colors = agentFieldColors(),
                            shape = RoundedCornerShape(16.dp),
                            modifier = Modifier
                                .fillMaxWidth()
                                .testTag("agent_prompt_input")
                        )

                        Button(
                            onClick = { viewModel.runProcurementFromPrompt() },
                            enabled = !state.isAgentRunning,
                            shape = RoundedCornerShape(50),
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(50.dp)
                                .testTag("agent_run_button")
                        ) {
                            if (state.isAgentRunning) {
                                CircularProgressIndicator(
                                    color = MaterialTheme.colorScheme.onPrimary,
                                    strokeWidth = 2.dp,
                                    modifier = Modifier.size(18.dp)
                                )
                            } else {
                                Icon(Icons.Rounded.PlayArrow, contentDescription = null, modifier = Modifier.size(20.dp))
                            }
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(
                                text = if (state.isAgentRunning) "Menghitung..." else "Cari Harga & Hitung Margin",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                            )
                        }

                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            OutlinedButton(
                                onClick = onOpenCompare,
                                shape = RoundedCornerShape(50),
                                border = BorderStroke(1.dp, MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)),
                                modifier = Modifier
                                    .weight(1f)
                                    .height(48.dp)
                                    .testTag("agent_open_compare_button")
                            ) {
                                Icon(
                                    Icons.Rounded.Storefront,
                                    contentDescription = null,
                                    modifier = Modifier.size(17.dp)
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Text("Bandingkan Paket", maxLines = 1, fontSize = 12.5.sp)
                            }
                            OutlinedButton(
                                onClick = { scenarioExpanded = !scenarioExpanded },
                                shape = RoundedCornerShape(50),
                                border = BorderStroke(
                                    1.dp,
                                    if (scenarioExpanded) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)
                                ),
                                modifier = Modifier
                                    .height(48.dp)
                                    .testTag("toggle_scenario_panel")
                            ) {
                                Icon(
                                    Icons.Rounded.Science,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(5.dp))
                                Text(
                                    text = "Simulasi ${state.selectedScenario.code}",
                                    maxLines = 1,
                                    fontSize = 12.5.sp
                                )
                                Icon(
                                    imageVector = if (scenarioExpanded) Icons.Rounded.ExpandLess else Icons.Rounded.ExpandMore,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                            }
                        }

                        // Collapsible Scenario Test Panel A-E (cleanly tucked away unless opened)
                        AnimatedVisibility(visible = scenarioExpanded) {
                            Surface(
                                shape = RoundedCornerShape(16.dp),
                                color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f),
                                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.8f))
                            ) {
                                Column(
                                    modifier = Modifier.padding(12.dp),
                                    verticalArrangement = Arrangement.spacedBy(8.dp)
                                ) {
                                    Text(
                                        text = "Pilih Skenario Uji (Demo)",
                                        style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
                                        color = MaterialTheme.colorScheme.onSurface
                                    )
                                    Row(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .horizontalScroll(rememberScrollState()),
                                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                                    ) {
                                        ScenarioType.entries.forEach { scenario ->
                                            val selected = state.selectedScenario == scenario
                                            FilterChip(
                                                selected = selected,
                                                onClick = { viewModel.selectScenario(scenario) },
                                                label = {
                                                    Text(
                                                        text = "${scenario.code}. ${scenario.title}",
                                                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold)
                                                    )
                                                },
                                                colors = FilterChipDefaults.filterChipColors(
                                                    selectedContainerColor = MaterialTheme.colorScheme.primary,
                                                    selectedLabelColor = MaterialTheme.colorScheme.onPrimary
                                                ),
                                                border = FilterChipDefaults.filterChipBorder(
                                                    enabled = true,
                                                    selected = selected,
                                                    borderColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)
                                                ),
                                                modifier = Modifier.testTag("scenario_chip_${scenario.code}")
                                            )
                                        }
                                    }
                                    Text(
                                        text = state.selectedScenario.description,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                            }
                        }
                    }
                }
            }

            if (run != null) {
                // STEP 2: GERBANG 1 (L1) — Pilih & Hubungi Toko
                item {
                    val distinctStores = run.quotes.map { it.store }.distinctBy { it.id }
                    val selectedCount = run.selectedStoreIds.size
                    val channelLabel = state.profile.whatsappMode.code
                    Surface(
                        shape = RoundedCornerShape(22.dp),
                        color = MaterialTheme.colorScheme.surface,
                        border = BorderStroke(
                            width = if (run.gate1Approved) 1.5.dp else 2.dp,
                            color = if (run.gate1Approved) EmeraldPrimary.copy(alpha = 0.65f)
                            else MaterialTheme.colorScheme.primary.copy(alpha = 0.55f)
                        ),
                        shadowElevation = 2.dp
                    ) {
                        Column(
                            modifier = Modifier.padding(16.dp),
                            verticalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            StepHeader(
                                number = 2,
                                title = "Gerbang 1: Hubungi Toko",
                                subtitle = "Level L1 • konfirmasi toko yang boleh ditanyai agen",
                                trailing = {
                                    Surface(
                                        shape = RoundedCornerShape(50),
                                        color = if (run.gate1Approved) MaterialTheme.colorScheme.primaryContainer
                                        else MaterialTheme.colorScheme.secondaryContainer
                                    ) {
                                        Text(
                                            text = if (run.gate1Approved) "G1 Disetujui" else "Mode: $channelLabel",
                                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                            color = MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                                        )
                                    }
                                }
                            )

                            if (!run.gate1Approved) {
                                Text(
                                    text = "Rekomendasi awal sudah dicentang. Ketuk chip untuk menambah atau mengurangi toko:",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }

                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .horizontalScroll(rememberScrollState()),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                distinctStores.forEach { store ->
                                    val selected = store.id in run.selectedStoreIds
                                    FilterChip(
                                        selected = selected,
                                        onClick = { viewModel.toggleStoreForGate1(store.id) },
                                        label = {
                                            val suffix = if (store.id in run.recommendedStoreIds) " ★" else ""
                                            Text(
                                                text = "${store.name}$suffix",
                                                style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold)
                                            )
                                        },
                                        colors = FilterChipDefaults.filterChipColors(
                                            selectedContainerColor = MaterialTheme.colorScheme.primary,
                                            selectedLabelColor = MaterialTheme.colorScheme.onPrimary
                                        ),
                                        border = FilterChipDefaults.filterChipBorder(
                                            enabled = true,
                                            selected = selected,
                                            borderColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)
                                        ),
                                        modifier = Modifier.testTag("gate1_store_${store.id}")
                                    )
                                }
                            }

                            Button(
                                onClick = viewModel::approveGate1AndChatStores,
                                enabled = selectedCount > 0 && !run.gate1Approved,
                                shape = RoundedCornerShape(50),
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(50.dp)
                                    .testTag("gate1_approve_button")
                            ) {
                                Icon(
                                    imageVector = if (run.gate1Approved) Icons.Rounded.VerifiedUser else Icons.Rounded.Chat,
                                    contentDescription = null,
                                    modifier = Modifier.size(18.dp)
                                )
                                Spacer(modifier = Modifier.width(8.dp))
                                Text(
                                    text = if (run.gate1Approved) "Gerbang 1 Disetujui ($selectedCount Toko)"
                                    else "Setujui & Hubungi $selectedCount Toko (G1)",
                                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                                )
                            }

                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f)
                            ) {
                                Text(
                                    text = "Agen hanya bertanya harga & stok (belum memesan). Pemesanan mengikat baru dikirim setelah Gerbang 2 disetujui.",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 8.dp)
                                )
                            }
                        }
                    }
                }

                if (run.gate1Approved) {
                    // STEP 3: Obrolan Agen-Toko & Penawaran
                    item {
                        val visibleMessages = if (chatExpanded || run.chatTranscript.size <= 4) {
                            run.chatTranscript
                        } else {
                            run.chatTranscript.take(4)
                        }
                        Surface(
                            shape = RoundedCornerShape(22.dp),
                            color = MaterialTheme.colorScheme.surface,
                            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.85f)),
                            shadowElevation = 2.dp
                        ) {
                            Column(
                                modifier = Modifier.padding(16.dp),
                                verticalArrangement = Arrangement.spacedBy(10.dp)
                            ) {
                                StepHeader(
                                    number = 3,
                                    title = "Obrolan & Penawaran",
                                    subtitle = "Balasan toko dibaca sebagai DATA pasif • maks 2 putaran tawar",
                                    trailing = {
                                        Surface(
                                            shape = RoundedCornerShape(50),
                                            color = MaterialTheme.colorScheme.primaryContainer
                                        ) {
                                            Text(
                                                text = "kanal: ${run.activeChannelCode}",
                                                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                                color = MaterialTheme.colorScheme.primary,
                                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                                            )
                                        }
                                    }
                                )

                                run.channelFallbackNotice?.let { notice ->
                                    Surface(
                                        shape = RoundedCornerShape(12.dp),
                                        color = MaterialTheme.colorScheme.secondaryContainer.copy(alpha = 0.8f),
                                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.28f))
                                    ) {
                                        Text(
                                            text = notice,
                                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                                            color = MaterialTheme.colorScheme.onSecondaryContainer,
                                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 8.dp)
                                        )
                                    }
                                }

                                visibleMessages.forEach { msg ->
                                    ChatBubbleRow(message = msg)
                                }

                                if (run.chatTranscript.size > 4) {
                                    OutlinedButton(
                                        onClick = { chatExpanded = !chatExpanded },
                                        shape = RoundedCornerShape(50),
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .height(48.dp)
                                            .testTag("toggle_chat_transcript_button")
                                    ) {
                                        Text(
                                            text = if (chatExpanded) "Ringkas Obrolan"
                                            else "Lihat semua ${run.chatTranscript.size} pesan",
                                            style = MaterialTheme.typography.labelLarge
                                        )
                                    }
                                }
                            }
                        }
                    }

                // STEP 4: Cek Modal per Porsi
                item {
                    val bd = run.breakdown
                    val over = bd.isOverLimit
                    Surface(
                        shape = RoundedCornerShape(22.dp),
                        color = MaterialTheme.colorScheme.surface,
                        border = BorderStroke(
                            width = 1.5.dp,
                            color = if (over) MaterialTheme.colorScheme.error.copy(alpha = 0.55f)
                            else MaterialTheme.colorScheme.primary.copy(alpha = 0.5f)
                        ),
                        shadowElevation = 2.dp
                    ) {
                        Column(
                            modifier = Modifier.padding(16.dp),
                            verticalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            StepHeader(
                                number = 4,
                                title = "Modal per Porsi",
                                subtitle = "${run.portions} porsi • harga jual ${formatRupiah(bd.sellPricePerPortion)}",
                                isError = over,
                                trailing = {
                                    Surface(
                                        shape = RoundedCornerShape(50),
                                        color = if (over) MaterialTheme.colorScheme.errorContainer
                                        else MaterialTheme.colorScheme.primaryContainer
                                    ) {
                                        Text(
                                            text = formatPercent(bd.costRatio),
                                            style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.ExtraBold),
                                            color = if (over) MaterialTheme.colorScheme.error
                                            else MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.padding(horizontal = 12.dp, vertical = 5.dp)
                                        )
                                    }
                                }
                            )

                            MarginRatioBar(
                                costRatio = bd.costRatio,
                                maxCostRatio = bd.maxCostRatio,
                                isOverLimit = over
                            )

                            Surface(
                                shape = RoundedCornerShape(16.dp),
                                color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.35f)
                            ) {
                                Column(
                                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 10.dp),
                                    verticalArrangement = Arrangement.spacedBy(6.dp)
                                ) {
                                    bd.items.forEach { (name, perPortion) ->
                                        Row(
                                            modifier = Modifier.fillMaxWidth(),
                                            horizontalArrangement = Arrangement.SpaceBetween
                                        ) {
                                            Text(
                                                text = name,
                                                style = MaterialTheme.typography.bodyMedium,
                                                color = MaterialTheme.colorScheme.onSurfaceVariant
                                            )
                                            Text(
                                                text = formatRupiah(perPortion),
                                                style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold)
                                            )
                                        }
                                    }
                                    Row(
                                        modifier = Modifier.fillMaxWidth(),
                                        horizontalArrangement = Arrangement.SpaceBetween
                                    ) {
                                        Text(
                                            text = "Biaya tetap bumbu & kemasan",
                                            style = MaterialTheme.typography.bodyMedium,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant
                                        )
                                        Text(
                                            text = formatRupiah(bd.fixedCostPerPortion),
                                            style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold)
                                        )
                                    }
                                    HorizontalDivider(
                                        modifier = Modifier.padding(vertical = 2.dp),
                                        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.8f)
                                    )
                                    Row(
                                        modifier = Modifier.fillMaxWidth(),
                                        horizontalArrangement = Arrangement.SpaceBetween,
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        Column {
                                            Text(
                                                text = "Total modal / porsi",
                                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                                            )
                                            Text(
                                                text = "Batas aman ${formatRupiah(bd.maxAllowedCost)} (${(bd.maxCostRatio * 100).toInt()}%)",
                                                style = MaterialTheme.typography.labelSmall,
                                                color = MaterialTheme.colorScheme.onSurfaceVariant
                                            )
                                        }
                                        Text(
                                            text = formatRupiah(bd.totalCostPerPortion),
                                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                                            color = if (over) MaterialTheme.colorScheme.error
                                            else MaterialTheme.colorScheme.primary
                                        )
                                    }
                                }
                            }

                            Surface(
                                shape = RoundedCornerShape(14.dp),
                                color = if (over) MaterialTheme.colorScheme.errorContainer.copy(alpha = 0.7f)
                                else MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.7f)
                            ) {
                                Text(
                                    text = if (over) {
                                        "Melebihi batas ${formatRupiah(bd.excessPerPortion)}/porsi (${formatRupiah(bd.excessPerPortion * run.portions)}/hari). Ketuk solusi hemat di bawah agar untung tetap aman."
                                    } else {
                                        "Modal sudah aman di bawah batas ${(bd.maxCostRatio * 100).toInt()}%. Kamu bisa langsung lanjut menyetujui Gerbang 2 di Langkah 5."
                                    },
                                    style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                                    color = if (over) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 10.dp)
                                )
                            }
                        }
                    }
                }

                // STEP 3: Opsi Penyelamatan Margin
                item {
                    val over = run.breakdown.isOverLimit
                    Surface(
                        shape = RoundedCornerShape(22.dp),
                        color = MaterialTheme.colorScheme.surface,
                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.85f)),
                        shadowElevation = 2.dp
                    ) {
                        Column(
                            modifier = Modifier.padding(16.dp),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            StepHeader(
                                number = 4,
                                title = if (over) "Solusi Hemat Margin" else "Opsi Hemat Tambahan",
                                subtitle = if (over) "Ketuk paket atau opsi di bawah untuk menurunkan modal"
                                else "Opsional — modal saat ini sudah sesuai target"
                            )

                            // Equal-height Smart Combo Cards
                            Row(
                                horizontalArrangement = Arrangement.spacedBy(10.dp),
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(IntrinsicSize.Min)
                            ) {
                                run.rescueCombos.forEach { combo ->
                                    RescueComboCard(
                                        combo = combo,
                                        active = run.appliedRescueIds == combo.optionIds.toSet(),
                                        onClick = { viewModel.applyRescueCombo(combo.optionIds) },
                                        modifier = Modifier.weight(1f)
                                    )
                                }
                            }

                            run.rescueOptions.forEach { opt ->
                                RescueOptionCard(
                                    option = opt,
                                    selected = opt.id in run.appliedRescueIds,
                                    onClick = { viewModel.toggleRescueOption(opt.id) }
                                )
                            }
                        }
                    }
                }

                // STEP 4: Tinjau & Setujui Belanja
                item {
                    Surface(
                        shape = RoundedCornerShape(22.dp),
                        color = MaterialTheme.colorScheme.surface,
                        border = BorderStroke(
                            width = 2.dp,
                            color = when (run.approvalStatus) {
                                ApprovalStatus.CONFIRMED -> EmeraldPrimary
                                ApprovalStatus.MISMATCH_HELD -> MaterialTheme.colorScheme.error
                                else -> MaterialTheme.colorScheme.primary.copy(alpha = 0.5f)
                            }
                        ),
                        shadowElevation = 3.dp
                    ) {
                        Column(
                            modifier = Modifier.padding(16.dp),
                            verticalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            StepHeader(
                                number = 5,
                                title = "Gerbang 2: Setujui & Pesan",
                                subtitle = "Level L2 • periksa keranjang, margin & hash sebelum pesan final",
                                isError = run.approvalStatus == ApprovalStatus.MISMATCH_HELD,
                                trailing = {
                                    Surface(
                                        shape = RoundedCornerShape(50),
                                        color = when (run.approvalStatus) {
                                            ApprovalStatus.CONFIRMED -> MaterialTheme.colorScheme.primaryContainer
                                            ApprovalStatus.MISMATCH_HELD -> MaterialTheme.colorScheme.errorContainer
                                            else -> MaterialTheme.colorScheme.secondaryContainer
                                        }
                                    ) {
                                        Text(
                                            text = run.approvalStatus.label,
                                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                            color = if (run.approvalStatus == ApprovalStatus.MISMATCH_HELD)
                                                MaterialTheme.colorScheme.error
                                            else MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                                        )
                                    }
                                }
                            )

                            // Cart lines
                            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                run.items.forEach { item ->
                                    val qtyDisplay = DeterministicEngine.formatQtyPlain(item.quantityKg, item.unitLabel)
                                    Surface(
                                        shape = RoundedCornerShape(14.dp),
                                        color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.35f),
                                        border = BorderStroke(
                                            1.dp,
                                            if (item.purchaseOptions.size > 1) MaterialTheme.colorScheme.primary.copy(alpha = 0.24f)
                                            else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.14f)
                                        )
                                    ) {
                                        Column(
                                            modifier = Modifier
                                                .fillMaxWidth()
                                                .padding(start = 12.dp, end = 6.dp, top = 8.dp, bottom = 10.dp),
                                            verticalArrangement = Arrangement.spacedBy(8.dp)
                                        ) {
                                            Row(
                                                modifier = Modifier.fillMaxWidth(),
                                                horizontalArrangement = Arrangement.SpaceBetween,
                                                verticalAlignment = Alignment.CenterVertically
                                            ) {
                                                Column(modifier = Modifier.weight(1f)) {
                                                    Text(
                                                        text = "${item.ingredientName} ($qtyDisplay)",
                                                        style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Bold)
                                                    )
                                                    Text(
                                                        text = "${item.storeName} • ${formatHour(item.deliveryHour)} • Ongkir ${formatRupiah(item.shippingFee)}",
                                                        style = MaterialTheme.typography.bodySmall,
                                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                                    )
                                                }
                                                Text(
                                                    text = formatRupiah(item.lineTotalWithShipping),
                                                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.ExtraBold)
                                                )
                                                IconButton(
                                                    onClick = {
                                                        val msg = viewModel.buildQuoteMessageFor(item)
                                                        val firstStore = run.quotes.firstOrNull { it.store.id == item.storeId }?.store
                                                        if (firstStore != null) {
                                                            val uri = viewModel.buildWhatsAppQuoteUri(firstStore, msg)
                                                            runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, uri)) }
                                                        }
                                                    },
                                                    modifier = Modifier.testTag("wa_send_${item.ingredientKey}")
                                                ) {
                                                    Box(
                                                        modifier = Modifier
                                                            .size(34.dp)
                                                            .clip(CircleShape)
                                                            .background(MaterialTheme.colorScheme.primaryContainer),
                                                        contentAlignment = Alignment.Center
                                                    ) {
                                                        Icon(
                                                            imageVector = Icons.Rounded.Chat,
                                                            contentDescription = "Kirim lewat WhatsApp",
                                                            tint = MaterialTheme.colorScheme.primary,
                                                            modifier = Modifier.size(16.dp)
                                                        )
                                                    }
                                                }
                                            }

                                            if (item.purchaseOptions.size > 1) {
                                                val chosenOption = item.purchaseOptions.firstOrNull { it.id == item.purchaseOptionId }
                                                Column(
                                                    modifier = Modifier.padding(end = 6.dp),
                                                    verticalArrangement = Arrangement.spacedBy(4.dp)
                                                ) {
                                                    Text(
                                                        text = "Pilih bentuk beli (bisa diubah sesuai kenyamanan dapur):",
                                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                                    )
                                                    Row(
                                                        modifier = Modifier
                                                            .fillMaxWidth()
                                                            .horizontalScroll(rememberScrollState()),
                                                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                                                    ) {
                                                        item.purchaseOptions.forEach { opt ->
                                                            val isSelected = opt.id == item.purchaseOptionId
                                                            FilterChip(
                                                                selected = isSelected,
                                                                onClick = {
                                                                    if (!isSelected) {
                                                                        viewModel.selectPurchaseFormat(item.ingredientKey, opt.id)
                                                                    }
                                                                },
                                                                label = {
                                                                    val star = if (opt.isAiRecommended) " ★" else ""
                                                                    Text(
                                                                        text = "${opt.shortLabel}$star",
                                                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold)
                                                                    )
                                                                },
                                                                colors = FilterChipDefaults.filterChipColors(
                                                                    selectedContainerColor = MaterialTheme.colorScheme.primary,
                                                                    selectedLabelColor = MaterialTheme.colorScheme.onPrimary
                                                                ),
                                                                border = FilterChipDefaults.filterChipBorder(
                                                                    enabled = true,
                                                                    selected = isSelected,
                                                                    borderColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)
                                                                ),
                                                                modifier = Modifier.testTag("format_${item.ingredientKey}_${opt.id}")
                                                            )
                                                        }
                                                    }
                                                    chosenOption?.let { opt ->
                                                        Text(
                                                            text = opt.note,
                                                            style = MaterialTheme.typography.labelSmall,
                                                            color = if (opt.isAiRecommended) {
                                                                MaterialTheme.colorScheme.primary
                                                            } else {
                                                                MaterialTheme.colorScheme.onSurfaceVariant
                                                            }
                                                        )
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.8f))
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = "Total Belanja",
                                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
                                )
                                Text(
                                    text = formatRupiah(run.totalSpend),
                                    style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.ExtraBold),
                                    color = if (run.exceedsDailyCap) MaterialTheme.colorScheme.error
                                    else MaterialTheme.colorScheme.primary
                                )
                            }

                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(6.dp)
                            ) {
                                Icon(
                                    Icons.Rounded.Lock,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(14.dp)
                                )
                                Text(
                                    text = "Terkunci SHA-256 (${run.cartHash.take(12)}…) • tidak pernah bayar otomatis",
                                    style = MaterialTheme.typography.labelSmall.copy(fontFamily = FontFamily.Monospace),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }

                            // Scenario C Mismatch Hold Controls
                            run.mismatch?.let { mm ->
                                Surface(
                                    shape = RoundedCornerShape(16.dp),
                                    color = MaterialTheme.colorScheme.errorContainer
                                ) {
                                    Column(
                                        modifier = Modifier.padding(12.dp),
                                        verticalArrangement = Arrangement.spacedBy(8.dp)
                                    ) {
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Icon(Icons.Rounded.GppMaybe, contentDescription = null, tint = MaterialTheme.colorScheme.error)
                                            Spacer(modifier = Modifier.width(6.dp))
                                            Text(
                                                text = "Konfirmasi Toko Berbeda — Ditahan!",
                                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                                                color = MaterialTheme.colorScheme.error
                                            )
                                        }
                                        Text(
                                            text = "${mm.storeName} mengonfirmasi ${mm.ingredientName} ${formatRupiah(mm.confirmedUnitPrice)}/kg (sebelumnya ${formatRupiah(mm.expectedUnitPrice)}/kg). Selisih ${formatRupiah(mm.deltaRupiah)}.",
                                            style = MaterialTheme.typography.bodySmall,
                                            color = MaterialTheme.colorScheme.onErrorContainer
                                        )
                                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                            Button(
                                                onClick = { viewModel.resolveMismatch(true) },
                                                shape = RoundedCornerShape(50),
                                                modifier = Modifier
                                                    .weight(1f)
                                                    .height(48.dp)
                                                    .testTag("mismatch_accept_button")
                                            ) { Text("Terima Selisih") }
                                            OutlinedButton(
                                                onClick = { viewModel.resolveMismatch(false) },
                                                shape = RoundedCornerShape(50),
                                                modifier = Modifier
                                                    .weight(1f)
                                                    .height(48.dp)
                                                    .testTag("mismatch_cancel_button")
                                            ) { Text("Batalkan") }
                                        }
                                    }
                                }
                            }

                            if (run.mismatch == null) {
                                OutlinedButton(
                                    onClick = onOpenCompare,
                                    shape = RoundedCornerShape(50),
                                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)),
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(48.dp)
                                        .testTag("gate2_open_compare_button")
                                ) {
                                    Icon(Icons.Rounded.Storefront, contentDescription = null, modifier = Modifier.size(17.dp))
                                    Spacer(modifier = Modifier.width(6.dp))
                                    Text("Bandingkan Paket (1 Toko vs Pecah)")
                                }

                                Button(
                                    onClick = viewModel::approveAndConfirmOrder,
                                    enabled = run.approvalStatus != ApprovalStatus.CONFIRMED && run.approvalStatus != ApprovalStatus.CANCELLED,
                                    shape = RoundedCornerShape(50),
                                    colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.primary),
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(52.dp)
                                        .testTag("approve_order_button")
                                ) {
                                    Icon(Icons.Rounded.VerifiedUser, contentDescription = null)
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        text = when (run.approvalStatus) {
                                            ApprovalStatus.CONFIRMED -> "Terkonfirmasi & Tercatat (G2)"
                                            ApprovalStatus.CANCELLED -> "Pesanan Dibatalkan"
                                            else -> "Setujui G2 & Pesan Final"
                                        },
                                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                                    )
                                }
                            }

                            // Approved Shopping List Checklist (generate_shopping_list L0)
                            val checklist = state.shoppingListText
                            if (run.approvalStatus == ApprovalStatus.CONFIRMED && !checklist.isNullOrBlank()) {
                                Surface(
                                    shape = RoundedCornerShape(18.dp),
                                    color = MaterialTheme.colorScheme.secondaryContainer.copy(alpha = 0.72f),
                                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.35f))
                                ) {
                                    Column(
                                        modifier = Modifier.padding(12.dp),
                                        verticalArrangement = Arrangement.spacedBy(8.dp)
                                    ) {
                                        Text(
                                            text = "Daftar Belanja Siap Kirim",
                                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                                            color = MaterialTheme.colorScheme.primary
                                        )
                                        Text(
                                            text = checklist,
                                            style = MaterialTheme.typography.bodySmall.copy(
                                                fontFamily = FontFamily.Monospace,
                                                lineHeight = 16.sp
                                            ),
                                            color = MaterialTheme.colorScheme.onSecondaryContainer
                                        )
                                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                            Button(
                                                onClick = {
                                                    val waUri = Uri.parse("https://wa.me/?text=${Uri.encode(checklist)}")
                                                    runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, waUri)) }
                                                },
                                                shape = RoundedCornerShape(50),
                                                modifier = Modifier
                                                    .weight(1f)
                                                    .height(48.dp)
                                                    .testTag("share_shopping_list_wa")
                                            ) {
                                                Icon(Icons.Rounded.Chat, contentDescription = null, modifier = Modifier.size(16.dp))
                                                Spacer(modifier = Modifier.width(6.dp))
                                                Text("Kirim WA", style = MaterialTheme.typography.labelLarge)
                                            }
                                            OutlinedButton(
                                                onClick = {
                                                    val shareIntent = Intent(Intent.ACTION_SEND).apply {
                                                        type = "text/plain"
                                                        putExtra(Intent.EXTRA_TEXT, checklist)
                                                    }
                                                    runCatching {
                                                        context.startActivity(Intent.createChooser(shareIntent, "Bagikan Daftar Belanja"))
                                                    }
                                                },
                                                shape = RoundedCornerShape(50),
                                                modifier = Modifier
                                                    .weight(1f)
                                                    .height(48.dp)
                                                    .testTag("share_shopping_list_sheet")
                                            ) {
                                                Icon(Icons.Rounded.Share, contentDescription = null, modifier = Modifier.size(16.dp))
                                                Spacer(modifier = Modifier.width(6.dp))
                                                Text("Bagikan", style = MaterialTheme.typography.labelLarge)
                                            }
                                            OutlinedButton(
                                                onClick = {
                                                    val cm = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                                                    cm.setPrimaryClip(ClipData.newPlainText("Daftar Belanja Jinawi", checklist))
                                                    Toast.makeText(context, "Daftar belanja disalin", Toast.LENGTH_SHORT).show()
                                                },
                                                shape = RoundedCornerShape(50),
                                                modifier = Modifier
                                                    .height(48.dp)
                                                    .testTag("copy_shopping_list_button")
                                            ) {
                                                Icon(
                                                    Icons.Rounded.ContentCopy,
                                                    contentDescription = "Salin daftar belanja",
                                                    modifier = Modifier.size(16.dp)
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

            // Collapsible Tools & Audit Log Section
            item {
                Spacer(modifier = Modifier.height(2.dp))
                Text(
                    text = "Alat Lanjutan",
                    style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(horizontal = 4.dp)
                )
            }

            // Manual WhatsApp Reply Parser powered by Gemini AI Logic
            item {
                Surface(
                    shape = RoundedCornerShape(20.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.8f))
                ) {
                    Column(modifier = Modifier.padding(14.dp)) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable { waParserExpanded = !waParserExpanded }
                                .padding(vertical = 4.dp)
                                .testTag("toggle_wa_parser"),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Box(
                                    modifier = Modifier
                                        .size(34.dp)
                                        .clip(CircleShape)
                                        .background(MaterialTheme.colorScheme.primaryContainer),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Icon(
                                        Icons.Rounded.Security,
                                        contentDescription = null,
                                        tint = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.size(18.dp)
                                    )
                                }
                                Spacer(modifier = Modifier.width(10.dp))
                                Column {
                                    Text(
                                        text = "Cek Balasan WA Toko (AI)",
                                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                                    )
                                    Text(
                                        text = "Ekstrak harga aman & cegah pesan manipulatif",
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                            }
                            Icon(
                                if (waParserExpanded) Icons.Rounded.ExpandLess else Icons.Rounded.ExpandMore,
                                contentDescription = "Buka atau tutup"
                            )
                        }
                        AnimatedVisibility(visible = waParserExpanded) {
                            val replyState = state.manualReplyState
                            Column(
                                modifier = Modifier.padding(top = 12.dp),
                                verticalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                OutlinedTextField(
                                    value = replyState.rawText,
                                    onValueChange = viewModel::updateManualReplyText,
                                    label = { Text("Tempel balasan chat toko") },
                                    maxLines = 3,
                                    colors = agentFieldColors(),
                                    shape = RoundedCornerShape(14.dp),
                                    modifier = Modifier.fillMaxWidth()
                                )
                                Button(
                                    onClick = viewModel::parseManualReplyWithAi,
                                    enabled = !replyState.isLoading,
                                    shape = RoundedCornerShape(50),
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(48.dp)
                                        .testTag("parse_wa_reply_button")
                                ) {
                                    if (replyState.isLoading) {
                                        CircularProgressIndicator(strokeWidth = 2.dp, modifier = Modifier.size(16.dp), color = Color.White)
                                        Spacer(modifier = Modifier.width(8.dp))
                                    }
                                    Text("Ekstrak sebagai Data Aman")
                                }
                                replyState.warning?.let { warn ->
                                    Text(warn, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error)
                                }
                                replyState.summary?.let { sum ->
                                    Text(sum, style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold), color = MaterialTheme.colorScheme.primary)
                                }
                                replyState.error?.let { err ->
                                    Text(err, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error)
                                }
                            }
                        }
                    }
                }
            }

            // Collapsible Agent Activity Trace Log
            item {
                Surface(
                    shape = RoundedCornerShape(20.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.8f))
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { traceExpanded = !traceExpanded }
                            .padding(horizontal = 14.dp, vertical = 14.dp)
                            .testTag("toggle_trace_header"),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(34.dp)
                                    .clip(CircleShape)
                                    .background(MaterialTheme.colorScheme.surfaceVariant),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    Icons.Rounded.History,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Column {
                                Text(
                                    text = "Log Kerja Agen (${state.traceSteps.size} langkah)",
                                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                                )
                                Text(
                                    text = "Transparansi perhitungan & pemeriksaan keamanan",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                        Icon(
                            if (traceExpanded) Icons.Rounded.ExpandLess else Icons.Rounded.ExpandMore,
                            contentDescription = "Buka atau tutup log"
                        )
                    }
                }
            }

            if (traceExpanded) {
                items(state.traceSteps, key = { it.id }) { step ->
                    TraceStepCard(step)
                }
            }
        }
    }
}
