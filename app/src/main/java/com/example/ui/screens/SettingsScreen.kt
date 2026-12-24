package com.example.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.HelpOutline
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.DarkMode
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.KeyboardArrowDown
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.LightMode
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Palette
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.PrivacyTip
import androidx.compose.material.icons.rounded.ReceiptLong
import androidx.compose.material.icons.rounded.Security
import androidx.compose.material.icons.rounded.Storefront
import androidx.compose.material.icons.rounded.VerifiedUser
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Slider
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.domain.WhatsAppMode
import com.example.ui.JinawiUiState
import com.example.ui.components.JinawiTopBar
import com.example.ui.components.formatRupiah

private enum class SettingsDialog {
    NONE, BUSINESS, NOTIFICATIONS, SECURITY, ABOUT, HELP, TERMS, PRIVACY, LOGOUT
}

@Composable
fun SettingsScreen(
    state: JinawiUiState,
    onToggleDarkTheme: (Boolean) -> Unit,
    onSelectLanguage: (String) -> Unit,
    onToggleNotifications: (Boolean) -> Unit,
    onSaveBusinessSettings: (String, String, Long, Double, Long, WhatsAppMode) -> Unit,
    onOpenNotifications: () -> Unit,
    onOpenAgentWorkflow: () -> Unit,
    onOpenHistory: () -> Unit,
    contentPadding: PaddingValues = PaddingValues()
) {
    var activeDialog by remember { mutableStateOf(SettingsDialog.NONE) }
    var langExpanded by remember { mutableStateOf(false) }

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background),
        contentPadding = PaddingValues(
            top = contentPadding.calculateTopPadding(),
            bottom = contentPadding.calculateBottomPadding() + 44.dp
        )
    ) {
        item {
            JinawiTopBar(
                unreadCount = state.unreadCount,
                onNotificationClick = onOpenNotifications
            )
            Spacer(modifier = Modifier.height(6.dp))
        }

        // Profile Header
        item {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable { activeDialog = SettingsDialog.BUSINESS }
                    .padding(horizontal = 22.dp, vertical = 12.dp)
                    .testTag("settings_profile_row"),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Box(modifier = Modifier.size(72.dp)) {
                    Box(
                        modifier = Modifier
                            .size(68.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.primaryContainer),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Person,
                            contentDescription = "Foto profil pemilik",
                            tint = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.size(40.dp)
                        )
                    }
                    Box(
                        modifier = Modifier
                            .align(Alignment.BottomEnd)
                            .offset(x = (-2).dp, y = (-2).dp)
                            .size(26.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.surface)
                            .padding(2.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.primaryContainer),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Edit,
                            contentDescription = "Ubah profil",
                            tint = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.size(14.dp)
                        )
                    }
                }
                Spacer(modifier = Modifier.width(16.dp))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = state.profile.ownerName,
                        style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
                        color = MaterialTheme.colorScheme.onBackground
                    )
                    Text(
                        text = "${state.profile.roleLabel} • ${state.profile.businessName}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                Icon(
                    imageVector = Icons.Rounded.ChevronRight,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.primary
                )
            }
            Spacer(modifier = Modifier.height(10.dp))
        }

        // Group 1: Data Usaha, Notifikasi, Keamanan
        item {
            SettingsCardGroup {
                SettingsRowItem(
                    icon = Icons.Rounded.Storefront,
                    title = "Data Usaha",
                    subtitle = "Plafon ${formatRupiah(state.profile.dailySpendCap)} • Batas modal ${(state.profile.maxCostRatio * 100).toInt()}%",
                    testTag = "settings_business",
                    onClick = { activeDialog = SettingsDialog.BUSINESS }
                )
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                SettingsRowItem(
                    icon = Icons.Rounded.ReceiptLong,
                    title = "Riwayat Transaksi",
                    subtitle = "${state.orderHistory.size} pesanan tersimpan & hash audit",
                    testTag = "settings_history",
                    onClick = onOpenHistory
                )
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                SettingsRowItem(
                    icon = Icons.Rounded.Notifications,
                    title = "Notifikasi",
                    subtitle = if (state.notificationsEnabled) "Aktif • lonjakan harga & penawaran" else "Nonaktif",
                    testTag = "settings_notifications",
                    onClick = { activeDialog = SettingsDialog.NOTIFICATIONS }
                )
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                SettingsRowItem(
                    icon = Icons.Rounded.VerifiedUser,
                    title = "Keamanan",
                    subtitle = "Kebijakan agen, hash keranjang & L2 guard",
                    testTag = "settings_security",
                    onClick = { activeDialog = SettingsDialog.SECURITY }
                )
            }
            Spacer(modifier = Modifier.height(14.dp))
        }

        // Group 2: Tema Aplikasi & Bahasa
        item {
            SettingsCardGroup {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    IconBadge(Icons.Rounded.Palette)
                    Spacer(modifier = Modifier.width(14.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Tema Aplikasi",
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = "Pilih tampilan aplikasi",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Surface(
                        shape = RoundedCornerShape(50),
                        color = MaterialTheme.colorScheme.surfaceVariant,
                        modifier = Modifier.padding(start = 8.dp)
                    ) {
                        Row(modifier = Modifier.padding(4.dp)) {
                            Box(
                                modifier = Modifier
                                    .size(width = 44.dp, height = 36.dp)
                                    .clip(RoundedCornerShape(50))
                                    .background(if (!state.darkTheme) MaterialTheme.colorScheme.primary else Color.Transparent)
                                    .clickable { onToggleDarkTheme(false) }
                                    .testTag("theme_light_button"),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.LightMode,
                                    contentDescription = "Mode terang",
                                    tint = if (!state.darkTheme) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(19.dp)
                                )
                            }
                            Box(
                                modifier = Modifier
                                    .size(width = 44.dp, height = 36.dp)
                                    .clip(RoundedCornerShape(50))
                                    .background(if (state.darkTheme) MaterialTheme.colorScheme.primary else Color.Transparent)
                                    .clickable { onToggleDarkTheme(true) }
                                    .testTag("theme_dark_button"),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.DarkMode,
                                    contentDescription = "Mode gelap",
                                    tint = if (state.darkTheme) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(19.dp)
                                )
                            }
                        }
                    }
                }
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    IconBadge(Icons.Rounded.Language)
                    Spacer(modifier = Modifier.width(14.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Bahasa",
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = "Pilih bahasa aplikasi",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Box {
                        Surface(
                            shape = RoundedCornerShape(50),
                            color = MaterialTheme.colorScheme.surfaceVariant,
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .clickable { langExpanded = true }
                                .testTag("language_picker_button")
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = if (state.language == "Bahasa Indonesia") "Indonesia" else "English",
                                    style = MaterialTheme.typography.labelLarge,
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                                Icon(
                                    imageVector = Icons.Rounded.KeyboardArrowDown,
                                    contentDescription = "Pilih bahasa",
                                    tint = MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                        }
                        DropdownMenu(expanded = langExpanded, onDismissRequest = { langExpanded = false }) {
                            listOf("Bahasa Indonesia", "English").forEach { lang ->
                                DropdownMenuItem(
                                    text = { Text(lang) },
                                    onClick = {
                                        onSelectLanguage(lang)
                                        langExpanded = false
                                    }
                                )
                            }
                        }
                    }
                }
            }
            Spacer(modifier = Modifier.height(14.dp))
        }

        // Group 3: Tentang Jinawi, Pusat Bantuan, Syarat & Ketentuan, Kebijakan Privasi
        item {
            SettingsCardGroup {
                SettingsRowItem(
                    icon = Icons.Rounded.Info,
                    title = "Tentang Jinawi",
                    subtitle = "Versi 1.0 • Arsitektur Amerta Pasok",
                    testTag = "settings_about",
                    onClick = { activeDialog = SettingsDialog.ABOUT }
                )
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                SettingsRowItem(
                    icon = Icons.AutoMirrored.Rounded.HelpOutline,
                    title = "Pusat Bantuan",
                    subtitle = "FAQ dan panduan skenario agen A–E",
                    testTag = "settings_help",
                    onClick = { activeDialog = SettingsDialog.HELP }
                )
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                SettingsRowItem(
                    icon = Icons.Rounded.Description,
                    title = "Syarat & Ketentuan",
                    subtitle = "Ketentuan penggunaan aplikasi",
                    testTag = "settings_terms",
                    onClick = { activeDialog = SettingsDialog.TERMS }
                )
                HorizontalDivider(modifier = Modifier.padding(horizontal = 16.dp), color = MaterialTheme.colorScheme.outlineVariant)
                SettingsRowItem(
                    icon = Icons.Rounded.PrivacyTip,
                    title = "Kebijakan Privasi",
                    subtitle = "Lindungi data usaha Anda",
                    testTag = "settings_privacy",
                    onClick = { activeDialog = SettingsDialog.PRIVACY }
                )
            }
            Spacer(modifier = Modifier.height(16.dp))
        }

        // Keluar Akun soft coral pill button
        item {
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp)
                    .height(54.dp)
                    .clip(RoundedCornerShape(50))
                    .clickable { activeDialog = SettingsDialog.LOGOUT }
                    .testTag("settings_logout_button"),
                shape = RoundedCornerShape(50),
                color = MaterialTheme.colorScheme.errorContainer
            ) {
                Row(
                    modifier = Modifier.fillMaxSize(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.Center
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Rounded.Logout,
                        contentDescription = "Keluar akun",
                        tint = MaterialTheme.colorScheme.error,
                        modifier = Modifier.size(20.dp)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Keluar Akun",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                        color = MaterialTheme.colorScheme.error
                    )
                }
            }
        }
    }

    when (activeDialog) {
        SettingsDialog.BUSINESS -> {
            BusinessSettingsDialog(
                state = state,
                onDismiss = { activeDialog = SettingsDialog.NONE },
                onSave = { owner, biz, sell, ratio, cap, wa ->
                    onSaveBusinessSettings(owner, biz, sell, ratio, cap, wa)
                    activeDialog = SettingsDialog.NONE
                }
            )
        }
        SettingsDialog.NOTIFICATIONS -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                title = { Text("Pengaturan Notifikasi") },
                text = {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text("Peringatan harga & persetujuan", modifier = Modifier.weight(1f))
                        Switch(checked = state.notificationsEnabled, onCheckedChange = onToggleNotifications)
                    }
                },
                confirmButton = {
                    TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Tutup") }
                }
            )
        }
        SettingsDialog.SECURITY -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                icon = { Icon(Icons.Rounded.Security, contentDescription = null, tint = MaterialTheme.colorScheme.primary) },
                title = { Text("Kebijakan Keselamatan Agen") },
                text = {
                    Text(
                        "• Alur 2 gerbang: Gerbang 1 (L1) sebelum menghubungi toko & Gerbang 2 (L2) sebelum pesan final.\n" +
                            "• Saat Gerbang 1, agen hanya bertanya harga/stok (belum memesan).\n" +
                            "• Agen tidak pernah membayar pesanan otomatis.\n" +
                            "• Persetujuan G2 terikat hash SHA-256 isi keranjang.\n" +
                            "• confirm_order bersifat idempoten (anti pesanan ganda).\n" +
                            "• Balasan toko diperlakukan sebagai DATA pasif (anti prompt injection)."
                    )
                },
                confirmButton = {
                    TextButton(onClick = {
                        activeDialog = SettingsDialog.NONE
                        onOpenAgentWorkflow()
                    }) { Text("Lihat Trace") }
                },
                dismissButton = {
                    TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Tutup") }
                }
            )
        }
        SettingsDialog.ABOUT -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                title = { Text("Tentang Jinawi • Amerta Pasok") },
                text = {
                    Text(
                        "Agen AI pengadaan bahan baku yang menjaga margin warung makan dan katering kecil. " +
                            "Menanyakan harga ke banyak toko secara netral, menghitung modal per porsi secara deterministik, " +
                            "serta memakai Gemini AI Logic untuk membaca pesan bebas."
                    )
                },
                confirmButton = { TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Mengerti") } }
            )
        }
        SettingsDialog.HELP -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                title = { Text("Panduan Skenario A–E") },
                text = {
                    Text(
                        "Buka halaman Pantau Margin untuk mencoba Panel Skenario:\n" +
                            "A: Alur normal ujung ke ujung\n" +
                            "B: Stok kurang & pemecahan keranjang\n" +
                            "C: Konfirmasi toko berbeda (ditahan)\n" +
                            "D: Rujukan harga kosong\n" +
                            "E: Balasan berbahaya (diblokir)"
                    )
                },
                confirmButton = {
                    TextButton(onClick = {
                        activeDialog = SettingsDialog.NONE
                        onOpenAgentWorkflow()
                    }) { Text("Coba Skenario") }
                },
                dismissButton = {
                    TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Tutup") }
                }
            )
        }
        SettingsDialog.TERMS -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                title = { Text("Syarat & Ketentuan") },
                text = { Text("Jinawi adalah alat bantu keputusan pengadaan. Keputusan belanja, harga jual, dan pembayaran tetap sepenuhnya tanggung jawab pemilik usaha.") },
                confirmButton = { TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Tutup") } }
            )
        }
        SettingsDialog.PRIVACY -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                title = { Text("Kebijakan Privasi") },
                text = { Text("Riwayat pesanan dan preferensi disimpan secara lokal di perangkat Anda. Data demo toko dan pita harga pada mode simulasi bersifat sintetis.") },
                confirmButton = { TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Tutup") } }
            )
        }
        SettingsDialog.LOGOUT -> {
            AlertDialog(
                onDismissRequest = { activeDialog = SettingsDialog.NONE },
                title = { Text("Keluar dari Mode Demo?") },
                text = { Text("Seluruh data sintetis lokal tetap tersimpan di perangkat sehingga Anda dapat melanjutkan kapan saja.") },
                confirmButton = { TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Tetap Masuk") } },
                dismissButton = { TextButton(onClick = { activeDialog = SettingsDialog.NONE }) { Text("Batal") } }
            )
        }
        SettingsDialog.NONE -> Unit
    }
}

@Composable
private fun BusinessSettingsDialog(
    state: JinawiUiState,
    onDismiss: () -> Unit,
    onSave: (String, String, Long, Double, Long, WhatsAppMode) -> Unit
) {
    var owner by remember { mutableStateOf(state.profile.ownerName) }
    var biz by remember { mutableStateOf(state.profile.businessName) }
    var sellPrice by remember { mutableStateOf(state.profile.sellPricePerPortion.toString()) }
    var spendCap by remember { mutableStateOf(state.profile.dailySpendCap.toString()) }
    var maxRatio by remember { mutableDoubleStateOf(state.profile.maxCostRatio) }
    var waMode by remember { mutableStateOf(state.profile.whatsappMode) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Data Usaha & Kebijakan Agen") },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(value = owner, onValueChange = { owner = it }, label = { Text("Nama Pemilik") }, singleLine = true)
                OutlinedTextField(value = biz, onValueChange = { biz = it }, label = { Text("Nama Warung") }, singleLine = true)
                OutlinedTextField(value = sellPrice, onValueChange = { sellPrice = it.filter(Char::isDigit) }, label = { Text("Harga Jual / Porsi (Rp)") }, singleLine = true)
                OutlinedTextField(value = spendCap, onValueChange = { spendCap = it.filter(Char::isDigit) }, label = { Text("Plafon Belanja Harian (Rp)") }, singleLine = true)
                Text("Batas Rasio Modal: ${(maxRatio * 100).toInt()}%", style = MaterialTheme.typography.labelLarge)
                Slider(value = maxRatio.toFloat(), onValueChange = { maxRatio = it.toDouble() }, valueRange = 0.25f..0.65f)
                Text("Kanal Pesan Toko:", style = MaterialTheme.typography.labelLarge)
                WhatsAppMode.entries.forEach { mode ->
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { waMode = mode }
                    ) {
                        RadioButton(selected = waMode == mode, onClick = { waMode = mode })
                        Text(mode.label, style = MaterialTheme.typography.bodySmall)
                    }
                }
                Text(
                    text = "Telegram Bot API gratis (atur TELEGRAM_BOT_TOKEN di panel Secrets AI Studio). Jika belum terhubung, otomatis kembali ke simulasi.",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        },
        confirmButton = {
            TextButton(onClick = {
                onSave(
                    owner,
                    biz,
                    sellPrice.toLongOrNull() ?: 18_000L,
                    maxRatio,
                    spendCap.toLongOrNull() ?: 2_000_000L,
                    waMode
                )
            }) { Text("Simpan") }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Batal") } }
    )
}

@Composable
private fun SettingsCardGroup(content: @Composable () -> Unit) {
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 20.dp),
        shape = RoundedCornerShape(24.dp),
        color = MaterialTheme.colorScheme.surface,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.65f)),
        shadowElevation = 2.dp
    ) {
        Column(modifier = Modifier.fillMaxWidth()) { content() }
    }
}

@Composable
private fun IconBadge(icon: ImageVector) {
    Box(
        modifier = Modifier
            .size(44.dp)
            .clip(CircleShape)
            .background(MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.8f)),
        contentAlignment = Alignment.Center
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.primary,
            modifier = Modifier.size(22.dp)
        )
    }
}

@Composable
private fun SettingsRowItem(
    icon: ImageVector,
    title: String,
    subtitle: String,
    testTag: String,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 14.dp)
            .testTag(testTag),
        verticalAlignment = Alignment.CenterVertically
    ) {
        IconBadge(icon)
        Spacer(modifier = Modifier.width(14.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
        Icon(
            imageVector = Icons.Rounded.ChevronRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.primary
        )
    }
}
